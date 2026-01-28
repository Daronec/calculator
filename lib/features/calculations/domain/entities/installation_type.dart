/// {@template installation_type.class}
/// Тип установки вентилятора.
/// {@endtemplate}
enum InstallationType {
  /// Настенный
  wallMounted(
    name: 'Настенный',
    emoji: '🧱',
    efficiencyCoefficient: 0.8,
    description: 'Вентилятор, установленный в стене',
    noiseLevel: 45, // дБ
  ),

  /// Потолочный
  ceilingMounted(
    name: 'Потолочный',
    emoji: '🏠',
    efficiencyCoefficient: 0.9,
    description: 'Вентилятор, установленный в потолке',
    noiseLevel: 40, // дБ
  ),

  /// Канальный
  ductMounted(
    name: 'Канальный',
    emoji: '📏',
    efficiencyCoefficient: 0.7,
    description: 'Вентилятор, установленный в воздуховоде',
    noiseLevel: 35, // дБ
  ),

  /// Оконный
  windowMounted(
    name: 'Оконный',
    emoji: '🪟',
    efficiencyCoefficient: 0.6,
    description: 'Вентилятор, установленный в окне',
    noiseLevel: 50, // дБ
  ),

  /// Вытяжной зонт
  exhaustHood(
    name: 'Вытяжной зонт',
    emoji: '🌪️',
    efficiencyCoefficient: 0.85,
    description: 'Вытяжной зонт над плитой',
    noiseLevel: 55, // дБ
  ),

  /// Осевой
  axial(
    name: 'Осевой',
    emoji: '🌀',
    efficiencyCoefficient: 0.75,
    description: 'Осевой вентилятор',
    noiseLevel: 42, // дБ
  ),

  /// Центробежный
  centrifugal(
    name: 'Центробежный',
    emoji: '🌪️',
    efficiencyCoefficient: 0.8,
    description: 'Центробежный вентилятор',
    noiseLevel: 38, // дБ
  );

  /// Название типа установки.
  final String name;

  /// Эмодзи для типа установки.
  final String emoji;

  /// Коэффициент эффективности.
  final double efficiencyCoefficient;

  /// Описание типа установки.
  final String description;

  /// Уровень шума в дБ.
  final double noiseLevel;

  /// {@macro installation_type.class}
  const InstallationType({
    required this.name,
    required this.emoji,
    required this.efficiencyCoefficient,
    required this.description,
    required this.noiseLevel,
  });

  /// Получить коэффициент эффективности для расчета
  double get efficiency => efficiencyCoefficient;

  /// Получить уровень шума
  double get noise => noiseLevel;
}
