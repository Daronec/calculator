import 'package:calc/features/calculator/domain/pipes/pipe_catalog_v1_3_simple.dart';
import 'package:calc/features/calculator/domain/pipes/pipe_spec_v1_3_simple.dart';

/// Стандартные данные каталога труб для v1.3
/// 
/// Все размеры в метрах (SI единицы).
/// Конвертация из дюймов выполнена заранее.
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

  // ===== PVC =====
  PipeSpec(
    material: 'pvc',
    nominalInch: 1.0,
    innerDiameter_m: 0.026, // Приблизительно
    outerDiameter_m: 0.033,
    roughness_m: 0.0000015, // Roughness.pvc
  ),
  PipeSpec(
    material: 'pvc',
    nominalInch: 2.0,
    innerDiameter_m: 0.054,
    outerDiameter_m: 0.060,
    roughness_m: 0.0000015,
  ),

  // ===== COPPER =====
  PipeSpec(
    material: 'copper',
    nominalInch: 1.0,
    innerDiameter_m: 0.025,
    outerDiameter_m: 0.028,
    roughness_m: 0.0000015, // Roughness.copper
  ),
]);
