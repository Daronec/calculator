import 'package:calc/core/units/unit.dart';

/// {@template conversion_state.class}
/// Состояние конвертации единиц измерения.
///
/// Конвертация = отдельный конечный автомат, не смешивается с вводом и calculate().
/// 
/// ❗ ПРАВИЛА:
/// - Unit никогда не пишет в expression
/// - Conv — модальный режим
/// - Unit выбирается ТОЛЬКО в Conv
/// - Conversion не использует calculate()
/// {@endtemplate}
class ConversionState {
  /// Исходное значение для конвертации
  final double? sourceValue;

  /// Исходная единица измерения
  final Unit? sourceUnit;

  /// Целевая единица измерения
  final Unit? targetUnit;

  const ConversionState({
    this.sourceValue,
    this.sourceUnit,
    this.targetUnit,
  });

  /// Готово ли состояние для выполнения конвертации
  /// 
  /// Все три параметра должны быть установлены
  bool get isReady =>
      sourceValue != null &&
      sourceUnit != null &&
      targetUnit != null;

  /// Создать копию с измененными полями
  ConversionState copyWith({
    double? sourceValue,
    Unit? sourceUnit,
    Unit? targetUnit,
  }) {
    return ConversionState(
      sourceValue: sourceValue ?? this.sourceValue,
      sourceUnit: sourceUnit ?? this.sourceUnit,
      targetUnit: targetUnit ?? this.targetUnit,
    );
  }

  /// Создать пустое состояние
  static ConversionState empty() {
    return const ConversionState();
  }

  @override
  String toString() {
    return 'ConversionState('
        'sourceValue=$sourceValue, '
        'sourceUnit=${sourceUnit?.symbol}, '
        'targetUnit=${targetUnit?.symbol}, '
        'isReady=$isReady)';
  }
}
