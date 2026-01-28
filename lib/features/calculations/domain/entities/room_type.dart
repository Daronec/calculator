
/// {@template room_type.class}
/// Тип помещения для расчета воздухообмена согласно СП 60.13330.2012.
/// {@endtemplate}
enum RoomType {
  /// Жилая комната
  livingRoom(
    name: 'Жилая комната',
    emoji: '🏠',
    airChangesPerHour: 1.0,
    airPerPerson: 30.0,
    description: 'Гостиная, зал',
    fixedAirFlow: 30.0, // м³/ч
  ),

  /// Спальня
  bedroom(
    name: 'Спальня',
    emoji: '🛏️',
    airChangesPerHour: 1.0,
    airPerPerson: 30.0,
    description: 'Спальная комната',
    fixedAirFlow: 30.0, // м³/ч
  ),

  /// Кухня с газовой плитой
  kitchenGas(
    name: 'Кухня (газовая плита)',
    emoji: '🔥',
    airChangesPerHour: 3.0,
    airPerPerson: 30.0,
    description: 'Кухня с газовой плитой',
    fixedAirFlow: 60.0, // м³/ч
  ),

  /// Кухня с электрической плитой
  kitchenElectric(
    name: 'Кухня (электрическая плита)',
    emoji: '⚡',
    airChangesPerHour: 2.0,
    airPerPerson: 30.0,
    description: 'Кухня с электрической плитой',
    fixedAirFlow: 40.0, // м³/ч
  ),

  /// Ванная комната
  bathroom(
    name: 'Ванная комната',
    emoji: '🛁',
    airChangesPerHour: 2.5,
    airPerPerson: 30.0,
    description: 'Ванная комната',
    fixedAirFlow: 25.0, // м³/ч
  ),

  /// Туалет
  toilet(
    name: 'Туалет',
    emoji: '🚽',
    airChangesPerHour: 3.0,
    airPerPerson: 30.0,
    description: 'Туалет',
    fixedAirFlow: 25.0, // м³/ч
  ),

  /// Офис
  office(
    name: 'Офис',
    emoji: '💼',
    airChangesPerHour: 2.5,
    airPerPerson: 40.0,
    description: 'Офисное помещение',
    fixedAirFlow: 60.0, // м³/ч
  ),

  /// Спортзал
  gym(
    name: 'Спортзал',
    emoji: '🏋️',
    airChangesPerHour: 4.5,
    airPerPerson: 80.0,
    description: 'Спортивный зал',
    fixedAirFlow: 80.0, // м³/ч
  ),

  /// Учебный класс
  classroom(
    name: 'Учебный класс',
    emoji: '🎓',
    airChangesPerHour: 4.5,
    airPerPerson: 40.0,
    description: 'Учебное помещение',
    fixedAirFlow: 40.0, // м³/ч
  );

  /// Название типа помещения.
  final String name;

  /// Эмодзи для типа помещения.
  final String emoji;

  /// Кратность воздухообмена в час.
  final double airChangesPerHour;

  /// Расход воздуха на одного человека (м³/ч).
  final double airPerPerson;

  /// Описание типа помещения.
  final String description;

  /// Фиксированный расход воздуха (м³/ч) - если есть.
  final double? fixedAirFlow;

  /// {@macro room_type.class}
  const RoomType({
    required this.name,
    required this.emoji,
    required this.airChangesPerHour,
    required this.airPerPerson,
    required this.description,
    this.fixedAirFlow,
  });
}
