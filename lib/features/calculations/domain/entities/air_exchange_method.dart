
/// {@template air_exchange_method.class}
/// Метод расчета воздухообмена.
/// {@endtemplate}
enum AirExchangeMethod {
  /// По кратности воздухообмена
  airChangesPerHour(
    name: 'По кратности воздухообмена',
    description: 'L = n × V, где n - кратность, V - объем помещения',
    formula: 'L = n × V',
  ),

  /// По количеству людей
  byPeople(
    name: 'По количеству людей',
    description: 'L = N × L_чел, где N - количество людей, L_чел - норма на человека',
    formula: 'L = N × L_чел',
  ),

  /// По нормативным значениям
  normative(
    name: 'По нормативным значениям',
    description: 'Используются фиксированные значения для специальных помещений',
    formula: 'L = фиксированное значение',
  );

  /// Название метода.
  final String name;

  /// Описание метода.
  final String description;

  /// Формула расчета.
  final String formula;

  /// {@macro air_exchange_method.class}
  const AirExchangeMethod({
    required this.name,
    required this.description,
    required this.formula,
  });
}
