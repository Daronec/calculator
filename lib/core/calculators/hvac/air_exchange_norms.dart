/// {@template air_exchange_norm.class}
/// Норматив кратности воздухообмена.
/// 
/// Справочные данные для разных типов помещений.
/// Это данные, не логика калькулятора.
/// {@endtemplate}
class AirExchangeNorm {
  /// Уникальный идентификатор норматива
  final String id;

  /// Название типа помещения
  final String title;

  /// Кратность воздухообмена (м³/ч на м²)
  final double m3hPerM2;

  /// {@macro air_exchange_norm.class}
  const AirExchangeNorm({
    required this.id,
    required this.title,
    required this.m3hPerM2,
  });
}

/// {@template air_exchange_norms.class}
/// Справочник нормативов кратности воздухообмена.
/// 
/// Содержит типовые значения для разных типов помещений.
/// {@endtemplate}
class AirExchangeNorms {
  /// Жилая комната
  static const livingRoom = AirExchangeNorm(
    id: 'living',
    title: 'Жилая комната',
    m3hPerM2: 3.0,
  );

  /// Спальня
  static const bedroom = AirExchangeNorm(
    id: 'bedroom',
    title: 'Спальня',
    m3hPerM2: 2.5,
  );

  /// Кухня
  static const kitchen = AirExchangeNorm(
    id: 'kitchen',
    title: 'Кухня',
    m3hPerM2: 6.0,
  );

  /// Ванная комната
  static const bathroom = AirExchangeNorm(
    id: 'bathroom',
    title: 'Ванная комната',
    m3hPerM2: 8.0,
  );

  /// Офис
  static const office = AirExchangeNorm(
    id: 'office',
    title: 'Офис',
    m3hPerM2: 4.0,
  );

  /// Все нормативы
  static const all = [
    livingRoom,
    bedroom,
    kitchen,
    bathroom,
    office,
  ];
}

