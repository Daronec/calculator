/// {@template electrical_calculation.class}
/// Электрические расчеты.
/// {@endtemplate}
class ElectricalCalculation {
  /// {@macro electrical_calculation.class}
  const ElectricalCalculation();

  /// Расчет ампер по вольтам и мощности
  /// Формула: I = P / V
  /// где I - ток в амперах, P - мощность в ваттах, V - напряжение в вольтах
  static double calculateAmpsFromVoltsAndPower({
    required double voltage, // Вольты
    required double power,   // Ватты
  }) {
    if (voltage == 0) {
      throw ArgumentError('Напряжение не может быть равно нулю');
    }
    return power / voltage;
  }

  /// Расчет вольт по амперам и мощности
  /// Формула: V = P / I
  /// где V - напряжение в вольтах, P - мощность в ваттах, I - ток в амперах
  static double calculateVoltsFromAmpsAndPower({
    required double current, // Амперы
    required double power,   // Ватты
  }) {
    if (current == 0) {
      throw ArgumentError('Ток не может быть равен нулю');
    }
    return power / current;
  }

  /// Расчет мощности по амперам и вольтам
  /// Формула: P = V * I
  /// где P - мощность в ваттах, V - напряжение в вольтах, I - ток в амперах
  static double calculatePowerFromAmpsAndVolts({
    required double voltage, // Вольты
    required double current, // Амперы
  }) {
    return voltage * current;
  }
}
