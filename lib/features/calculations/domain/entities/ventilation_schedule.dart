/// {@template ventilation_schedule.class}
/// График работы вентиляции.
/// {@endtemplate}
enum VentilationSchedule {
  /// Постоянная вентиляция
  continuous(
    name: 'Постоянная',
    emoji: '🔄',
    usageFactor: 1.0,
    description: 'Вентиляция работает постоянно',
    hoursPerDay: 24,
  ),

  /// Периодическая вентиляция
  periodic(
    name: 'Периодическая',
    emoji: '⏰',
    usageFactor: 0.7,
    description: 'Вентиляция включается по таймеру',
    hoursPerDay: 16,
  ),

  /// По датчику движения
  motionSensor(
    name: 'По датчику движения',
    emoji: '👤',
    usageFactor: 0.5,
    description: 'Вентиляция включается при обнаружении движения',
    hoursPerDay: 8,
  ),

  /// По датчику влажности
  humiditySensor(
    name: 'По датчику влажности',
    emoji: '💧',
    usageFactor: 0.6,
    description: 'Вентиляция включается при повышении влажности',
    hoursPerDay: 12,
  ),

  /// По датчику температуры
  temperatureSensor(
    name: 'По датчику температуры',
    emoji: '🌡️',
    usageFactor: 0.8,
    description: 'Вентиляция включается при повышении температуры',
    hoursPerDay: 18,
  ),

  /// Ручное управление
  manual(
    name: 'Ручное управление',
    emoji: '👆',
    usageFactor: 0.3,
    description: 'Вентиляция включается вручную',
    hoursPerDay: 6,
  ),

  /// Рабочие часы
  workingHours(
    name: 'Рабочие часы',
    emoji: '🕐',
    usageFactor: 0.4,
    description: 'Вентиляция работает только в рабочие часы',
    hoursPerDay: 8,
  );

  /// Название графика работы.
  final String name;

  /// Эмодзи для графика работы.
  final String emoji;

  /// Коэффициент использования.
  final double usageFactor;

  /// Описание графика работы.
  final String description;

  /// Часов в день работы.
  final int hoursPerDay;

  /// {@macro ventilation_schedule.class}
  const VentilationSchedule({
    required this.name,
    required this.emoji,
    required this.usageFactor,
    required this.description,
    required this.hoursPerDay,
  });

  /// Получить коэффициент использования для расчета
  double get usage => usageFactor;

  /// Получить количество часов работы в день
  int get hours => hoursPerDay;
}
