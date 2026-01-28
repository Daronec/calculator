import 'package:calc/config/environment/environment.dart';
import 'package:calc/shared/services/cas_ad_service.dart';
import 'package:calc/shared/services/subscription_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// {@template ad_display_service.class}
/// Сервис для управления показом рекламы.
/// Управляет интервалами показа, проверяет подписку и координирует показ рекламы.
/// {@endtemplate}
class AdDisplayService {
  static final AdDisplayService _instance = AdDisplayService._internal();
  factory AdDisplayService() => _instance;
  
  final CasAdService _adService = CasAdService();
  final SubscriptionService _subscriptionService = SubscriptionService();
  
  DateTime? _appStartTime;
  DateTime? _lastAdShownTime;
  int _adShownCount = 0;
  bool _isInitialized = false;
  bool _isHandlingVideoExit = false;
  
  static const Duration _firstAdInterval = Duration(seconds: 100);
  static const Duration _subsequentAdInterval = Duration(seconds: 300);
  
  static const String _appStartTimeKey = 'ad_app_start_time';
  static const String _lastAdShownTimeKey = 'ad_last_shown_time';
  static const String _adShownCountKey = 'ad_shown_count';
  
  AdDisplayService._internal();
  
  /// Инициализация сервиса
  Future<bool> initialize(Environment env) async {
    if (_isInitialized) {
      return true;
    }
    
    debugPrint('📺 AdDisplayService: Начало инициализации');
    
    // Инициализация подписки
    await _subscriptionService.initialize();
    
    // Инициализация CAS рекламы (не блокируем, если Consent Flow открыт)
    _adService
        .initialize(testAdMode: env.isDev, debugMode: env.isDev)
        .then((adInitialized) {
          if (adInitialized) {
            // Предзагрузка первой рекламы
            _adService.loadInterstitial();
          } else if (_adService.isWaitingForInitializationEvent) {
            // Ожидание завершения инициализации через событие
            _waitForInitializationAndPreload(env);
          }
        })
        .catchError((error) {
          debugPrint('❌ AdDisplayService: Ошибка инициализации: $error');
        });
    
    // Загрузка сохраненного состояния
    await _loadPersistedState();
    
    if (_appStartTime == null) {
      _appStartTime = DateTime.now();
      await _savePersistedState();
    }
    
    _isInitialized = true;
    debugPrint('✅ AdDisplayService: Инициализирован');
    return true;
  }
  
  /// Ожидание завершения инициализации и предзагрузка рекламы
  Future<void> _waitForInitializationAndPreload(Environment env) async {
    debugPrint('⏰ AdDisplayService: Ожидание завершения инициализации...');
    
    // Ждем до 60 секунд
    for (int i = 0; i < 60; i++) {
      await Future.delayed(const Duration(seconds: 1));
      if (_adService.isInitialized) {
        debugPrint('✅ AdDisplayService: Инициализация завершена, предзагрузка рекламы');
        _adService.loadInterstitial();
        return;
      }
    }
    
    debugPrint('⚠️ AdDisplayService: Таймаут ожидания инициализации');
  }
  
  /// Попытка показать рекламу
  Future<bool> tryShowAd({String? context, required Environment env}) async {
    if (!_isInitialized) {
      debugPrint('⚠️ AdDisplayService: Сервис не инициализирован');
      return false;
    }
    
    // Проверка подписки
    if (_subscriptionService.checkSubscription()) {
      debugPrint('📺 AdDisplayService: Подписка активна - реклама не показывается');
      return false;
    }
    
    // Проверка времени
    final canShow = _canShowAd(context: context);
    if (!canShow) {
      debugPrint('⏰ AdDisplayService: Нельзя показать рекламу - не прошло достаточно времени');
      return false;
    }
    
    // Проверка готовности рекламы
    final isReady = await _adService.isInterstitialReady();
    if (!isReady) {
      debugPrint('📺 AdDisplayService: Реклама не готова, попытка загрузки...');
      // Попытка загрузки
      final loadResult = await _adService.loadInterstitial();
      if (loadResult) {
        // Ожидание загрузки (максимум 3 секунды)
        for (int i = 0; i < 6; i++) {
          await Future.delayed(const Duration(milliseconds: 500));
          final ready = await _adService.isInterstitialReady();
          if (ready) break;
        }
      }
    }
    
    // Показ рекламы
    final shown = await _adService.showInterstitial();
    if (shown) {
      _lastAdShownTime = DateTime.now();
      _adShownCount++;
      await _savePersistedState();
      
      debugPrint('✅ AdDisplayService: Реклама показана (всего показано: $_adShownCount)');
      
      // Загрузка следующей рекламы
      _adService.loadInterstitial();
    } else {
      debugPrint('⚠️ AdDisplayService: Не удалось показать рекламу');
    }
    
    return shown;
  }
  
  /// Проверка возможности показа рекламы
  bool _canShowAd({String? context}) {
    if (_appStartTime == null) {
      return false;
    }
    
    final now = DateTime.now();
    final timeSinceStart = now.difference(_appStartTime!);
    final isVideoExit = context == 'video_exit';
    
    // Первый показ
    if (_adShownCount == 0) {
      final minInterval = isVideoExit
          ? const Duration(seconds: 30)
          : _firstAdInterval;
      final canShow = timeSinceStart >= minInterval;
      if (!canShow) {
        debugPrint('⏰ AdDisplayService: Первый показ - прошло ${timeSinceStart.inSeconds}с, нужно ${minInterval.inSeconds}с');
      }
      return canShow;
    }
    
    // Последующие показы
    if (_lastAdShownTime == null) {
      return false;
    }
    
    final timeSinceLastAd = now.difference(_lastAdShownTime!);
    final minInterval = isVideoExit
        ? const Duration(seconds: 60)
        : _subsequentAdInterval;
    final canShow = timeSinceLastAd >= minInterval;
    if (!canShow) {
      debugPrint('⏰ AdDisplayService: Последний показ - прошло ${timeSinceLastAd.inSeconds}с, нужно ${minInterval.inSeconds}с');
    }
    return canShow;
  }
  
  /// Обработка возврата из видео
  Future<void> handleVideoExit(Environment env) async {
    if (_isHandlingVideoExit) {
      return; // Защита от двойного вызова
    }
    
    _isHandlingVideoExit = true;
    
    try {
      if (!_isInitialized) {
        return;
      }
      
      debugPrint('📺 AdDisplayService: Обработка закрытия видео');
      
      // Показ рекламы с контекстом video_exit (более мягкие условия)
      tryShowAd(context: 'video_exit', env: env)
          .then((result) {
            if (!result) {
              // Логирование причин, почему реклама не показалась
              debugPrint('⚠️ AdDisplayService: Реклама не показана при закрытии видео');
            }
          })
          .catchError((error) {
            debugPrint('❌ AdDisplayService: Ошибка показа рекламы: $error');
          })
          .whenComplete(() {
            _isHandlingVideoExit = false;
          });
    } catch (e) {
      _isHandlingVideoExit = false;
      debugPrint('❌ AdDisplayService: Ошибка обработки закрытия видео: $e');
    } finally {
      // Дополнительная защита через таймаут
      Future.delayed(const Duration(seconds: 2), () {
        _isHandlingVideoExit = false;
      });
    }
  }
  
  /// Обработка переключения видео
  Future<void> handleVideoSwitch(Environment env) async {
    await tryShowAd(context: 'video_switch', env: env);
  }
  
  /// Обработка клика по табу
  Future<void> handleTabClick(int tabIndex, Environment env) async {
    debugPrint('📺 AdDisplayService: Обработка клика по табу $tabIndex');
    await tryShowAd(context: 'tab_click_$tabIndex', env: env);
  }
  
  /// Загрузка сохраненного состояния
  Future<void> _loadPersistedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final appStartTimeMillis = prefs.getInt(_appStartTimeKey);
      if (appStartTimeMillis != null) {
        _appStartTime = DateTime.fromMillisecondsSinceEpoch(appStartTimeMillis);
      }
      
      final lastAdShownTimeMillis = prefs.getInt(_lastAdShownTimeKey);
      if (lastAdShownTimeMillis != null) {
        _lastAdShownTime = DateTime.fromMillisecondsSinceEpoch(lastAdShownTimeMillis);
      }
      
      _adShownCount = prefs.getInt(_adShownCountKey) ?? 0;
      
      debugPrint('📊 AdDisplayService: Состояние загружено: показано реклам $_adShownCount');
    } catch (e) {
      debugPrint('❌ AdDisplayService: Ошибка загрузки состояния: $e');
    }
  }
  
  /// Сохранение состояния
  Future<void> _savePersistedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (_appStartTime != null) {
        await prefs.setInt(_appStartTimeKey, _appStartTime!.millisecondsSinceEpoch);
      }
      
      if (_lastAdShownTime != null) {
        await prefs.setInt(_lastAdShownTimeKey, _lastAdShownTime!.millisecondsSinceEpoch);
      }
      
      await prefs.setInt(_adShownCountKey, _adShownCount);
    } catch (e) {
      debugPrint('❌ AdDisplayService: Ошибка сохранения состояния: $e');
    }
  }
}

