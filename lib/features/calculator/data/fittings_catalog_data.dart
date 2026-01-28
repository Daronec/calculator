import 'package:calc/features/calculator/domain/fittings/fittings_catalog.dart';
import 'package:calc/features/calculator/domain/fittings/fitting_spec.dart';

/// Стандартные данные каталога фитингов для v1.3
/// 
/// Значения K-factor основаны на инженерных справочниках (Crane TP-410 и др.).
const fittingsCatalog = FittingsCatalog([
  // ===== ELBOWS =====
  FittingSpec(
    type: 'elbow',
    variant: 'long_radius',
    angleDeg: 90,
    k: 0.3,
  ),
  FittingSpec(
    type: 'elbow',
    variant: 'short_radius',
    angleDeg: 90,
    k: 0.6,
  ),
  FittingSpec(
    type: 'elbow',
    variant: 'long_radius',
    angleDeg: 45,
    k: 0.2,
  ),
  FittingSpec(
    type: 'elbow',
    variant: 'short_radius',
    angleDeg: 45,
    k: 0.3,
  ),

  // ===== TEES =====
  FittingSpec(
    type: 'tee',
    variant: 'through',
    angleDeg: null,
    k: 0.6,
  ),
  FittingSpec(
    type: 'tee',
    variant: 'branch',
    angleDeg: null,
    k: 1.8,
  ),

  // ===== VALVES =====
  FittingSpec(
    type: 'valve',
    variant: 'ball_open',
    angleDeg: null,
    k: 0.05,
  ),
  FittingSpec(
    type: 'valve',
    variant: 'gate_open',
    angleDeg: null,
    k: 0.15,
  ),

  // ===== ENTRANCE / EXIT =====
  FittingSpec(
    type: 'entrance',
    variant: 'sharp',
    angleDeg: null,
    k: 0.5,
  ),
  FittingSpec(
    type: 'exit',
    variant: 'free',
    angleDeg: null,
    k: 1.0,
  ),
]);
