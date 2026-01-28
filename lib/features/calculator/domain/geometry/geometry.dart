import 'dart:math' as math;

/// Чистые геометрические функции
/// 
/// Все функции работают с SI единицами (метры, радианы).
/// Без сервисов, без состояния, только чистые функции.

/// Площадь круга
/// 
/// Формула: A = π * (diameter / 2)²
/// 
/// [diameter_m] - диаметр в метрах
/// Возвращает площадь в квадратных метрах
double circleArea(double diameter_m) {
  return math.pi * math.pow(diameter_m / 2, 2);
}

/// Объем трубы
/// 
/// Формула: V = π * (ID/2)² * L
/// 
/// [innerDiameter_m] - внутренний диаметр в метрах
/// [length_m] - длина в метрах
/// Возвращает объем в кубических метрах
double pipeVolume({
  required double innerDiameter_m,
  required double length_m,
}) {
  return circleArea(innerDiameter_m) * length_m;
}

/// Окружность круга
/// 
/// Формула: C = π * diameter
/// 
/// [diameter_m] - диаметр в метрах
/// Возвращает длину окружности в метрах
double circleCircumference(double diameter_m) {
  return math.pi * diameter_m;
}

/// Площадь сектора круга
/// 
/// Формула: A = 0.5 * r² * angle_rad
/// 
/// [radius_m] - радиус в метрах
/// [angle_rad] - угол в радианах
/// Возвращает площадь в квадратных метрах
double sectorArea({
  required double radius_m,
  required double angle_rad,
}) {
  return 0.5 * math.pow(radius_m, 2) * angle_rad;
}
