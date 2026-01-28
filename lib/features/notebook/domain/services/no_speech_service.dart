/// Voice input intentionally removed.
/// Reasons:
/// - Huawei devices without GMS
/// - APK size constraints
/// - Runtime download not allowed
/// Decision: product does NOT support voice input.

import 'dart:async';

/// Заглушка для SpeechService - голосовой ввод отключен.
/// Используется для обратной совместимости интерфейсов.
class NoSpeechService {
  Future<bool> ensureInitialized() async => false;
  
  Future<bool> isAvailable() async => false;
  
  Future<void> startListening({
    required void Function(String text) onResult,
    required void Function() onDone,
    required void Function(Object error) onError,
    void Function(double level)? onSoundLevel,
    void Function(String status)? onStatus,
  }) async {
    onError(Exception('Voice input is not supported'));
  }
  
  Future<void> stop() async {}
  
  Future<void> cancel() async {}
  
  void dispose() {}
}
