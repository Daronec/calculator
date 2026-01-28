import 'calculation_snapshot.dart';

/// {@template calculation_entry.class}
/// Запись расчёта в системе.
/// 
/// Представляет один запуск калькулятора с сохранёнными данными.
/// Один калькулятор может иметь множество записей (версии).
/// {@endtemplate}
class CalculationEntry {
  /// Уникальный идентификатор записи
  final String id;

  /// Идентификатор калькулятора из CalculatorRegistry
  final String calculatorId;

  /// Снимок расчёта
  final CalculationSnapshot snapshot;

  /// Дата создания
  final DateTime createdAt;

  /// {@macro calculation_entry.class}
  const CalculationEntry({
    required this.id,
    required this.calculatorId,
    required this.snapshot,
    required this.createdAt,
  });
}

