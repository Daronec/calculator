/// {@template memory_register.class}
/// Регистр памяти калькулятора.
///
/// Хранит одно значение в памяти с поддержкой операций:
/// - MC (clear) — очистить память
/// - MR (recall) — получить значение из памяти
/// - M+ (add) — добавить к памяти
/// - M- (subtract) — вычесть из памяти
///
/// Memory — это **внешний слой над результатом**, не часть выражения.
/// {@endtemplate}
class MemoryRegister {
  double _value = 0.0;
  bool _hasValue = false;

  /// Есть ли значение в памяти
  bool get hasValue => _hasValue;

  /// Текущее значение в памяти
  ///
  /// Возвращает 0.0, если память пуста.
  double get value => _value;

  /// Очистить память (MC)
  void clear() {
    _value = 0.0;
    _hasValue = false;
  }

  /// Сохранить значение в память
  void store(double v) {
    _value = v;
    _hasValue = true;
  }

  /// Добавить значение к памяти (M+)
  ///
  /// Если память пуста, сохраняет значение.
  /// Иначе добавляет к текущему значению.
  void add(double v) {
    if (_hasValue) {
      _value += v;
    } else {
      store(v);
    }
  }

  /// Вычесть значение из памяти (M-)
  ///
  /// Если память пуста, сохраняет отрицательное значение.
  /// Иначе вычитает из текущего значения.
  void subtract(double v) {
    if (_hasValue) {
      _value -= v;
    } else {
      store(-v);
    }
  }

  @override
  String toString() => hasValue ? 'M: $_value' : 'M: empty';
}

