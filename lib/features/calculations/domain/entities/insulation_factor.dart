/// {@template insulation_factor.class}
/// Коэффициент теплоизоляции помещения.
/// {@endtemplate}
enum InsulationFactor {
  /// Отличная теплоизоляция
  excellent(
    name: 'Отличная',
    emoji: '🛡️',
    coefficient: 0.5,
    description: 'Отличная теплоизоляция (новые материалы, двойные стекла)',
    energySavings: 0.4,
  ),

  /// Хорошая теплоизоляция
  good(
    name: 'Хорошая',
    emoji: '✅',
    coefficient: 0.7,
    description: 'Хорошая теплоизоляция (стандартные материалы)',
    energySavings: 0.25,
  ),

  /// Средняя теплоизоляция
  average(
    name: 'Средняя',
    emoji: '⚖️',
    coefficient: 1.0,
    description: 'Средняя теплоизоляция (обычные материалы)',
    energySavings: 0.1,
  ),

  /// Плохая теплоизоляция
  poor(
    name: 'Плохая',
    emoji: '❌',
    coefficient: 1.3,
    description: 'Плохая теплоизоляция (старые материалы, щели)',
    energySavings: 0.0,
  ),

  /// Очень плохая теплоизоляция
  veryPoor(
    name: 'Очень плохая',
    emoji: '🚫',
    coefficient: 1.6,
    description: 'Очень плохая теплоизоляция (большие потери тепла)',
    energySavings: -0.1,
  );

  /// Название уровня теплоизоляции.
  final String name;

  /// Эмодзи для уровня теплоизоляции.
  final String emoji;

  /// Коэффициент теплоизоляции.
  final double coefficient;

  /// Описание уровня теплоизоляции.
  final String description;

  /// Экономия энергии (относительно базового уровня).
  final double energySavings;

  /// {@macro insulation_factor.class}
  const InsulationFactor({
    required this.name,
    required this.emoji,
    required this.coefficient,
    required this.description,
    required this.energySavings,
  });

  /// Получить коэффициент для расчета
  double get factor => coefficient;

  /// Получить экономию энергии
  double get savings => energySavings;
}
