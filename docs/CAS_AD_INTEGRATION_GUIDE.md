# 📺 Руководство по интеграции CAS рекламы в проект

## 🎯 Обзор

Данный документ описывает полную интеграцию CAS (CleverAdsSolutions) рекламы в Flutter приложение для видеоплеера. Интеграция включает:

- **Interstitial реклама** (интерстициальная) - показывается между экранами
- **Rewarded Video** (вознаграждаемое видео) - для получения наград
- **Banner реклама** (баннерная) - для постоянного отображения
- **Consent Flow** - автоматическое управление согласием пользователя (GDPR)

## 📋 Содержание

1. [Архитектура системы рекламы](#архитектура-системы-рекламы)
2. [Настройка проекта](#настройка-проекта)
3. [Нативная интеграция (Android)](#нативная-интеграция-android)
4. [Flutter интеграция](#flutter-интеграция)
5. [Инициализация и конфигурация](#инициализация-и-конфигурация)
6. [Логика показа рекламы](#логика-показа-рекламы)
7. [Интеграция в UI](#интеграция-в-ui)
8. [Обработка событий](#обработка-событий)
9. [Отладка и тестирование](#отладка-и-тестирование)
10. [Частые проблемы и решения](#частые-проблемы-и-решения)

---

## 🏗️ Архитектура системы рекламы

### Компоненты системы

```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter Layer                            │
├─────────────────────────────────────────────────────────────┤
│  AdDisplayService (логика показа)                           │
│  ├── Управление интервалами показа                         │
│  ├── Проверка подписки                                      │
│  └── Обработка событий (video_exit, tab_click)             │
├─────────────────────────────────────────────────────────────┤
│  CasAdService (низкоуровневый API)                         │
│  ├── Инициализация CAS SDK                                 │
│  ├── Загрузка рекламы                                       │
│  ├── Показ рекламы                                          │
│  └── Обработка событий от нативной стороны                  │
├─────────────────────────────────────────────────────────────┤
│  SubscriptionService (проверка подписки)                    │
│  └── Блокировка рекламы для подписчиков                     │
└─────────────────────────────────────────────────────────────┘
                            ↕ MethodChannel
┌─────────────────────────────────────────────────────────────┐
│                    Native Layer (Android)                   │
├─────────────────────────────────────────────────────────────┤
│  CasAdPlugin.kt                                             │
│  ├── Инициализация CAS SDK                                 │
│  ├── Consent Flow                                           │
│  ├── CASInterstitial                                        │
│  ├── CASRewarded                                            │
│  └── Отправка событий в Flutter                             │
└─────────────────────────────────────────────────────────────┘
```

### Файловая структура

```
lib/
├── shared/
│   └── services/
│       ├── cas_ad_service.dart          # Низкоуровневый API CAS
│       └── ad_display_service.dart      # Логика показа рекламы
│
android/
├── app/
│   ├── build.gradle.kts                 # Конфигурация CAS плагина
│   └── src/main/kotlin/
│       └── com/media/video/music/player/
│           └── CasAdPlugin.kt           # Нативный плагин
```

---

## ⚙️ Настройка проекта

### 1. Добавление CAS Gradle Plugin

В файле `android/app/build.gradle.kts`:

```kotlin
plugins {
    id("com.android.application")
    id("com.cleveradssolutions.gradle-plugin") version "4.4.2"
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

cas {
    useAdvertisingId = true
    includeOptimalAds = false  // Используем только Google AdMob
    casId = "com.media.video.music.player"
}
```

### 2. Настройка зависимостей

CAS SDK автоматически добавляется через Gradle плагин. Дополнительные зависимости не требуются.

### 3. Настройка AndroidManifest.xml

CAS SDK не требует дополнительных разрешений в `AndroidManifest.xml`. Все необходимые разрешения добавляются автоматически.

---

## 📱 Нативная интеграция (Android)

### CasAdPlugin.kt - Основной плагин

#### Регистрация плагина

```kotlin
class CasAdPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    companion object {
        const val CHANNEL_NAME = "com.media.video.music.player/cas_ads"
        private const val EVENT_CHANNEL_NAME = "$CHANNEL_NAME/events"
        const val ANDROID_MANAGER_ID = "com.media.video.music.player"
    }
    
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var activity: Activity? = null
    private var eventSink: EventChannel.EventSink? = null
}
```

#### Инициализация CAS SDK

```kotlin
private fun initializeCas(result: MethodChannel.Result, call: MethodCall? = null) {
    val currentActivity = activity
    if (currentActivity == null) {
        result.error("INIT_ERROR", "Activity не доступна", null)
        return
    }
    
    val testAdMode = call?.argument<Boolean>("testAdMode") ?: false
    val debugMode = call?.argument<Boolean>("debugMode") ?: false
    
    // Создаем ConsentFlow с автоматическим показом
    val consentFlow = ConsentFlow(true)
        .withDismissListener { status ->
            // Обработка статусов Consent Flow
            sendEvent("consentFlowCompleted", mapOf(
                "status" to status.toString(),
                "consentObtained" to (status == ConsentFlow.Status.OBTAINED)
            ))
        }
        .withUIContext(currentActivity)
    
    // Инициализация CAS SDK
    CAS.buildManager()
        .withCasId(ANDROID_MANAGER_ID)
        .withTestAdMode(testAdMode)
        .withConsentFlow(consentFlow)
        .withCompletionListener { config ->
            if (config.error == null) {
                casInitialized = true
                sendEvent("initializationCompleted", emptyMap())
                result.success(true)
            } else {
                casInitialized = false
                sendEvent("initializationFailed", mapOf(
                    "error" to config.error.toString()
                ))
                result.error("INIT_ERROR", "Ошибка инициализации", null)
            }
        }
        .build(currentActivity)
}
```

#### Загрузка интерстициальной рекламы

```kotlin
private fun loadInterstitial(result: MethodChannel.Result, call: MethodCall? = null) {
    if (!casInitialized) {
        result.error("LOAD_ERROR", "CAS SDK не инициализирован", null)
        return
    }
    
    val currentActivity = activity ?: run {
        result.error("LOAD_ERROR", "Activity не доступна", null)
        return
    }
    
    // Создаем или переиспользуем CASInterstitial
    if (interstitialAd == null) {
        interstitialAd = CASInterstitial(ANDROID_MANAGER_ID)
        
        // Настраиваем callback для событий
        val callback = object : ScreenAdContentCallback() {
            override fun onAdLoaded(ad: AdContentInfo) {
                sendEvent("adLoaded", mapOf("adType" to "interstitial"))
            }
            
            override fun onAdFailedToLoad(format: AdFormat, error: AdError) {
                sendEvent("adFailedToLoad", mapOf(
                    "adType" to "interstitial",
                    "error" to (error.message ?: ""),
                    "errorCode" to (error.code?.toString() ?: "")
                ))
            }
            
            override fun onAdShowed(ad: AdContentInfo) {
                sendEvent("adShown", mapOf("adType" to "interstitial"))
            }
            
            override fun onAdDismissed(ad: AdContentInfo) {
                sendEvent("adClosed", mapOf("adType" to "interstitial"))
                // Автоматическая загрузка следующей рекламы
                loadInterstitial(object : MethodChannel.Result {
                    override fun success(result: Any?) {}
                    override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {}
                    override fun notImplemented() {}
                }, null)
            }
        }
        
        // Устанавливаем callback через рефлексию
        try {
            val method = interstitialAd?.javaClass?.getMethod(
                "setContentCallback", 
                ScreenAdContentCallback::class.java
            )
            method?.invoke(interstitialAd, callback)
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ Callback не настроен: ${e.message}")
        }
    }
    
    // Загружаем рекламу
    interstitialAd?.load(currentActivity)
    result.success(true)
}
```

#### Показ интерстициальной рекламы

```kotlin
private fun showInterstitial(result: MethodChannel.Result) {
    val currentActivity = activity
    if (currentActivity == null) {
        result.success(false)
        return
    }
    
    val ad = interstitialAd
    if (ad == null || !ad.isLoaded) {
        result.success(false)
        return
    }
    
    ad.show(currentActivity)
    result.success(true)
}
```

---

## 🎨 Flutter интеграция

### CasAdService - Низкоуровневый API

#### Инициализация сервиса

```dart
class CasAdService {
  static final CasAdService _instance = CasAdService._internal();
  factory CasAdService() => _instance;
  
  static const String _channelName = 'com.media.video.music.player/cas_ads';
  final MethodChannel _methodChannel = const MethodChannel(_channelName);
  static const EventChannel _eventChannel = EventChannel('$_channelName/events');
  
  bool _isInitialized = false;
  bool _isInitializing = false;
  bool _waitingForInitializationEvent = false;
  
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
    _initializationStartTime = DateTime.now();
    
    try {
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
          _setupEventListeners();
          _waitingForInitializationEvent = true;
          return false;
        },
      );
      
      _isInitialized = result ?? false;
      
      if (_isInitialized) {
        _setupEventListeners();
      }
      
      return _isInitialized;
    } catch (e) {
      debugPrint('❌ CasAdService: Ошибка инициализации: $e');
      return false;
    } finally {
      if (!_waitingForInitializationEvent) {
        _isInitializing = false;
        _initializationStartTime = null;
      }
    }
  }
}
```

#### Загрузка интерстициальной рекламы

```dart
Future<bool> loadInterstitial() async {
  // Проверка инициализации
  if (!_isInitialized && !_waitingForInitializationEvent) {
    return false;
  }
  
  // Ожидание завершения инициализации если нужно
  if (_waitingForInitializationEvent && !_isInitialized) {
    for (int i = 0; i < 10; i++) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (_isInitialized) break;
    }
    if (!_isInitialized) return false;
  }
  
  // Защита от повторных вызовов
  if (_isLoadingInterstitial) {
    return false;
  }
  
  // Проверка минимального интервала (3 секунды)
  if (_lastLoadInterstitialRequestTime != null) {
    final timeSinceLastRequest = DateTime.now()
        .difference(_lastLoadInterstitialRequestTime!);
    if (timeSinceLastRequest < _minLoadInterstitialInterval) {
      return false;
    }
  }
  
  _isLoadingInterstitial = true;
  _lastLoadInterstitialRequestTime = DateTime.now();
  
  try {
    final result = await _methodChannel.invokeMethod<bool>('loadInterstitial');
    _isLoadingInterstitial = false;
    return result ?? false;
  } catch (e) {
    _isLoadingInterstitial = false;
    debugPrint('❌ CasAdService: Ошибка загрузки: $e');
    return false;
  }
}
```

#### Показ интерстициальной рекламы

```dart
Future<bool> showInterstitial() async {
  if (!_isInitialized) {
    return false;
  }
  
  // Проверка интервала между показами (60 секунд)
  if (_lastInterstitialAdTime != null) {
    final timeSinceLastAd = DateTime.now()
        .difference(_lastInterstitialAdTime!);
    if (timeSinceLastAd < _interstitialAdInterval) {
      return false;
    }
  }
  
  try {
    final result = await _methodChannel.invokeMethod<bool>('showInterstitial');
    if (result == true) {
      _lastInterstitialAdTime = DateTime.now();
    }
    return result ?? false;
  } catch (e) {
    debugPrint('❌ CasAdService: Ошибка показа: $e');
    return false;
  }
}
```

#### Настройка слушателей событий

```dart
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
          break;
          
        case 'adLoaded':
          if (data?['adType'] == 'interstitial') {
            _isLoadingInterstitial = false;
            _isInterstitialReadyCached = true;
          }
          break;
          
        case 'adFailedToLoad':
          if (data?['adType'] == 'interstitial') {
            _isLoadingInterstitial = false;
            _isInterstitialReadyCached = false;
            
            // Автоматическая повторная загрузка через 15 секунд для "No Fill"
            final errorCode = data?['errorCode'] as String?;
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
      }
    },
  );
}
```

### AdDisplayService - Логика показа рекламы

#### Инициализация сервиса

```dart
class AdDisplayService {
  static final AdDisplayService _instance = AdDisplayService._internal();
  factory AdDisplayService() => _instance;
  
  final CasAdService _adService = CasAdService();
  final SubscriptionService _subscriptionService = SubscriptionService();
  
  DateTime? _appStartTime;
  DateTime? _lastAdShownTime;
  int _adShownCount = 0;
  
  static const Duration _firstAdInterval = Duration(seconds: 100);
  static const Duration _subsequentAdInterval = Duration(seconds: 300);
  
  /// Инициализация сервиса
  Future<bool> initialize(Environment env) async {
    if (_isInitialized) {
      return true;
    }
    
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
    return true;
  }
}
```

#### Проверка возможности показа и показ рекламы

```dart
Future<bool> tryShowAd({String? context, required Environment env}) async {
  if (!_isInitialized) {
    return false;
  }
  
  // Проверка подписки
  if (_subscriptionService.checkSubscription()) {
    return false;
  }
  
  // Проверка времени
  final canShow = _canShowAd(context: context);
  if (!canShow) {
    return false;
  }
  
  // Проверка готовности рекламы
  final isReady = await _adService.isInterstitialReady();
  if (!isReady) {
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
    
    // Загрузка следующей рекламы
    _adService.loadInterstitial();
  }
  
  return shown;
}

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
    return timeSinceStart >= minInterval;
  }
  
  // Последующие показы
  if (_lastAdShownTime == null) {
    return false;
  }
  
  final timeSinceLastAd = now.difference(_lastAdShownTime!);
  final minInterval = isVideoExit
      ? const Duration(seconds: 60)
      : _subsequentAdInterval;
  return timeSinceLastAd >= minInterval;
}
```

#### Обработка событий

```dart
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
    
    // Показ рекламы с контекстом video_exit (более мягкие условия)
    tryShowAd(context: 'video_exit', env: env)
        .then((result) {
          if (!result) {
            // Логирование причин, почему реклама не показалась
            debugPrint('⚠️ AdDisplayService: Реклама не показана');
          }
        })
        .catchError((error) {
          debugPrint('❌ AdDisplayService: Ошибка: $error');
        })
        .whenComplete(() {
          _isHandlingVideoExit = false;
        });
  } catch (e) {
    _isHandlingVideoExit = false;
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
  await tryShowAd(context: 'tab_click_$tabIndex', env: env);
}
```

---

## 🚀 Инициализация и конфигурация

### Интеграция в AppScope

В файле `lib/features/app/di/app_scope_register.dart`:

```dart
class AppScopeRegister {
  Future<AppScope> createScope(Environment env) async {
    // ... другие сервисы ...
    
    // Инициализация сервисов рекламы
    final subscriptionService = SubscriptionService();
    final adDisplayService = AdDisplayService();
    
    // Создание scope
    final scope = AppScope(
      // ... другие зависимости ...
      subscriptionService: subscriptionService,
      adDisplayService: adDisplayService,
    );
    
    // Инициализация сервисов после создания scope
    await subscriptionService.initialize();
    await adDisplayService.initialize(env);
    
    return scope;
  }
}
```

### Конфигурация интервалов

В `AdDisplayService`:

```dart
/// Интервал для первого показа (100 секунд)
static const Duration _firstAdInterval = Duration(seconds: 100);

/// Интервал для последующих показов (300 секунд)
static const Duration _subsequentAdInterval = Duration(seconds: 300);

/// Интервал для события закрытия видео (первый показ - 30 секунд)
static const Duration _videoExitFirstInterval = Duration(seconds: 30);

/// Интервал для события закрытия видео (последующие - 60 секунд)
static const Duration _videoExitSubsequentInterval = Duration(seconds: 60);
```

---

## 🎬 Логика показа рекламы

### Правила показа

1. **Первый показ**: через 100 секунд после запуска приложения
2. **Последующие показы**: через 300 секунд после предыдущего показа
3. **Событие закрытия видео**: более мягкие условия (30/60 секунд)
4. **Подписка активна**: реклама не показывается
5. **Реклама не готова**: автоматическая попытка загрузки

### Контексты показа

- `video_exit` - возврат из видеоплеера (более мягкие условия)
- `video_switch` - переключение видео
- `tab_click_0` - клик по табу 0
- `tab_click_1` - клик по табу 1
- и т.д.

---

## 🖼️ Интеграция в UI

### Показ рекламы при закрытии видео

В файле `lib/features/video_player/presentation/pages/video_player_screen.dart`:

```dart
class VideoPlayerScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Закрытие экрана
        Navigator.of(context).pop();
        
        // Показ рекламы после закрытия (не блокируем навигацию)
        AdDisplayService()
            .handleVideoExit(widget.appScope.env)
            .catchError((error) {
              debugPrint('❌ Ошибка показа рекламы: $error');
            });
        
        return true;
      },
      child: Scaffold(
        body: VideoPlayerWidget(...),
      ),
    );
  }
}
```

### Показ рекламы при клике по табу

В файле `lib/features/home/presentation/controllers/home_controller.dart`:

```dart
class HomeController {
  void onTabChanged(int index, Environment env) {
    // Обновление состояния таба
    _currentTabIndex.value = index;
    
    // Показ рекламы при переключении таба
    AdDisplayService().handleTabClick(index, env);
  }
}
```

### Показ рекламы при переключении видео

В файле `lib/features/video_player/presentation/managers/video_playlist_navigation_manager.dart`:

```dart
class VideoPlaylistNavigationManager {
  Future<void> switchToNextVideo(Environment env) async {
    // Переключение на следующее видео
    await _switchVideo(...);
    
    // Показ рекламы при переключении
    AdDisplayService().handleVideoSwitch(env);
  }
}
```

---

## 📡 Обработка событий

### Подписка на события рекламы

```dart
// В CasAdService
Stream<CasAdEvent> get events => _eventController.stream;

// Использование
_adService.events.listen((event) {
  switch (event.type) {
    case CasAdEventType.adLoaded:
      debugPrint('✅ Реклама загружена: ${event.adType}');
      break;
      
    case CasAdEventType.adFailedToLoad:
      debugPrint('❌ Ошибка загрузки: ${event.error}');
      break;
      
    case CasAdEventType.adShown:
      debugPrint('📺 Реклама показана: ${event.adType}');
      break;
      
    case CasAdEventType.adClosed:
      debugPrint('❌ Реклама закрыта: ${event.adType}');
      break;
  }
});
```

### События от нативной стороны

События автоматически обрабатываются в `CasAdService._setupEventListeners()`:

- `initializationCompleted` - инициализация завершена
- `initializationFailed` - ошибка инициализации
- `adLoaded` - реклама загружена
- `adFailedToLoad` - ошибка загрузки
- `adShown` - реклама показана
- `adClosed` - реклама закрыта
- `consentFlowCompleted` - Consent Flow завершен

---

## 🐛 Отладка и тестирование

### Включение debug режима

```dart
// При инициализации
await _adService.initialize(
  testAdMode: true,  // Тестовый режим рекламы
  debugMode: true,   // Подробное логирование
);
```

### Логирование

Все компоненты используют структурированное логирование с эмодзи:

- `📺` - операции с рекламой
- `✅` - успешные операции
- `❌` - ошибки
- `⚠️` - предупреждения
- `⏰` - временные интервалы
- `📊` - статистика

### Тестовые устройства

CAS SDK автоматически определяет тестовые устройства и показывает тестовую рекламу. Для добавления конкретного устройства:

```kotlin
// В CasAdPlugin.kt (TODO: требуется проверка API)
// CAS.settings.testDeviceIDs = setOf("DEVICE_ID")
```

### Проверка готовности рекламы

```dart
// Асинхронная проверка
final isReady = await _adService.isInterstitialReady();

// Синхронная проверка (использует кеш)
final isReadySync = _adService.isInterstitialReadySync();
```

---

## ⚠️ Частые проблемы и решения

### 1. Реклама не инициализируется

**Симптомы:**
- `CasAdService` не инициализирован
- Ошибка `ACTIVITY_NOT_AVAILABLE`

**Решение:**
- Убедитесь, что `Activity` доступна при инициализации
- Проверьте, что инициализация вызывается после создания `Activity`
- Используйте `isWaitingForInitializationEvent` для ожидания события

### 2. Consent Flow зависает

**Симптомы:**
- Таймаут инициализации (60 секунд)
- Инициализация не завершается

**Решение:**
- Это нормальное поведение - Consent Flow может быть открыт
- Используйте `_waitingForInitializationEvent` для ожидания события
- Событие `initializationCompleted` придет после закрытия Consent Flow

### 3. Реклама не показывается

**Симптомы:**
- `tryShowAd` возвращает `false`
- Нет ошибок в логах

**Решение:**
- Проверьте статус подписки (`SubscriptionService.checkSubscription()`)
- Проверьте интервалы времени (`_canShowAd()`)
- Проверьте готовность рекламы (`isInterstitialReady()`)
- Проверьте логи для детальной информации

### 4. Реклама показывается слишком часто

**Симптомы:**
- Реклама показывается чаще интервалов

**Решение:**
- Проверьте сохранение состояния (`_savePersistedState()`)
- Проверьте восстановление состояния (`_loadPersistedState()`)
- Убедитесь, что `_lastAdShownTime` правильно обновляется

### 5. "No Fill" ошибка

**Симптомы:**
- `adFailedToLoad` с кодом ошибки `3`
- Сообщение "No Fill"

**Решение:**
- Это нормальная ситуация - нет доступной рекламы
- Автоматическая повторная загрузка через 15 секунд
- Проверьте настройки CAS Manager ID в панели управления

### 6. Реклама не загружается автоматически

**Симптомы:**
- После закрытия рекламы следующая не загружается

**Решение:**
- Проверьте callback `onAdDismissed` в нативной стороне
- Проверьте автоматическую загрузку в `CasAdService`
- Проверьте флаг `_isLoadingInterstitial`

---

## 📊 Примеры использования

### Полный пример интеграции

```dart
// 1. Инициализация в AppScope
final adDisplayService = AdDisplayService();
await adDisplayService.initialize(env);

// 2. Показ рекламы при закрытии видео
AdDisplayService().handleVideoExit(env);

// 3. Показ рекламы при клике по табу
AdDisplayService().handleTabClick(0, env);

// 4. Проверка статуса подписки
final subscriptionService = SubscriptionService();
if (subscriptionService.checkSubscription()) {
  // Подписка активна - реклама не показывается
}

// 5. Подписка на события
_adService.events.listen((event) {
  debugPrint('Событие рекламы: ${event.type}');
});
```

### Пример обработки ошибок

```dart
try {
  final shown = await AdDisplayService().tryShowAd(
    context: 'video_exit',
    env: env,
  );
  
  if (!shown) {
    debugPrint('Реклама не показана - проверьте логи');
  }
} catch (e) {
  debugPrint('Ошибка показа рекламы: $e');
}
```

---

## 📚 Дополнительные ресурсы

- [CAS SDK Документация](https://docs.page/cleveradssolutions/docs/Android)
- [Consent Flow Документация](https://docs.page/cleveradssolutions/docs/Android/User-Consent-Flow)
- [Interstitial Ads Документация](https://docs.page/cleveradssolutions/docs/Android/Interstitial-Ads)
- [Rewarded Ads Документация](https://docs.page/cleveradssolutions/docs/Android/Rewarded-Ads)

---

## ✅ Чек-лист интеграции

- [ ] CAS Gradle Plugin добавлен в `build.gradle.kts`
- [ ] CAS ID настроен в `build.gradle.kts`
- [ ] `CasAdPlugin.kt` зарегистрирован
- [ ] `CasAdService` инициализирован в `AppScope`
- [ ] `AdDisplayService` инициализирован в `AppScope`
- [ ] Реклама показывается при закрытии видео
- [ ] Реклама показывается при клике по табам
- [ ] Проверка подписки работает корректно
- [ ] Интервалы показа настроены правильно
- [ ] Состояние сохраняется между сессиями
- [ ] Обработка ошибок реализована
- [ ] Логирование настроено для отладки
- [ ] Тестовый режим отключен перед релизом

---

**Последнее обновление**: 2025-01-09  
**Версия документации**: 1.0  
**Статус**: Активная разработка

