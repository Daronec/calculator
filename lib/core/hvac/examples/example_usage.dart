// Пример использования HVAC системы
// 
// Этот файл демонстрирует, как использовать все компоненты HVAC системы
// для полного цикла: расчёт сети → подбор вентилятора → отображение

import 'package:calc/core/hvac/duct_network.dart';
import 'package:calc/core/hvac/duct_section.dart';
import 'package:calc/core/hvac/equipment/fan.dart';
import 'package:calc/core/hvac/equipment/fan_catalog.dart';
import 'package:calc/core/hvac/equipment/fan_curve.dart';
import 'package:calc/core/hvac/equipment/fan_selection_request.dart';
import 'package:calc/core/hvac/equipment/fan_selector.dart';
import 'package:calc/core/hvac/equipment/working_point_data.dart';
import 'package:calc/core/hvac/local_resistance.dart';
import 'package:calc/core/hvac/system_curve_calculator.dart';
import 'package:calc/core/hvac/working_point_solver.dart';
import 'package:calc/core/calculators/hvac/duct_network_calculator.dart';
import 'package:calc/core/units/quantities/velocity.dart';
import 'package:calc/core/units/unit_value.dart';
import 'package:calc/core/calculators/field_id.dart';

/// Пример полного цикла HVAC расчёта
/// 
/// Демонстрирует pipeline: сеть → потери → подбор вентилятора
void exampleHvacCalculation() {
  // 1. Создаём сеть воздуховодов
  final network = DuctNetwork([
    // Ветка 1: от вентилятора до решётки 1
    [
      DuctSection(
        length: 10.0, // м
        hydraulicResistance: 3.0, // Па/м
        locals: [
          LocalResistance(0.5), // поворот
          LocalResistance(0.3), // решётка
        ],
      ),
    ],
    // Ветка 2: от вентилятора до решётки 2
    [
      DuctSection(
        length: 15.0, // м
        hydraulicResistance: 3.0, // Па/м
        locals: [
          LocalResistance(0.5), // поворот
          LocalResistance(0.3), // решётка
        ],
      ),
    ],
  ]);

  // 2. Считаем потери давления в сети
  final networkCalc = DuctNetworkCalculator(network);
  final networkResults = networkCalc.calculate({
    FieldId('air_velocity'): UnitValue(5.0, VelocityUnits.meterPerSecond),
  });

  final criticalPressureLoss = networkResults
      .firstWhere((r) => r.label == 'Потери в критической ветке')
      .value
      .inBase; // Па

  // 3. Создаём каталог вентиляторов
  final fan1 = Fan(
    id: 'fan1',
    manufacturer: 'Test',
    model: 'T100',
    pressureCurve: FanCurve([
      CurvePoint(0.5, 1200),
      CurvePoint(1.0, 800),
      CurvePoint(1.5, 500),
    ]),
    powerCurve: FanCurve([
      CurvePoint(0.5, 0.8),
      CurvePoint(1.0, 1.2),
      CurvePoint(1.5, 1.5),
    ]),
    maxEfficiency: 0.7,
  );

  final catalog = FanCatalog([fan1]);

  // 4. Подбираем вентиляторы
  final request = FanSelectionRequest(
    requiredFlow: 1.2, // м³/с
    requiredPressure: criticalPressureLoss, // Па
  );

  final selectionResults = FanSelector.select(catalog, request);

  // 5. Строим кривую системы из точки расчёта
  final systemCurve = SystemCurveCalculator.fromPoint(
    flow: request.requiredFlow,
    pressure: criticalPressureLoss,
  );

  // 6. Находим рабочую точку для первого подходящего вентилятора
  final suitableFan = selectionResults.firstWhere((r) => r.fits);
  final workingPoint = WorkingPointSolver.solve(
    fanCurve: suitableFan.fan.pressureCurve,
    systemCurve: systemCurve,
  );

  // 7. Создаём данные для графика
  final chartData = WorkingPointData(
    fan: suitableFan.fan,
    systemCurve: systemCurve,
    workingPoint: workingPoint,
  );

  // 8. Результаты готовы для отображения в UI
  // ignore: unused_local_variable
  final _results = selectionResults; // Результаты для UI
  // ignore: unused_local_variable
  final _chartData = chartData; // Данные для графика
  // context.router.push(
  //   FanCatalogRoute(
  //     results: selectionResults,
  //     request: request,
  //   ),
  // );
  // context.router.push(
  //   WorkingPointRoute(data: chartData),
  // );
}

