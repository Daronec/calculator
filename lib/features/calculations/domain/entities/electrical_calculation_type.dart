/// {@template electrical_calculation_type.class}
/// Типы электрических расчетов.
/// {@endtemplate}
enum ElectricalCalculationType {
  /// Расчет ампер по вольтам и мощности
  ampsFromVoltsPower(
    name: 'Амперы',
    description: 'Расчет силы тока по напряжению и мощности',
    formula: 'I = P / U',
    unit: 'А',
  ),

  /// Расчет вольт по амперам и мощности
  voltsFromAmpsPower(
    name: 'Вольты',
    description: 'Расчет напряжения по силе тока и мощности',
    formula: 'U = P / I',
    unit: 'В',
  ),

  /// Расчет мощности по амперам и вольтам
  powerFromAmpsVolts(
    name: 'Мощность',
    description: 'Расчет мощности по силе тока и напряжению',
    formula: 'P = U × I',
    unit: 'Вт',
  );

  /// Название параметра
  final String name;

  /// Описание расчета
  final String description;

  /// Формула расчета
  final String formula;

  /// Единица измерения
  final String unit;

  /// {@macro electrical_calculation_type.class}
  const ElectricalCalculationType({
    required this.name,
    required this.description,
    required this.formula,
    required this.unit,
  });
}
