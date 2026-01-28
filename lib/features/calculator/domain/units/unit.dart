/// Единицы измерения
/// 
/// Все единицы сгруппированы по категориям для удобства использования.
enum Unit {
  // Длина
  meter,
  millimeter,
  centimeter,
  kilometer,
  inch,
  foot,
  yard,

  // Площадь
  squareMeter,
  squareInch,
  squareFoot,

  // Объем
  cubicMeter,
  cubicInch,
  cubicFoot,
  liter,
  gallon,

  // Масса
  kilogram,
  gram,
  pound,
  ounce,

  // Температура
  celsius,
  fahrenheit,
  kelvin,

  // Давление
  pascal,
  bar,
  psi,
  atmosphere,

  // Скорость
  metersPerSecond,
  kilometersPerHour,
  milesPerHour,
  feetPerSecond,

  // Поток (объемный расход)
  cubicMetersPerSecond,
  litersPerSecond,
  gallonsPerMinute,
  cubicFeetPerMinute,
  cubicFeetPerSecond,

  // Углы
  radian,
  degree,
}
