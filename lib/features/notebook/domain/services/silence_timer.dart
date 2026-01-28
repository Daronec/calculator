import 'dart:async';
import 'package:flutter/material.dart';

/// Таймер для отслеживания тишины во время голосового ввода.
/// 
/// Автоматически вызывает [onTimeout] если в течение [timeout] не было звука.
/// Используется для автоматической остановки записи после паузы в речи.
class SilenceTimer {
  /// Таймаут тишины перед автоматической остановкой.
  final Duration timeout;

  /// Callback, вызываемый при достижении таймаута.
  final VoidCallback onTimeout;

  Timer? _timer;

  /// Создать таймер тишины.
  /// 
  /// [timeout] - длительность тишины перед вызовом [onTimeout]
  /// [onTimeout] - callback, вызываемый при достижении таймаута
  SilenceTimer({
    required this.timeout,
    required this.onTimeout,
  });

  /// Сбросить таймер (начать отсчёт заново).
  /// 
  /// Вызывается при обнаружении звука выше порога.
  void reset() {
    _timer?.cancel();
    _timer = Timer(timeout, onTimeout);
  }

  /// Остановить таймер.
  /// 
  /// Вызывается при завершении записи, отмене или получении результата.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Освободить ресурсы.
  void dispose() {
    stop();
  }
}
