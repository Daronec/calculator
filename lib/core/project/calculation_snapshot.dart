/// {@template calculation_snapshot.class}
/// Снимок расчёта.
/// 
/// Сохраняет состояние расчёта в базовых единицах для последующего
/// восстановления и отображения.
/// {@endtemplate}
class CalculationSnapshot {
  /// Входные значения в базовых единицах
  /// 
  /// Ключ: FieldId.value (String)
  /// Значение: значение в базовой единице
  final Map<String, double> inputBaseValues;

  /// Единицы измерения входных значений (для отображения)
  /// 
  /// Ключ: FieldId.value (String)
  /// Значение: ID единицы измерения
  final Map<String, String> inputUnits;

  /// Результаты в базовых единицах
  /// 
  /// Ключ: метка результата (String)
  /// Значение: значение в базовой единице
  final Map<String, double> resultsBaseValues;

  /// {@macro calculation_snapshot.class}
  const CalculationSnapshot({
    required this.inputBaseValues,
    required this.inputUnits,
    required this.resultsBaseValues,
  });
}

