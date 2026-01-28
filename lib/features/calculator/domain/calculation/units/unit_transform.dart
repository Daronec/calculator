/// {@template unit_transform.class}
/// Преобразование единиц измерения.
///
/// Абстракция для преобразования значений между единицами измерения
/// и базовыми единицами. Поддерживает как линейные преобразования (множитель),
/// так и аффинные преобразования (масштаб + сдвиг) для температур.
/// {@endtemplate}
abstract class UnitTransform {
  /// Конвертировать значение в базовую единицу.
  double toBase(double value);

  /// Конвертировать значение из базовой единицы.
  double fromBase(double baseValue);
}

/// {@template linear_unit.class}
/// Линейное преобразование единиц измерения.
///
/// Используется для обычных единиц (длина, давление, вес и т.д.),
/// где конверсия выполняется простым умножением на коэффициент.
/// {@endtemplate}
class LinearUnit implements UnitTransform {
  /// Коэффициент преобразования в базовую единицу.
  final double factor;

  /// {@macro linear_unit.class}
  const LinearUnit(this.factor);

  @override
  double toBase(double value) => value * factor;

  @override
  double fromBase(double baseValue) => baseValue / factor;
}

/// {@template affine_unit.class}
/// Аффинное преобразование единиц измерения (масштаб + сдвиг).
///
/// Используется для температур, где конверсия требует не только масштабирования,
/// но и сдвига (offset). Например: °C → K: base = value + 273.15
///
/// Формула: base = a × value + b
/// Обратная: value = (base - b) / a
/// {@endtemplate}
class AffineUnit implements UnitTransform {
  /// Коэффициент масштабирования (a)
  final double a;

  /// Сдвиг (b)
  final double b;

  /// {@macro affine_unit.class}
  const AffineUnit({
    required this.a,
    required this.b,
  });

  @override
  double toBase(double value) => a * value + b;

  @override
  double fromBase(double baseValue) => (baseValue - b) / a;
}

