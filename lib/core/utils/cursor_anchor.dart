import 'package:flutter/material.dart';

/// Якорь позиции курсора для sticky-cursor функциональности.
/// 
/// Захватывает позицию курсора перед программными изменениями текста
/// и позволяет восстановить видимость курсора после изменений.
/// 
/// Используется для предотвращения "прыжков" экрана при:
/// - voice-вставке
/// - undo/redo
/// - восстановлении draft
/// - bulk-insert операциях
class CursorAnchor {
  /// Захваченная позиция курсора (offset в тексте)
  int? _offset;

  /// Захватить текущую позицию курсора из контроллера.
  /// 
  /// Сохраняет позицию курсора для последующего восстановления видимости.
  void capture(TextEditingController controller) {
    final selection = controller.selection;
    if (selection.isValid) {
      _offset = selection.extentOffset;
    } else {
      _offset = null;
    }
  }

  /// Получить захваченную позицию курсора.
  /// 
  /// Возвращает `null`, если позиция не была захвачена.
  int? get offset => _offset;

  /// Очистить захваченную позицию.
  void clear() {
    _offset = null;
  }

  /// Проверить, есть ли захваченная позиция.
  bool get hasOffset => _offset != null;
}
