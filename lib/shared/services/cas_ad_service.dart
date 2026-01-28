import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// {@template cas_ad_service.class}
/// Низкоуровневый сервис для работы с CAS рекламой.
/// Предоставляет методы для инициализации, загрузки и показа рекламы.
/// {@endtemplate}
class CasAdService {
  static final CasAdService _instance = CasAdService._internal();
  factory CasAdService() => _instance;
  
  static const String _channelName = 'com.example.calc.calc/cas_ads';
  final MethodChannel _methodChannel = const MethodChannel(_channelName);
  static const EventChannel _eventChannel = EventChannel('$_channelName/events');
  
  bool _isInitialized = false;
  bool _isInitializing = false;
  bool _waitingForInitializationEvent = false;
  
  bool _isLoadingInterstitial = false;
  DateTime? _lastLoadInterstitialRequestTime;
  static const Duration _minLoadInterstitialInterval = Duration(seconds: 3);
  
  DateTime? _lastInterstitialAdTime;
  static const Duration _interstitialAdInterval = Duration(seconds: 60);
  
  bool _isInterstitialReadyCached = false;
  bool _eventListenersSetup = false;
  StreamSubscription<dynamic>? _eventSubscription;
  
  CasAdService._internal();
  
  /// Проверка, инициализирован ли сервис
  bool get isInitialized => _isInitialized;
  
  /// Проверка, ожидается ли событие инициализации
  bool get isWaitingForInitializationEvent => _waitingForInitializationEvent;
  
  /// Инициализация CAS SDK
  Future<bool> initialize({
    bool testAdMode = false,
    bool debugMode = false,
  }) async {
    if (_isInitialized) {
      return true;
    }
    
    // Защита от параллельных попыток
    if (_isInitializing) {
      // Ждем завершения текущей попытки
      int attempts = 0;
      while (_isInitializing && attempts < 20) {
        await Future.delayed(const Duration(milliseconds: 500));
        attempts++;
        if (_isInitialized) return true;
      }
      return _isInitialized;
    }
    
    _isInitializing = true;
    
    try {
      debugPrint('📺 CasAdService: Начало инициализации CAS SDK');
      
      // Инициализация с таймаутом 60 секунд (для Consent Flow)
      final result = await _methodChannel.invokeMethod<bool>(
        'initialize',
        {
          'testAdMode': testAdMode,
          'debugMode': debugMode,
        },
      ).timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          // Consent Flow может быть открыт, настраиваем слушатели
          debugPrint('⏰ CasAdService: Таймаут инициализации (возможно открыт Consent Flow)');
          _setupEventListeners();
          _waitingForInitializationEvent = true;
          return false;
        },
      );
      
      _isInitialized = result ?? false;
      
      if (_isInitialized) {
        _setupEventListeners();
        debugPrint('✅ CasAdService: CAS SDK инициализирован успешно');
      }
      
      return _isInitialized;
    } catch (e) {
      debugPrint('❌ CasAdService: Ошибка инициализации: $e');
      return false;
    } finally {
      if (!_waitingForInitializationEvent) {
        _isInitializing = false;
      }
    }
  }
  
  /// Загрузка интерстициальной рекламы
  Future<bool> loadInterstitial() async {
    // Проверка инициализации
    if (!_isInitialized && !_waitingForInitializationEvent) {
      debugPrint('⚠️ CasAdService: Нельзя загрузить рекламу - SDK не инициализирован');
      return false;
    }
    
    // Ожидание завершения инициализации если нужно
    if (_waitingForInitializationEvent && !_isInitialized) {
      for (int i = 0; i < 10; i++) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (_isInitialized) break;
      }
      if (!_isInitialized) {
        debugPrint('⚠️ CasAdService: Не удалось дождаться инициализации');
        return false;
      }
    }
    
    // Защита от повторных вызовов
    if (_isLoadingInterstitial) {
      debugPrint('⚠️ CasAdService: Реклама уже загружается');
      return false;
    }
    
    // Проверка минимального интервала (3 секунды)
    if (_lastLoadInterstitialRequestTime != null) {
      final timeSinceLastRequest = DateTime.now()
          .difference(_lastLoadInterstitialRequestTime!);
      if (timeSinceLastRequest < _minLoadInterstitialInterval) {
        debugPrint('⚠️ CasAdService: Слишком частый запрос загрузки');
        return false;
      }
    }
    
    _isLoadingInterstitial = true;
    _lastLoadInterstitialRequestTime = DateTime.now();
    
    try {
      debugPrint('📺 CasAdService: Загрузка интерстициальной рекламы');
      final result = await _methodChannel.invokeMethod<bool>('loadInterstitial');
      _isLoadingInterstitial = false;
      return result ?? false;
    } catch (e) {
      _isLoadingInterstitial = false;
      debugPrint('❌ CasAdService: Ошибка загрузки: $e');
      return false;
    }
  }
  
  /// Показ интерстициальной рекламы
  Future<bool> showInterstitial() async {
    if (!_isInitialized) {
      debugPrint('⚠️ CasAdService: Нельзя показать рекламу - SDK не инициализирован');
      return false;
    }
    
    // Проверка интервала между показами (60 секунд)
    if (_lastInterstitialAdTime != null) {
      final timeSinceLastAd = DateTime.now()
          .difference(_lastInterstitialAdTime!);
      if (timeSinceLastAd < _interstitialAdInterval) {
        debugPrint('⏰ CasAdService: Слишком частый показ рекламы');
        return false;
      }
    }
    
    try {
      debugPrint('📺 CasAdService: Показ интерстициальной рекламы');
      final result = await _methodChannel.invokeMethod<bool>('showInterstitial');
      if (result == true) {
        _lastInterstitialAdTime = DateTime.now();
        _isInterstitialReadyCached = false;
      }
      return result ?? false;
    } catch (e) {
      debugPrint('❌ CasAdService: Ошибка показа: $e');
      return false;
    }
  }
  
  /// Проверка готовности интерстициальной рекламы (асинхронная)
  Future<bool> isInterstitialReady() async {
    if (!_isInitialized) {
      return false;
    }
    
    try {
      final result = await _methodChannel.invokeMethod<bool>('isInterstitialReady');
      _isInterstitialReadyCached = result ?? false;
      return _isInterstitialReadyCached;
    } catch (e) {
      debugPrint('❌ CasAdService: Ошибка проверки готовности: $e');
      return false;
    }
  }
  
  /// Проверка готовности интерстициальной рекламы (синхронная, использует кеш)
  bool isInterstitialReadySync() {
    return _isInterstitialReadyCached;
  }
  
  /// Настройка слушателей событий
  void _setupEventListeners() {
    if (_eventListenersSetup) return;
    
    _eventListenersSetup = true;
    _eventSubscription?.cancel();
    
    _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        final eventData = event as Map<dynamic, dynamic>;
        final eventType = eventData['type'] as String?;
        final data = eventData['data'] as Map<dynamic, dynamic>?;
        
        switch (eventType) {
          case 'initializationCompleted':
            _isInitialized = true;
            _isInitializing = false;
            _waitingForInitializationEvent = false;
            debugPrint('✅ CasAdService: Инициализация завершена через событие');
            break;
            
          case 'adLoaded':
            if (data?['adType'] == 'interstitial') {
              _isLoadingInterstitial = false;
              _isInterstitialReadyCached = true;
              debugPrint('✅ CasAdService: Интерстициальная реклама загружена');
            }
            break;
            
          case 'adFailedToLoad':
            if (data?['adType'] == 'interstitial') {
              _isLoadingInterstitial = false;
              _isInterstitialReadyCached = false;
              
              final errorCode = data?['errorCode'] as String?;
              debugPrint('❌ CasAdService: Ошибка загрузки рекламы, код: $errorCode');
              
              // Автоматическая повторная загрузка через 15 секунд для "No Fill"
              if (errorCode == '3') {
                Future.delayed(const Duration(seconds: 15), () {
                  if (_isInitialized && !_isLoadingInterstitial) {
                    loadInterstitial();
                  }
                });
              }
            }
            break;
            
          case 'adClosed':
            if (data?['adType'] == 'interstitial') {
              debugPrint('📺 CasAdService: Реклама закрыта');
              // Проверка через 2 секунды - загрузилась ли следующая реклама
              Future.delayed(const Duration(seconds: 2), () {
                if (_isInitialized && !_isLoadingInterstitial) {
                  final isReady = isInterstitialReadySync();
                  if (!isReady) {
                    loadInterstitial();
                  }
                }
              });
            }
            break;
            
          case 'adShown':
            if (data?['adType'] == 'interstitial') {
              debugPrint('📺 CasAdService: Реклама показана');
            }
            break;
            
          case 'consentFlowCompleted':
            final consentObtained = data?['consentObtained'] as bool? ?? false;
            debugPrint('📺 CasAdService: Consent Flow завершен, согласие: $consentObtained');
            break;
        }
      },
      onError: (error) {
        debugPrint('❌ CasAdService: Ошибка в потоке событий: $error');
      },
    );
  }
  
  /// Очистка ресурсов
  void dispose() {
    _eventSubscription?.cancel();
    _eventSubscription = null;
    _eventListenersSetup = false;
  }
}

