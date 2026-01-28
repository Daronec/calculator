/// {@template quantity.class}
/// Физическая величина.
/// 
/// Ключевая ось системы единиц измерения.
/// Никаких конвертаций между разными Quantity.
/// {@endtemplate}
enum Quantity {
  /// Длина
  length,

  /// Давление
  pressure,

  /// Температура
  temperature,

  /// Масса/Вес
  weight,

  /// Мощность
  power,

  /// Объем
  volume,

  /// Площадь
  area,

  /// Плотность
  density,

  /// Скорость потока
  flowRate,

  /// Крутящий момент
  torque,

  /// Момент
  moment,

  /// Электрический ток
  electricalCurrent,

  /// Электрическое напряжение
  electricalVoltage,

  /// Электрическая мощность
  electricalPower,

  /// Механическая мощность
  mechanicalPower,

  /// Вес жидкостей
  weightOfLiquids,

  /// Безразмерная величина (проценты, коэффициенты)
  dimensionless,

  /// Скорость (м/с, м/мин, фут/мин)
  velocity,
}

