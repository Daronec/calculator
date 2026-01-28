/// {@template history_stack.class}
/// Стек истории для undo/redo операций.
///
/// Хранит состояния для возможности отмены и повтора изменений.
/// Ограничен размером [maxSize] элементов (по умолчанию 100).
/// {@endtemplate}
class HistoryStack<T> {
  final List<T> _undo = [];
  final List<T> _redo = [];
  
  /// Максимальный размер стека истории (по умолчанию 100).
  final int maxSize;

  /// {@macro history_stack.class}
  HistoryStack({this.maxSize = 100});

  /// Добавить состояние в историю
  void push(T state) {
    _undo.add(state);
    
    // Ограничиваем размер стека
    if (_undo.length > maxSize) {
      _undo.removeAt(0);
    }
    
    _redo.clear();
  }

  /// Отменить последнее изменение
  ///
  /// Возвращает предыдущее состояние или null, если история пуста.
  T? undo(T current) {
    if (_undo.isEmpty) return null;
    _redo.add(current);
    return _undo.removeLast();
  }

  /// Повторить отменённое изменение
  ///
  /// Возвращает следующее состояние или null, если нет отменённых изменений.
  T? redo(T current) {
    if (_redo.isEmpty) return null;
    _undo.add(current);
    return _redo.removeLast();
  }

  /// Проверить, можно ли отменить
  bool get canUndo => _undo.isNotEmpty;

  /// Проверить, можно ли повторить
  bool get canRedo => _redo.isNotEmpty;

  /// Очистить историю
  void clear() {
    _undo.clear();
    _redo.clear();
  }
}
