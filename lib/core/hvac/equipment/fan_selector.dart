import 'fan_catalog.dart';
import 'fan_selection_request.dart';
import 'fan_selection_result.dart';

/// {@template fan_selector.class}
/// Подбор вентиляторов по требованиям.
/// 
/// Чистая инженерная логика без UI.
/// Проверяет каждый вентилятор из каталога и определяет,
/// подходит ли он для заданных требований.
/// {@endtemplate}
class FanSelector {
  /// Подобрать вентиляторы из каталога по требованиям
  /// 
  /// Возвращает список результатов подбора для всех вентиляторов.
  /// Вентиляторы, которые не подходят, помечаются как `fits: false`.
  static List<FanSelectionResult> select(
    FanCatalog catalog,
    FanSelectionRequest request,
  ) {
    final results = <FanSelectionResult>[];

    for (final fan in catalog.fans) {
      try {
        // Получаем давление на кривой при требуемом расходе
        final pressure = fan.pressureCurve.valueAt(request.requiredFlow);

        // Проверяем, достаточно ли давления
        if (pressure < request.requiredPressure) {
          // Вентилятор не подходит - давление недостаточно
          results.add(
            FanSelectionResult(
              fan: fan,
              workingPressure: pressure,
              power: 0.0,
              fits: false,
            ),
          );
          continue;
        }

        // Вентилятор подходит - получаем мощность
        final power = fan.powerCurve.valueAt(request.requiredFlow);

        results.add(
          FanSelectionResult(
            fan: fan,
            workingPressure: pressure,
            power: power,
            fits: true,
          ),
        );
      } catch (e) {
        // Расход вне диапазона кривой - пропускаем
        // Можно добавить логирование, но не в UI
        continue;
      }
    }

    return results;
  }
}

