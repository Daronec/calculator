import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// {@template subscription_service.class}
/// Сервис для проверки статуса подписки пользователя.
/// В текущей реализации является заглушкой - всегда возвращает false (подписка не активна).
/// В будущем можно интегрировать с реальной системой подписок (например, RevenueCat, Google Play Billing).
/// {@endtemplate}
class SubscriptionService {
  static final SubscriptionService _instance = SubscriptionService._internal();
  factory SubscriptionService() => _instance;
  
  static const String _subscriptionKey = 'subscription_active';
  bool _isInitialized = false;
  SharedPreferences? _prefs;
  
  SubscriptionService._internal();
  
  /// Инициализация сервиса
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }
    
    try {
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
      debugPrint('✅ SubscriptionService: Инициализирован');
    } catch (e) {
      debugPrint('❌ SubscriptionService: Ошибка инициализации: $e');
    }
  }
  
  /// Проверка, активна ли подписка
  /// В текущей реализации всегда возвращает false
  bool checkSubscription() {
    if (!_isInitialized) {
      return false;
    }
    
    // TODO: Интегрировать с реальной системой подписок
    // Пока используем заглушку - всегда возвращаем false
    final isActive = _prefs?.getBool(_subscriptionKey) ?? false;
    
    // Для отладки можно временно включить подписку
    // return true; // Раскомментировать для тестирования без рекламы
    
    return isActive;
  }
  
  /// Установить статус подписки (для тестирования)
  Future<void> setSubscriptionActive(bool active) async {
    if (!_isInitialized) {
      await initialize();
    }
    
    await _prefs?.setBool(_subscriptionKey, active);
    debugPrint('📺 SubscriptionService: Статус подписки изменен: $active');
  }
  
  /// Сбросить статус подписки
  Future<void> resetSubscription() async {
    await setSubscriptionActive(false);
  }
}

