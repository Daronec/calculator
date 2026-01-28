/// {@template equipment_type.class}
/// Тип оборудования для расчета вентиляции.
/// {@endtemplate}
enum EquipmentType {
  /// Газовая плита
  gasStove(
    name: 'Газовая плита',
    emoji: '🔥',
    coefficient: 1.0,
    description: 'Газовая плита для приготовления пищи',
    typicalPower: 15000, // BTU/час
  ),

  /// Электрическая плита
  electricStove(
    name: 'Электрическая плита',
    emoji: '⚡',
    coefficient: 0.8,
    description: 'Электрическая плита для приготовления пищи',
    typicalPower: 12000, // BTU/час
  ),

  /// Духовка
  oven(
    name: 'Духовка',
    emoji: '🔥',
    coefficient: 1.2,
    description: 'Духовой шкаф для выпечки',
    typicalPower: 18000, // BTU/час
  ),

  /// Вытяжка
  rangeHood(
    name: 'Вытяжка',
    emoji: '🌪️',
    coefficient: 0.6,
    description: 'Вытяжная система над плитой',
    typicalPower: 8000, // BTU/час
  ),

  /// Кондиционер
  airConditioner(
    name: 'Кондиционер',
    emoji: '❄️',
    coefficient: 1.5,
    description: 'Система кондиционирования воздуха',
    typicalPower: 24000, // BTU/час
  ),

  /// Компьютер/сервер
  computer(
    name: 'Компьютер/сервер',
    emoji: '💻',
    coefficient: 0.3,
    description: 'Компьютерное оборудование',
    typicalPower: 300, // Вт
  ),

  /// Освещение
  lighting(
    name: 'Освещение',
    emoji: '💡',
    coefficient: 0.1,
    description: 'Система освещения',
    typicalPower: 1000, // Вт
  ),

  /// Стиральная машина
  washingMachine(
    name: 'Стиральная машина',
    emoji: '🧺',
    coefficient: 0.9,
    description: 'Стиральная машина',
    typicalPower: 2000, // Вт
  ),

  /// Сушильная машина
  dryer(
    name: 'Сушильная машина',
    emoji: '🌪️',
    coefficient: 1.3,
    description: 'Сушильная машина для белья',
    typicalPower: 5000, // Вт
  ),

  /// Водонагреватель
  waterHeater(
    name: 'Водонагреватель',
    emoji: '🔥',
    coefficient: 1.1,
    description: 'Водонагреватель',
    typicalPower: 4000, // Вт
  ),

  /// Холодильник
  refrigerator(
    name: 'Холодильник',
    emoji: '❄️',
    coefficient: 0.4,
    description: 'Холодильник',
    typicalPower: 150, // Вт
  ),

  /// Микроволновая печь
  microwave(
    name: 'Микроволновая печь',
    emoji: '📡',
    coefficient: 0.7,
    description: 'Микроволновая печь',
    typicalPower: 1000, // Вт
  );

  /// Название типа оборудования.
  final String name;

  /// Эмодзи для типа оборудования.
  final String emoji;

  /// Коэффициент для расчета вентиляции.
  final double coefficient;

  /// Описание типа оборудования.
  final String description;

  /// Типичная мощность оборудования.
  final double typicalPower;

  /// {@macro equipment_type.class}
  const EquipmentType({
    required this.name,
    required this.emoji,
    required this.coefficient,
    required this.description,
    required this.typicalPower,
  });

  /// Получить коэффициент для расчета
  double get calculationCoefficient => coefficient;

  /// Получить типичную мощность в BTU/час
  double get typicalPowerInBtuPerHour {
    // Если мощность в ваттах, конвертируем в BTU/час
    if (typicalPower < 1000) {
      return typicalPower * 3.41214; // Вт в BTU/час
    }
    return typicalPower; // Уже в BTU/час
  }
}
