import 'dart:async';
import 'dart:io';

/// Состояние сети.
enum NetworkState {
  /// Интернет доступен.
  online,
  
  /// Интернет недоступен.
  offline,
}

/// Монитор состояния интернет-соединения.
/// 
/// Отслеживает изменения состояния сети и уведомляет подписчиков через Stream.
/// Использует polling для проверки доступности сети (работает на Huawei без Google Services).
/// 
/// Проверка выполняется каждые 5 секунд.
/// 
/// Пример использования:
/// ```dart
/// final monitor = NetworkMonitor();
/// monitor.start();
/// monitor.stream.listen((state) {
///   print('Network state: $state');
/// });
/// ```
class NetworkMonitor {
  final _controller = StreamController<NetworkState>.broadcast();
  Timer? _timer;
  
  /// Период проверки состояния сети.
  static const Duration _checkInterval = Duration(seconds: 5);
  
  /// Таймаут для проверки доступности сети.
  static const Duration _checkTimeout = Duration(seconds: 2);
  
  /// Текущее состояние сети.
  NetworkState _lastState = NetworkState.online;
  
  /// Поток изменений состояния сети.
  Stream<NetworkState> get stream => _controller.stream;
  
  /// Текущее состояние сети.
  NetworkState get currentState => _lastState;
  
  /// Запустить мониторинг сети.
  /// 
  /// Начинает периодическую проверку состояния сети.
  /// Если мониторинг уже запущен, ничего не делает.
  void start() {
    if (_timer != null) return;
    
    _timer = Timer.periodic(_checkInterval, (_) => _check());
    // Выполняем первую проверку сразу
    _check();
  }
  
  /// Остановить мониторинг сети.
  /// 
  /// Прекращает периодическую проверку состояния сети.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }
  
  /// Освободить ресурсы.
  /// 
  /// Останавливает мониторинг и закрывает поток.
  void dispose() {
    stop();
    _controller.close();
  }
  
  /// Проверить состояние сети.
  Future<void> _check() async {
    final online = await _isOnline();
    final newState = online ? NetworkState.online : NetworkState.offline;
    
    // Отправляем событие только если состояние изменилось
    if (newState != _lastState) {
      _lastState = newState;
      _controller.add(newState);
    }
  }
  
  /// Проверить, доступен ли интернет.
  Future<bool> _isOnline() async {
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(_checkTimeout, onTimeout: () => <InternetAddress>[]);
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      // Любая ошибка (таймаут, DNS ошибка, нет сети) → считаем оффлайн
      return false;
    }
  }
}
