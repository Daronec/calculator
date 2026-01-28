/// {@template pipe_spec.class}
/// Спецификация трубы с характеристиками.
/// Содержит данные о номинальном размере, внешнем и внутреннем диаметрах,
/// толщине стенки, весе на фут и площади внутреннего сечения.
/// {@endtemplate}
class PipeSpec {
  /// Номинальный размер трубы в дюймах
  final double nominalInch;

  /// Внешний диаметр (OD - Outside Diameter) в дюймах
  final double odInch;

  /// Внутренний диаметр (ID - Inside Diameter) в дюймах
  final double idInch;

  /// Толщина стенки (Thickness) в дюймах
  final double thkInch;

  /// Вес на фут в фунтах
  final double poundPerFoot;

  /// Площадь внутреннего сечения в квадратных дюймах
  final double areaSqInch;

  /// {@macro pipe_spec.class}
  const PipeSpec({
    required this.nominalInch,
    required this.odInch,
    required this.idInch,
    required this.thkInch,
    required this.poundPerFoot,
    required this.areaSqInch,
  });

  /// Создать PipeSpec из JSON
  factory PipeSpec.fromJson(Map<String, dynamic> json) {
    return PipeSpec(
      nominalInch: (json['nominalInch'] as num).toDouble(),
      odInch: (json['odInch'] as num).toDouble(),
      idInch: (json['idInch'] as num).toDouble(),
      thkInch: (json['thkInch'] as num).toDouble(),
      poundPerFoot: (json['poundPerFoot'] as num).toDouble(),
      areaSqInch: (json['areaSqInch'] as num).toDouble(),
    );
  }

  /// Преобразовать PipeSpec в JSON
  Map<String, dynamic> toJson() {
    return {
      'nominalInch': nominalInch,
      'odInch': odInch,
      'idInch': idInch,
      'thkInch': thkInch,
      'poundPerFoot': poundPerFoot,
      'areaSqInch': areaSqInch,
    };
  }

  @override
  String toString() {
    return 'PipeSpec(nominal: $nominalInch", OD: $odInch", ID: $idInch", '
        'thickness: $thkInch", weight: $poundPerFoot lb/ft, area: $areaSqInch in²)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PipeSpec &&
        other.nominalInch == nominalInch &&
        other.odInch == odInch &&
        other.idInch == idInch &&
        other.thkInch == thkInch &&
        other.poundPerFoot == poundPerFoot &&
        other.areaSqInch == areaSqInch;
  }

  @override
  int get hashCode {
    return Object.hash(
      nominalInch,
      odInch,
      idInch,
      thkInch,
      poundPerFoot,
      areaSqInch,
    );
  }
}
