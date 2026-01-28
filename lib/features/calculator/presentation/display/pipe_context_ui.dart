/// UI-модель контекста трубы
/// 
/// Используется ТОЛЬКО в UI-слое для отображения информации о выбранной трубе.
/// 
/// ❗ ПРАВИЛО: Это UI-only модель, не доменная.
/// Pipe Context отображается как read-only информация,
/// никогда не попадает в Main результат.
class PipeContextUi {
  /// Материал трубы (например, "STEEL", "PVC", "COPPER")
  final String material;

  /// Номинальный размер трубы в дюймах (например, 2.0)
  final double nominalInch;

  /// Schedule (опционально, например, "40", "80")
  final String? schedule;

  /// Наружный диаметр в мм (опционально)
  final String? od;

  /// Внутренний диаметр в мм (опционально)
  final String? id;

  /// Создать UI-модель контекста трубы
  /// 
  /// [material] - материал трубы (например, "steel", "pvc", "copper")
  /// [nominalInch] - номинальный размер в дюймах
  /// [schedule] - schedule трубы (опционально)
  /// [od] - наружный диаметр в мм (опционально)
  /// [id] - внутренний диаметр в мм (опционально)
  const PipeContextUi({
    required this.material,
    required this.nominalInch,
    this.schedule,
    this.od,
    this.id,
  });

  /// Пустой контекст трубы (труба не выбрана)
  /// 
  /// Используется для начального состояния, когда труба ещё не выбрана.
  static const empty = PipeContextUi(
    material: '',
    nominalInch: 0.0,
  );

  /// Проверка, есть ли данные для отображения
  /// 
  /// Возвращает true, если материал и размер заданы.
  bool get hasData => material.isNotEmpty && nominalInch > 0;

  /// Форматированный размер для отображения
  String get formattedSize {
    if (nominalInch == nominalInch.toInt()) {
      return '${nominalInch.toInt()}"';
    }
    return '$nominalInch"';
  }

  /// Форматированный материал для отображения
  String get formattedMaterial => material.toUpperCase();
}
