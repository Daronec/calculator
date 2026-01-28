/// {@template pipe_spec.class}
/// Характеристики трубы (один источник истины).
///
/// Выбирается кнопкой Pipe Size и хранится в одном месте.
/// {@endtemplate}
class PipeSpec {
  /// Номинальный размер трубы (NPS) в дюймах
  final double npsInch;

  /// Наружный диаметр (OD) в дюймах
  final double odInch;

  /// Внутренний диаметр (ID) в дюймах
  final double idInch;

  /// {@macro pipe_spec.class}
  const PipeSpec({
    required this.npsInch,
    required this.odInch,
    required this.idInch,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PipeSpec &&
          runtimeType == other.runtimeType &&
          npsInch == other.npsInch &&
          odInch == other.odInch &&
          idInch == other.idInch;

  @override
  int get hashCode => npsInch.hashCode ^ odInch.hashCode ^ idInch.hashCode;
}
