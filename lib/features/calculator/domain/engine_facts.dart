import 'hydraulics/flow_regime.dart';

/// Факты о выполнении расчета в Engine
/// 
/// Эти факты используются для проверки контрактных инвариантов,
/// но НЕ влияют на результат расчета и НЕ уходят в UI.
/// 
/// См. ENGINE_RULES.md и contracts/calculator_engine.yaml для подробностей.
class EngineFacts {
  /// Использовались ли производные значения в расчете
  /// 
  /// Согласно контракту DERIVED_IS_READONLY, это должно быть false
  final bool derivedUsedInCalculation;

  /// Присутствуют ли местные потери в расчете
  final bool localLossesPresent;

  /// Был ли вычислен коэффициент трения
  final bool frictionFactorComputed;

  /// Режим течения (если применимо)
  final FlowRegime? flowRegime;

  /// Число Рейнольдса (если вычислялось)
  final double? reynoldsNumber;

  /// Использовалась ли формула для турбулентного режима
  /// при ламинарном течении (нарушение контракта)
  final bool turbulentFormulaUsedInLaminar;

  const EngineFacts({
    required this.derivedUsedInCalculation,
    required this.localLossesPresent,
    required this.frictionFactorComputed,
    this.flowRegime,
    this.reynoldsNumber,
    this.turbulentFormulaUsedInLaminar = false,
  });

  /// Факты по умолчанию (для расчетов, где они не применимы)
  factory EngineFacts.default_() {
    return const EngineFacts(
      derivedUsedInCalculation: false,
      localLossesPresent: false,
      frictionFactorComputed: false,
    );
  }

  /// Создать факты для гидравлического расчета
  factory EngineFacts.forHydraulics({
    required bool localLossesPresent,
    required bool frictionFactorComputed,
    required FlowRegime flowRegime,
    required double reynoldsNumber,
    bool turbulentFormulaUsedInLaminar = false,
  }) {
    return EngineFacts(
      derivedUsedInCalculation: false, // Согласно контракту
      localLossesPresent: localLossesPresent,
      frictionFactorComputed: frictionFactorComputed,
      flowRegime: flowRegime,
      reynoldsNumber: reynoldsNumber,
      turbulentFormulaUsedInLaminar: turbulentFormulaUsedInLaminar,
    );
  }

  @override
  String toString() {
    final parts = <String>[
      'derivedUsedInCalculation: $derivedUsedInCalculation',
      'localLossesPresent: $localLossesPresent',
      'frictionFactorComputed: $frictionFactorComputed',
    ];
    
    if (flowRegime != null) {
      parts.add('flowRegime: $flowRegime');
    }
    
    if (reynoldsNumber != null) {
      parts.add('reynoldsNumber: $reynoldsNumber');
    }
    
    if (turbulentFormulaUsedInLaminar) {
      parts.add('⚠️ turbulentFormulaUsedInLaminar: true');
    }
    
    return 'EngineFacts(${parts.join(', ')})';
  }
}

