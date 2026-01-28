/// {@template plumbing_fixture.class}
/// Сантехническое оборудование для расчета воздухообмена.
/// {@endtemplate}
enum PlumbingFixture {
  /// Унитаз
  toilet(
    name: 'Унитаз',
    emoji: '🚽',
    airChangesPerHour: 50,
    description: 'Стандартный унитаз',
  ),

  /// Душ
  shower(
    name: 'Душ',
    emoji: '🚿',
    airChangesPerHour: 50,
    description: 'Душевая кабина или ванна с душем',
  ),

  /// Ванна
  bathtub(
    name: 'Ванна',
    emoji: '🛁',
    airChangesPerHour: 50,
    description: 'Обычная ванна',
  ),

  /// Гидромассажная ванна
  jacuzzi(
    name: 'Гидромассажная ванна',
    emoji: '♨️',
    airChangesPerHour: 100,
    description: 'Джакузи или гидромассажная ванна',
  );

  /// Название оборудования
  final String name;

  /// Эмодзи для отображения
  final String emoji;

  /// Воздухообмен в час для данного оборудования
  final int airChangesPerHour;

  /// Описание оборудования
  final String description;

  /// {@macro plumbing_fixture.class}
  const PlumbingFixture({
    required this.name,
    required this.emoji,
    required this.airChangesPerHour,
    required this.description,
  });
}
