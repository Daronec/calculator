package com.example.calc.calc

import android.app.Activity
import android.util.Log
// CAS SDK импорты - временно закомментированы, так как CAS SDK не зарегистрирован
// import com.cleveradssolutions.sdk.CAS
// import com.cleveradssolutions.sdk.CASInterstitial
// import com.cleveradssolutions.sdk.ConsentFlow
// import com.cleveradssolutions.sdk.api.AdContentInfo
// import com.cleveradssolutions.sdk.api.AdError
// import com.cleveradssolutions.sdk.api.AdFormat
// import com.cleveradssolutions.sdk.api.ScreenAdContentCallback
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// {@template cas_ad_plugin.class}
/// Нативный плагин для интеграции CAS рекламы.
/// {@endtemplate}
class CasAdPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    companion object {
        const val CHANNEL_NAME = "com.example.calc.calc/cas_ads"
        private const val EVENT_CHANNEL_NAME = "$CHANNEL_NAME/events"
        const val ANDROID_MANAGER_ID = "com.example.calc.calc"
        private const val TAG = "CasAdPlugin"
    }
    
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var activity: Activity? = null
    private var eventSink: EventChannel.EventSink? = null
    
    private var casInitialized = false
    // private var interstitialAd: CASInterstitial? = null  // Временно закомментировано
    
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        methodChannel.setMethodCallHandler(this)
        
        eventChannel = EventChannel(binding.binaryMessenger, EVENT_CHANNEL_NAME)
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
            }
            
            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })
    }
    
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }
    
    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }
    
    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }
    
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }
    
    override fun onDetachedFromActivity() {
        activity = null
    }
    
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> initializeCas(result, call)
            "loadInterstitial" -> loadInterstitial(result, call)
            "showInterstitial" -> showInterstitial(result)
            "isInterstitialReady" -> isInterstitialReady(result)
            else -> result.notImplemented()
        }
    }
    
    private fun initializeCas(result: MethodChannel.Result, call: MethodCall? = null) {
        // CAS SDK временно отключен, так как не зарегистрирован
        Log.w(TAG, "⚠️ CAS SDK отключен - не зарегистрирован в CAS.AI")
        result.error("INIT_ERROR", "CAS SDK не зарегистрирован", null)
        
        /* Временно закомментировано
        val currentActivity = activity
        if (currentActivity == null) {
            result.error("INIT_ERROR", "Activity не доступна", null)
            return
        }
        
        val testAdMode = call?.argument<Boolean>("testAdMode") ?: false
        val debugMode = call?.argument<Boolean>("debugMode") ?: false
        
        Log.d(TAG, "📺 Инициализация CAS SDK: testAdMode=$testAdMode, debugMode=$debugMode")
        
        // Создаем ConsentFlow с автоматическим показом
        val consentFlow = ConsentFlow(true)
            .withDismissListener { status ->
                // Обработка статусов Consent Flow
                Log.d(TAG, "📺 Consent Flow завершен: status=$status")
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
                    Log.d(TAG, "✅ CAS SDK инициализирован успешно")
                    sendEvent("initializationCompleted", emptyMap())
                    result.success(true)
                } else {
                    casInitialized = false
                    Log.e(TAG, "❌ Ошибка инициализации CAS SDK: ${config.error}")
                    sendEvent("initializationFailed", mapOf(
                        "error" to config.error.toString()
                    ))
                    result.error("INIT_ERROR", "Ошибка инициализации: ${config.error}", null)
                }
            }
            .build(currentActivity)
        */
    }
    
    private fun loadInterstitial(result: MethodChannel.Result, call: MethodCall? = null) {
        // CAS SDK временно отключен
        Log.w(TAG, "⚠️ CAS SDK отключен - загрузка рекламы невозможна")
        result.success(false)
        
        /* Временно закомментировано
        if (!casInitialized) {
            result.error("LOAD_ERROR", "CAS SDK не инициализирован", null)
            return
        }
        
        val currentActivity = activity ?: run {
            result.error("LOAD_ERROR", "Activity не доступна", null)
            return
        }
        
        Log.d(TAG, "📺 Загрузка интерстициальной рекламы")
        
        // Создаем или переиспользуем CASInterstitial
        if (interstitialAd == null) {
            interstitialAd = CASInterstitial(ANDROID_MANAGER_ID)
            
            // Настраиваем callback для событий
            val callback = object : ScreenAdContentCallback() {
                override fun onAdLoaded(ad: AdContentInfo) {
                    Log.d(TAG, "✅ Интерстициальная реклама загружена")
                    sendEvent("adLoaded", mapOf("adType" to "interstitial"))
                }
                
                override fun onAdFailedToLoad(format: AdFormat, error: AdError) {
                    Log.e(TAG, "❌ Ошибка загрузки интерстициальной рекламы: ${error.message}, код: ${error.code}")
                    sendEvent("adFailedToLoad", mapOf(
                        "adType" to "interstitial",
                        "error" to (error.message ?: ""),
                        "errorCode" to (error.code?.toString() ?: "")
                    ))
                }
                
                override fun onAdShowed(ad: AdContentInfo) {
                    Log.d(TAG, "📺 Интерстициальная реклама показана")
                    sendEvent("adShown", mapOf("adType" to "interstitial"))
                }
                
                override fun onAdDismissed(ad: AdContentInfo) {
                    Log.d(TAG, "📺 Интерстициальная реклама закрыта")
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
        */
    }
    
    private fun showInterstitial(result: MethodChannel.Result) {
        // CAS SDK временно отключен
        Log.w(TAG, "⚠️ CAS SDK отключен - показ рекламы невозможен")
        result.success(false)
        
        /* Временно закомментировано
        val currentActivity = activity
        if (currentActivity == null) {
            result.success(false)
            return
        }
        
        val ad = interstitialAd
        if (ad == null || !ad.isLoaded) {
            Log.w(TAG, "⚠️ Интерстициальная реклама не готова к показу")
            result.success(false)
            return
        }
        
        Log.d(TAG, "📺 Показ интерстициальной рекламы")
        ad.show(currentActivity)
        result.success(true)
        */
    }
    
    private fun isInterstitialReady(result: MethodChannel.Result) {
        // CAS SDK временно отключен
        result.success(false)
        
        /* Временно закомментировано
        val isReady = interstitialAd?.isLoaded ?: false
        result.success(isReady)
        */
    }
    
    private fun sendEvent(eventType: String, data: Map<String, Any>) {
        val event = mapOf(
            "type" to eventType,
            "data" to data
        )
        eventSink?.success(event)
    }
}

