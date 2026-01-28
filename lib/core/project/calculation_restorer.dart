import '../calculators/calculator_registry.dart';
import '../calculators/field_id.dart';
import '../calculators/result.dart';
import '../units/unit.dart';
import '../units/unit_value.dart';
import '../units/units_registry.dart';
import 'calculation_entry.dart';

/// {@template calculation_restorer.class}
/// Восстановитель расчётов из снимков.
/// 
/// Восстанавливает входные данные и результаты из CalculationSnapshot
/// для отображения в CalculatorRunner.
/// {@endtemplate}
class CalculationRestorer {
  /// Восстановить входные данные из снимка
  /// 
  /// [entry] — запись расчёта
  /// 
  /// Возвращает Map с FieldId и UnitValue для предзаполнения CalculatorRunner.
  static Map<FieldId, UnitValue> restoreInput(CalculationEntry entry) {
    final descriptor = CalculatorRegistry.findById(entry.calculatorId);
    if (descriptor == null) {
      throw StateError('Calculator ${entry.calculatorId} not found');
    }
    final calculator = descriptor.calculator;

    final input = <FieldId, UnitValue>{};

    for (final field in calculator.schema.fields) {
      final baseValue = entry.snapshot.inputBaseValues[field.id.value];
      if (baseValue == null) continue;

      // Получаем единицу измерения из снимка или используем defaultUnit
      final unitId = entry.snapshot.inputUnits[field.id.value];
      Unit unit;
      if (unitId != null) {
        // Ищем единицу по ID
        final units = UnitsRegistry.forQuantity(field.quantity);
        unit = units.firstWhere(
          (u) => u.id == unitId,
          orElse: () => field.defaultUnit,
        );
      } else {
        unit = field.defaultUnit;
      }

      // Конвертируем из базовой единицы в нужную
      final value = unit.convertFromBase(baseValue);
      input[field.id] = UnitValue(value, unit);
    }

    return input;
  }

  /// Восстановить результаты из снимка
  /// 
  /// [entry] — запись расчёта
  /// 
  /// Возвращает список результатов для отображения.
  /// Результаты восстанавливаются через пересчёт калькулятора.
  static List<CalculationResult> restoreResults(CalculationEntry entry) {
    final descriptor = CalculatorRegistry.findById(entry.calculatorId);
    if (descriptor == null) {
      throw StateError('Calculator ${entry.calculatorId} not found');
    }
    final calculator = descriptor.calculator;

    // Восстанавливаем входные данные
    final input = restoreInput(entry);

    // Пересчитываем для получения актуальных результатов
    return calculator.calculate(input);
  }
}

