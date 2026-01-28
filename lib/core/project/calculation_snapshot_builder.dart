import '../calculators/calculator.dart';
import '../calculators/field_id.dart';
import '../calculators/result.dart';
import '../units/unit_value.dart';
import 'calculation_snapshot.dart';

/// {@template calculation_snapshot_builder.class}
/// Сборщик снимков расчётов.
/// 
/// Создаёт CalculationSnapshot из данных CalculatorRunner.
/// Все значения переводятся в базовые единицы для последующего восстановления.
/// {@endtemplate}
class CalculationSnapshotBuilder {
  /// Создать снимок из входных данных и результатов
  /// 
  /// [calculator] — калькулятор, который выполнял расчёт
  /// [input] — входные данные (FieldId -> UnitValue)
  /// [results] — результаты расчёта
  static CalculationSnapshot build({
    required Calculator calculator,
    required Map<FieldId, UnitValue> input,
    required List<CalculationResult> results,
  }) {
    // Переводим входные данные в базовые единицы
    final inputBaseValues = <String, double>{};
    final inputUnits = <String, String>{};

    for (final entry in input.entries) {
      inputBaseValues[entry.key.value] = entry.value.inBase;
      inputUnits[entry.key.value] = entry.value.unit.id;
    }

    // Сохраняем результаты в базовых единицах
    final resultsBaseValues = <String, double>{};
    for (final result in results) {
      resultsBaseValues[result.label] = result.value.inBase;
    }

    return CalculationSnapshot(
      inputBaseValues: inputBaseValues,
      inputUnits: inputUnits,
      resultsBaseValues: resultsBaseValues,
    );
  }
}

