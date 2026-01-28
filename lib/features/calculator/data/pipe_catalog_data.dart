import 'package:calc/features/calculator/domain/pipes/pipe_catalog.dart';
import 'package:calc/features/calculator/domain/pipes/pipe_spec.dart';

/// Стандартные данные каталога труб для v1.3
/// 
/// Все размеры в метрах (SI единицы).
/// Конвертация из дюймов выполнена заранее.
/// Данные взяты из pipes_database.json для совместимости.
const pipeCatalog = PipeCatalog([
  // ===== STEEL =====
  PipeSpec(
    material: 'steel',
    nominalInch: 0.5,
    innerDiameter_m: 0.0158, // 0.622" * 0.0254 = 0.0157988
    outerDiameter_m: 0.0213, // 0.84" * 0.0254 = 0.021336
    roughness_m: 0.000045, // Roughness.steel
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 0.75,
    innerDiameter_m: 0.0209, // 0.824" * 0.0254 = 0.0209096
    outerDiameter_m: 0.0267, // 1.05" * 0.0254 = 0.02667
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 1.0,
    innerDiameter_m: 0.0266, // 1.049" * 0.0254 = 0.0266446
    outerDiameter_m: 0.0334, // 1.315" * 0.0254 = 0.033401
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 1.25,
    innerDiameter_m: 0.0350, // 1.38" * 0.0254 = 0.035052
    outerDiameter_m: 0.0422, // 1.66" * 0.0254 = 0.042164
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 1.5,
    innerDiameter_m: 0.0409, // 1.61" * 0.0254 = 0.040894
    outerDiameter_m: 0.0483, // 1.9" * 0.0254 = 0.04826
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 2.0,
    innerDiameter_m: 0.0525, // 2.067" * 0.0254 = 0.0525018
    outerDiameter_m: 0.0603, // 2.375" * 0.0254 = 0.060325
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 2.5,
    innerDiameter_m: 0.0627, // 2.469" * 0.0254 = 0.0627126
    outerDiameter_m: 0.0730, // 2.875" * 0.0254 = 0.073025
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 3.0,
    innerDiameter_m: 0.0737, // 2.9" * 0.0254 = 0.07366
    outerDiameter_m: 0.0889, // 3.5" * 0.0254 = 0.0889
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 4.0,
    innerDiameter_m: 0.0972, // 3.826" * 0.0254 = 0.0971804
    outerDiameter_m: 0.1143, // 4.5" * 0.0254 = 0.1143
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 6.0,
    innerDiameter_m: 0.1461, // 5.761" * 0.0254 = 0.1461294
    outerDiameter_m: 0.1683, // 6.625" * 0.0254 = 0.168275
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 8.0,
    innerDiameter_m: 0.1935, // 7.625" * 0.0254 = 0.193475
    outerDiameter_m: 0.2191, // 8.625" * 0.0254 = 0.219075
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 10.0,
    innerDiameter_m: 0.2545, // 10.02" * 0.0254 = 0.254508
    outerDiameter_m: 0.2731, // 10.75" * 0.0254 = 0.27305
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 12.0,
    innerDiameter_m: 0.3048, // 12.0" * 0.0254 = 0.3048
    outerDiameter_m: 0.3239, // 12.75" * 0.0254 = 0.32385
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 14.0,
    innerDiameter_m: 0.3366, // 13.25" * 0.0254 = 0.33655
    outerDiameter_m: 0.3556, // 14.0" * 0.0254 = 0.3556
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 16.0,
    innerDiameter_m: 0.3874, // 15.25" * 0.0254 = 0.38735
    outerDiameter_m: 0.4064, // 16.0" * 0.0254 = 0.4064
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 18.0,
    innerDiameter_m: 0.4382, // 17.25" * 0.0254 = 0.43815
    outerDiameter_m: 0.4572, // 18.0" * 0.0254 = 0.4572
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 20.0,
    innerDiameter_m: 0.4890, // 19.25" * 0.0254 = 0.48895
    outerDiameter_m: 0.5080, // 20.0" * 0.0254 = 0.508
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 24.0,
    innerDiameter_m: 0.5906, // 23.25" * 0.0254 = 0.59055
    outerDiameter_m: 0.6096, // 24.0" * 0.0254 = 0.6096
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 30.0,
    innerDiameter_m: 0.7366, // 29.0" * 0.0254 = 0.7366
    outerDiameter_m: 0.7620, // 30.0" * 0.0254 = 0.762
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 36.0,
    innerDiameter_m: 0.8890, // 35.0" * 0.0254 = 0.889
    outerDiameter_m: 0.9144, // 36.0" * 0.0254 = 0.9144
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 42.0,
    innerDiameter_m: 1.0351, // 40.75" * 0.0254 = 1.03505
    outerDiameter_m: 1.0668, // 42.0" * 0.0254 = 1.0668
    roughness_m: 0.000045,
  ),
  PipeSpec(
    material: 'steel',
    nominalInch: 48.0,
    innerDiameter_m: 1.1811, // 46.5" * 0.0254 = 1.1811
    outerDiameter_m: 1.2192, // 48.0" * 0.0254 = 1.2192
    roughness_m: 0.000045,
  ),

  // ===== PVC =====
  PipeSpec(
    material: 'pvc',
    nominalInch: 0.5,
    innerDiameter_m: 0.0158, // 0.622" * 0.0254 = 0.0157988
    outerDiameter_m: 0.0213, // 0.84" * 0.0254 = 0.021336
    roughness_m: 0.0000015, // Roughness.pvc
  ),
  PipeSpec(
    material: 'pvc',
    nominalInch: 0.75,
    innerDiameter_m: 0.0209, // 0.824" * 0.0254 = 0.0209096
    outerDiameter_m: 0.0267, // 1.05" * 0.0254 = 0.02667
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'pvc',
    nominalInch: 1.0,
    innerDiameter_m: 0.0266, // 1.049" * 0.0254 = 0.0266446
    outerDiameter_m: 0.0334, // 1.315" * 0.0254 = 0.033401
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'pvc',
    nominalInch: 1.25,
    innerDiameter_m: 0.0350, // 1.38" * 0.0254 = 0.035052
    outerDiameter_m: 0.0422, // 1.66" * 0.0254 = 0.042164
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'pvc',
    nominalInch: 1.5,
    innerDiameter_m: 0.0409, // 1.61" * 0.0254 = 0.040894
    outerDiameter_m: 0.0483, // 1.9" * 0.0254 = 0.04826
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'pvc',
    nominalInch: 2.0,
    innerDiameter_m: 0.0525, // 2.067" * 0.0254 = 0.0525018
    outerDiameter_m: 0.0603, // 2.375" * 0.0254 = 0.060325
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'pvc',
    nominalInch: 3.0,
    innerDiameter_m: 0.0737, // 2.9" * 0.0254 = 0.07366
    outerDiameter_m: 0.0889, // 3.5" * 0.0254 = 0.0889
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'pvc',
    nominalInch: 4.0,
    innerDiameter_m: 0.0972, // 3.826" * 0.0254 = 0.0971804
    outerDiameter_m: 0.1143, // 4.5" * 0.0254 = 0.1143
    roughness_m: 0.0000015,
  ),

  // ===== COPPER =====
  PipeSpec(
    material: 'copper',
    nominalInch: 0.5,
    innerDiameter_m: 0.0138, // 0.545" * 0.0254 = 0.013843
    outerDiameter_m: 0.0159, // 0.625" * 0.0254 = 0.015875
    roughness_m: 0.0000015, // Roughness.copper
  ),
  PipeSpec(
    material: 'copper',
    nominalInch: 0.75,
    innerDiameter_m: 0.0199, // 0.785" * 0.0254 = 0.019939
    outerDiameter_m: 0.0222, // 0.875" * 0.0254 = 0.022225
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'copper',
    nominalInch: 1.0,
    innerDiameter_m: 0.0260, // 1.025" * 0.0254 = 0.026035
    outerDiameter_m: 0.0286, // 1.125" * 0.0254 = 0.028575
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'copper',
    nominalInch: 1.25,
    innerDiameter_m: 0.0321, // 1.265" * 0.0254 = 0.032131
    outerDiameter_m: 0.0349, // 1.375" * 0.0254 = 0.034925
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'copper',
    nominalInch: 1.5,
    innerDiameter_m: 0.0382, // 1.505" * 0.0254 = 0.038227
    outerDiameter_m: 0.0413, // 1.625" * 0.0254 = 0.041275
    roughness_m: 0.0000015,
  ),
  PipeSpec(
    material: 'copper',
    nominalInch: 2.0,
    innerDiameter_m: 0.0504, // 1.985" * 0.0254 = 0.050419
    outerDiameter_m: 0.0540, // 2.125" * 0.0254 = 0.053975
    roughness_m: 0.0000015,
  ),
]);
