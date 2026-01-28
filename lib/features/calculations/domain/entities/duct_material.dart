/// {@template duct_material.class}
/// Материал воздуховода.
/// {@endtemplate}
enum DuctMaterial {
  /// Металл
  metal(
    name: 'Металл',
    emoji: '🔩',
    frictionCoefficient: 0.9,
    description: 'Металлический воздуховод',
    cost: 1.0,
  ),

  /// Пластик
  plastic(
    name: 'Пластик',
    emoji: '🧱',
    frictionCoefficient: 0.8,
    description: 'Пластиковый воздуховод',
    cost: 0.7,
  ),

  /// Гибкий
  flexible(
    name: 'Гибкий',
    emoji: '🪢',
    frictionCoefficient: 0.7,
    description: 'Гибкий воздуховод',
    cost: 0.5,
  ),

  /// Стекловолокно
  fiberglass(
    name: 'Стекловолокно',
    emoji: '🧬',
    frictionCoefficient: 0.85,
    description: 'Воздуховод из стекловолокна',
    cost: 0.8,
  ),

  /// Бетон
  concrete(
    name: 'Бетон',
    emoji: '🏗️',
    frictionCoefficient: 1.0,
    description: 'Бетонный воздуховод',
    cost: 1.2,
  ),

  /// Кирпич
  brick(
    name: 'Кирпич',
    emoji: '🧱',
    frictionCoefficient: 1.1,
    description: 'Кирпичный воздуховод',
    cost: 1.3,
  );

  /// Название материала.
  final String name;

  /// Эмодзи для материала.
  final String emoji;

  /// Коэффициент трения.
  final double frictionCoefficient;

  /// Описание материала.
  final String description;

  /// Относительная стоимость (1.0 = базовая стоимость).
  final double cost;

  /// {@macro duct_material.class}
  const DuctMaterial({
    required this.name,
    required this.emoji,
    required this.frictionCoefficient,
    required this.description,
    required this.cost,
  });

  /// Получить коэффициент трения для расчета
  double get friction => frictionCoefficient;

  /// Получить относительную стоимость
  double get relativeCost => cost;
}
