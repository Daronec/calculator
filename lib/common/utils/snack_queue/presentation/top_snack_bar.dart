import 'package:calc/common/utils/snack_queue/presentation/snack_message_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easy_dialogs/flutter_easy_dialogs.dart';

/// Display information for the snack.
@immutable
class TopSnackBar {
  /// Message in the snack.
  final String message;

  /// Type of message.
  final SnackMessageType messageType;

  /// Snack display time.
  final DateTime showTime;

  /// Decoration for animation.
  ///
  /// Sets the type of the SnackBar animation. Default is [EasyDialogDecoration.none].
  final EasyDialogDecoration dialogDecoration;

  /// Animation configuration.
  ///
  /// Sets the animation configuration for the SnackBar (durattion, startValue, etc.).
  /// Default is [EasyDialogAnimationConfiguration.bounded].
  final EasyDialogAnimationConfiguration animationConfiguration;

  /// Длительность автоматического скрытия уведомления.
  /// 
  /// Если null, уведомление не скрывается автоматически.
  /// По умолчанию: 3 секунды для success/warning, 5 секунд для error.
  final Duration? autoHideDuration;

  static const _defaultDialogDecoration = EasyDialogDecoration.combine([
    EasyDialogAnimation.expansion(),
  ]);
  static const _defaultAnimationConfiguration =
      EasyDialogAnimationConfiguration.bounded();

  /// Create an instance [TopSnackBar].
  TopSnackBar({
    required this.message,
    required this.messageType,
    EasyDialogDecoration? dialogDecoration,
    EasyDialogAnimationConfiguration? animationConfiguration,
    Duration? autoHideDuration,
  }) : showTime = DateTime.now(),
       dialogDecoration = dialogDecoration ?? _defaultDialogDecoration,
       animationConfiguration =
           animationConfiguration ?? _defaultAnimationConfiguration,
       autoHideDuration = autoHideDuration ?? _getDefaultAutoHideDuration(messageType);

  /// Получить длительность автоматического скрытия по умолчанию в зависимости от типа сообщения
  static Duration _getDefaultAutoHideDuration(SnackMessageType messageType) {
    return switch (messageType) {
      SnackMessageType.error => const Duration(seconds: 5),
      SnackMessageType.warning => const Duration(seconds: 3),
      SnackMessageType.success => const Duration(seconds: 3),
    };
  }

  @override
  String toString() {
    return 'TopSnackBar{messageType: $messageType, message: $message';
  }
}
