import '../units/unit_value.dart';
import 'field_id.dart';
import 'result.dart';
import 'schema.dart';

/// {@template calculator.class}
/// Контракт калькулятора.
/// 
/// Каждый калькулятор должен реализовать:
/// - схему (поля ввода)
/// - метод расчета
/// 
/// UI не знает о конкретных формулах - только вызывает calculate().
/// {@endtemplate}
abstract class Calculator {
  /// Схема калькулятора (метаданные)
  CalculatorSchema get schema;

  /// Выполняет расчет на основе входных данных.
  /// 
  /// Принимает Map с заполненными полями (FieldId -> UnitValue).
  /// Возвращает список результатов расчета.
  List<CalculationResult> calculate(Map<FieldId, UnitValue> input);
}

