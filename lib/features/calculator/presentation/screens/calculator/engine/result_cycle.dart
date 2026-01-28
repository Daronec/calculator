/// {@template result_cycle.class}
/// Универсальный механизм циклирования результатов.
///
/// Это ядро Pipe Trades Pro UX - повторные нажатия кнопки
/// циклически переключают результаты (TRAV → FIT° → IARC → CARC → OARC).
///
/// Примеры циклов:
/// - Travel: TRAV → FIT° → IARC → CARC → OARC → TRAV
/// - Flow: GPM → CFM → CFS → L/S → M³/S → GPM
/// - Pressure: PSI → PSF → inHg → BAR → kPa → PSI
/// {@endtemplate}
class ResultCycle<T> {
  /// Список значений в цикле
  final List<T> values;

  /// Текущий индекс
  int _index = 0;

  /// {@macro result_cycle.class}
  ResultCycle(this.values) {
    if (values.isEmpty) {
      throw ArgumentError('ResultCycle не может быть пустым');
    }
  }

  /// Текущее значение
  T get current => values[_index];

  /// Есть ли следующее значение (цикл имеет смысл только если значений > 1)
  bool get hasNext => values.length > 1;

  /// Есть ли предыдущее значение
  bool get hasPrevious => values.length > 1;

  /// Количество значений в цикле
  int get length => values.length;

  /// Текущий индекс (0-based)
  int get currentIndex => _index;

  /// Перейти к следующему значению
  ///
  /// Возвращает новое текущее значение.
  /// Если достигнут конец списка, переходит к началу (циклически).
  T next() {
    if (!hasNext) {
      return current;
    }
    _index = (_index + 1) % values.length;
    return current;
  }

  /// Перейти к предыдущему значению
  ///
  /// Возвращает новое текущее значение.
  /// Если достигнуто начало списка, переходит к концу (циклически).
  T previous() {
    if (!hasPrevious) {
      return current;
    }
    _index = (_index - 1 + values.length) % values.length;
    return current;
  }

  /// Сбросить цикл в начальное состояние
  void reset() {
    _index = 0;
  }

  /// Перейти к конкретному индексу
  void goTo(int index) {
    if (index < 0 || index >= values.length) {
      throw RangeError('Индекс $index вне диапазона [0, ${values.length})');
    }
    _index = index;
  }

  @override
  String toString() {
    return 'ResultCycle(currentIndex=$_index, length=${values.length}, current=$current)';
  }
}
