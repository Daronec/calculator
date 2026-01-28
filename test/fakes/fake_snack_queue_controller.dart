import 'package:calc/common/utils/snack_queue/presentation/snack_message_type.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_queue_controller.dart';
import 'package:flutter_easy_dialogs/flutter_easy_dialogs.dart';

/// Фейковый контроллер очереди снеков для тестов.
class FakeSnackQueueController implements SnackQueueController {
  final List<SnackCall> calls = [];

  @override
  void addSnack(
    String message, {
    required SnackMessageType messageType,
    EasyDialogDecoration? dialogDecoration,
    EasyDialogAnimationConfiguration? animationConfiguration,
  }) {
    calls.add(SnackCall(
      message: message,
      messageType: messageType,
    ));
  }

  @override
  void clearSnackQueue(DateTime closeTime) {
    // Для тестов не требуется
  }

  /// Сбросить состояние для следующего теста.
  void reset() {
    calls.clear();
  }
}

/// Запись о вызове addSnack.
class SnackCall {
  final String message;
  final SnackMessageType messageType;

  SnackCall({
    required this.message,
    required this.messageType,
  });
}
