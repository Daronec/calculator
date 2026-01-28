import 'dart:math' as math;
import 'errors/calculation_error.dart';
import 'validation/calculation_validator.dart';
import 'debug/calculation_logger.dart';
import 'hydraulics/flow_regime_resolver.dart';
import 'hydraulics/flow_regime.dart';
import 'hydraulics/friction_factor.dart';
import 'hydraulics/roughness.dart';
import 'hydraulics/local_losses_calculator.dart';

/// Тип расчета
enum CalculationType {
  /// Обычный калькулятор (арифметика)
  simple,

  /// Объем трубы
  pipeVolume,

  /// Длина отвода трубы
  pipeBend,

  /// Скорость потока
  flowVelocity,

  /// Число Рейнольдса
  reynolds,

  /// Потери давления (Darcy-Weisbach)
  pressureLoss,

  /// Гидравлические расчеты (устаревший тип, используйте конкретные типы)
  @Deprecated('Используйте flowVelocity, reynolds или pressureLoss')
  hydraulics,

  /// Специальные функции (sin, cos, sqrt и т.п.)
  special,
}

/// Входные данные для расчета
/// 
/// Все значения в SI единицах (метры, Паскали, кг и т.д.)
class CalculationInput {
  /// Тип расчета
  final CalculationType type;

  /// Основное значение (в SI)
  final double valueSI;

  /// Дополнительные параметры расчета
  /// (диаметр, длина, радиус, угол и т.д.)
  /// Все значения в SI единицах
  final Map<String, double> params;

  const CalculationInput({
    required this.type,
    required this.valueSI,
    this.params = const {},
  });
}

/// Результат расчета
/// 
/// Все значения в SI единицах
class CalculationResult {
  /// Основной результат (в SI)
  /// null при ошибке
  final double? valueSI;

  /// Тип расчета
  final CalculationType type;

  /// Производные величины (для UI / истории)
  /// Все значения в SI единицах
  final Map<String, double> derived;

  /// Ошибка расчета
  /// null при успехе
  final CalculationError? error;

  /// Проверка успешности расчета
  bool get isSuccess => error == null;

  /// Успешный результат
  const CalculationResult.success({
    required this.valueSI,
    required this.type,
    this.derived = const {},
  }) : error = null;

  /// Результат с ошибкой
  const CalculationResult.failure({
    required this.error,
    required this.type,
  }) : valueSI = null,
      derived = const {};

  /// Конструктор для обратной совместимости (deprecated)
  @Deprecated('Используйте CalculationResult.success или CalculationResult.failure')
  const CalculationResult({
    required this.valueSI,
    required this.type,
    this.derived = const {},
    this.error,
  });
}

/// Движок калькулятора - единая точка всех математических расчетов
/// 
/// ❗ ПРАВИЛО ПРОЕКТА: Engine принимает и возвращает ТОЛЬКО SI единицы
/// 
/// Все расчеты выполняются в SI единицах:
/// - Длина: метры (м)
/// - Площадь: квадратные метры (м²)
/// - Объем: кубические метры (м³)
/// - Скорость: метры в секунду (м/с)
/// - Давление: Паскали (Па)
/// - Плотность: килограммы на кубический метр (кг/м³)
/// - Расход: кубические метры в секунду (м³/с)
/// - Углы: радианы (рад)
/// - Масса: килограммы (кг)
/// 
/// ❌ Запрещено в Engine:
/// - inches, feet, psi, gpm, °F, lb и т.д.
/// - Любые единицы измерения, кроме SI
/// - Конвертация единиц внутри формул
/// - Зависимости на UnitConversionService
/// 
/// Конвертация единиц выполняется на границе системы (в UI/WM),
/// а не в самом движке.
/// 
/// См. README_SI_CORE.md для подробностей.
class CalculatorEngine {
  /// Выполнить расчет
  /// 
  /// ❗ ВАЖНО: Engine никогда не выбрасывает исключения наружу
  /// Все ошибки возвращаются через CalculationResult.failure
  CalculationResult calculate(CalculationInput input) {
    late final CalculationResult result;

    try {
      switch (input.type) {
        case CalculationType.simple:
          result = _simple(input);
          break;

        case CalculationType.pipeVolume:
          result = _pipeVolume(input);
          break;

        case CalculationType.pipeBend:
          result = _pipeBend(input);
          break;

        case CalculationType.flowVelocity:
          result = _flowVelocity(input);
          break;

        case CalculationType.reynolds:
          result = _reynolds(input);
          break;

        case CalculationType.pressureLoss:
          result = _pressureLoss(input);
          break;

        case CalculationType.hydraulics:
          result = _hydraulics(input);
          break;

        case CalculationType.special:
          result = _special(input);
          break;
      }
    } on CalculationError catch (e) {
      result = CalculationResult.failure(
        error: e,
        type: input.type,
      );
    } catch (e) {
      // Ловим ВСЕ исключения (включая TypeError, ArgumentError и т.д.)
      // и преобразуем их в CalculationResult.failure
      // Это гарантирует, что Engine никогда не выбросит исключение наружу
      result = CalculationResult.failure(
        error: CalculationError(
          'Unexpected error: ${e.toString()}',
        ),
        type: input.type,
      );
    }

    // Логирование расчёта (только для диагностики)
    CalculationLogger.log(input, result);

    return result;
  }

  /// Простой расчет (арифметика)
  /// 
  /// Пока заглушка - будет реализовано позже
  CalculationResult _simple(CalculationInput input) {
    CalculationValidator.requireFinite(input.valueSI, 'Value');
    return CalculationResult.success(
      valueSI: input.valueSI,
      type: CalculationType.simple,
    );
  }

  /// Расчет объема трубы
  /// 
  /// Формула: V = π * (ID/2)² * L
  /// где:
  /// - V - объем в м³
  /// - ID - внутренний диаметр в м
  /// - L - длина в м
  CalculationResult _pipeVolume(CalculationInput input) {
    final double length_m = input.params['length_m']!;
    final double innerDiameter_m = input.params['innerDiameter_m']!;

    CalculationValidator.requirePositive(length_m, 'Length');
    CalculationValidator.requirePositive(innerDiameter_m, 'Inner diameter');
    CalculationValidator.requireFinite(length_m, 'Length');
    CalculationValidator.requireFinite(innerDiameter_m, 'Inner diameter');

    final radius_m = innerDiameter_m / 2.0;
    final volume_m3 = math.pi * radius_m * radius_m * length_m;

    return CalculationResult.success(
      valueSI: volume_m3, // м³
      type: CalculationType.pipeVolume,
      derived: {
        'radius_m': radius_m,
        'length_m': length_m,
        'innerDiameter_m': innerDiameter_m,
      },
    );
  }

  /// Расчет длины отвода трубы
  /// 
  /// Формула: L = R_CLR * θ
  /// где:
  /// - L - длина дуги в м
  /// - R_CLR - центральный радиус в м
  /// - θ - угол в радианах
  CalculationResult _pipeBend(CalculationInput input) {
    final double clr_m = input.params['centerRadius_m']!;
    final double angle_rad = input.params['angle_rad']!;

    CalculationValidator.requirePositive(clr_m, 'Center radius');
    CalculationValidator.requireNonNegative(angle_rad, 'Angle');
    CalculationValidator.requireFinite(clr_m, 'Center radius');
    CalculationValidator.requireFinite(angle_rad, 'Angle');

    final length_m = clr_m * angle_rad;

    return CalculationResult.success(
      valueSI: length_m, // м
      type: CalculationType.pipeBend,
      derived: {
        'centerRadius_m': clr_m,
        'angle_rad': angle_rad,
      },
    );
  }

  /// Расчет скорости потока
  /// 
  /// Формула: v = Q / A
  /// где:
  /// - v - скорость в м/с
  /// - Q - объемный расход в м³/с
  /// - A - площадь поперечного сечения в м²
  /// - A = π * (D/2)²
  CalculationResult _flowVelocity(CalculationInput input) {
    final double flow_m3s = input.params['flow_m3s']!;
    final double innerDiameter_m = input.params['innerDiameter_m']!;

    CalculationValidator.requirePositive(innerDiameter_m, 'Inner diameter');
    CalculationValidator.requireNonNegative(flow_m3s, 'Flow');
    CalculationValidator.requireFinite(innerDiameter_m, 'Inner diameter');
    CalculationValidator.requireFinite(flow_m3s, 'Flow');

    final radius_m = innerDiameter_m / 2.0;
    final area_m2 = math.pi * radius_m * radius_m;
    final velocity_ms = flow_m3s / area_m2;

    return CalculationResult.success(
      valueSI: velocity_ms, // м/с
      type: CalculationType.flowVelocity,
      derived: {
        'area_m2': area_m2,
        'flow_m3s': flow_m3s,
        'innerDiameter_m': innerDiameter_m,
      },
    );
  }

  /// Расчет числа Рейнольдса
  /// 
  /// Формула: Re = (v * D) / ν
  /// где:
  /// - Re - число Рейнольдса (безразмерное)
  /// - v - скорость в м/с
  /// - D - диаметр в м
  /// - ν - кинематическая вязкость в м²/с
  CalculationResult _reynolds(CalculationInput input) {
    final double velocity_ms = input.params['velocity_ms']!;
    final double diameter_m = input.params['diameter_m']!;
    final double kinematicViscosity_m2s =
        input.params['kinematicViscosity_m2s']!;

    CalculationValidator.requirePositive(diameter_m, 'Diameter');
    CalculationValidator.requirePositive(kinematicViscosity_m2s, 'Kinematic viscosity');
    CalculationValidator.requireNonNegative(velocity_ms, 'Velocity');
    CalculationValidator.requireFinite(diameter_m, 'Diameter');
    CalculationValidator.requireFinite(kinematicViscosity_m2s, 'Kinematic viscosity');
    CalculationValidator.requireFinite(velocity_ms, 'Velocity');

    final re = velocity_ms * diameter_m / kinematicViscosity_m2s;
    final regime = FlowRegimeResolver.resolve(re);

    return CalculationResult.success(
      valueSI: re, // безразмерное
      type: CalculationType.reynolds,
      derived: {
        'velocity_ms': velocity_ms,
        'diameter_m': diameter_m,
        'kinematicViscosity_m2s': kinematicViscosity_m2s,
        'regime': regime == FlowRegime.laminar ? 0.0 : 1.0, // 0 = laminar, 1 = turbulent
      },
    );
  }

  /// Расчет потерь давления по формуле Darcy-Weisbach
  /// 
  /// Формула: ΔP = f * (L/D) * (ρ * v² / 2)
  /// где:
  /// - ΔP - потери давления в Па
  /// - f - коэффициент трения (безразмерный, вычисляется автоматически)
  /// - L - длина трубы в м
  /// - D - диаметр в м
  /// - ρ - плотность жидкости в кг/м³
  /// - v - скорость в м/с
  /// 
  /// v1.2: Коэффициент трения вычисляется автоматически на основе:
  /// - числа Рейнольдса
  /// - режима течения (ламинарный/турбулентный)
  /// - шероховатости трубы
  CalculationResult _pressureLoss(CalculationInput input) {
    final double length_m = input.params['length_m']!;
    final double diameter_m = input.params['diameter_m']!;
    final double density_kgm3 = input.params['density_kgm3']!;
    final double velocity_ms = input.params['velocity_ms']!;

    CalculationValidator.requireNonNegative(length_m, 'Length');
    CalculationValidator.requirePositive(diameter_m, 'Diameter');
    CalculationValidator.requirePositive(density_kgm3, 'Density');
    CalculationValidator.requireNonNegative(velocity_ms, 'Velocity');
    CalculationValidator.requireFinite(length_m, 'Length');
    CalculationValidator.requireFinite(diameter_m, 'Diameter');
    CalculationValidator.requireFinite(density_kgm3, 'Density');
    CalculationValidator.requireFinite(velocity_ms, 'Velocity');

    // Определяем число Рейнольдса и режим течения
    // Для расчета Re нужна кинематическая вязкость
    // Если она не передана, используем стандартное значение для воды при 20°C
    final kinematicViscosity_m2s = input.params['kinematicViscosity_m2s'] ?? 1e-6; // м²/с для воды
    final re = velocity_ms * diameter_m / kinematicViscosity_m2s;
    final regime = FlowRegimeResolver.resolve(re);

    // v1.2: Автоматический расчёт коэффициента трения
    // Если шероховатость не передана, используем дефолт для стали
    final roughness_m = input.params['roughness_m'] ?? Roughness.steel;
    CalculationValidator.requireNonNegative(roughness_m, 'Roughness');
    CalculationValidator.requireFinite(roughness_m, 'Roughness');

    final frictionFactor = FrictionFactor.calculate(
      reynolds: re,
      diameter_m: diameter_m,
      roughness_m: roughness_m,
      regime: regime,
    );

    // v1.2: Расчёт динамических потерь (Darcy-Weisbach)
    final dynamicLoss = frictionFactor *
        (length_m / diameter_m) *
        (density_kgm3 * velocity_ms * velocity_ms / 2.0);

    // v1.2: Расчёт местных потерь (K-factor)
    // Если kSum не передан, используем 0 (нет местных сопротивлений)
    final kSum = input.params['k_sum'] ?? 0.0;
    CalculationValidator.requireNonNegative(kSum, 'K-sum');
    CalculationValidator.requireFinite(kSum, 'K-sum');

    final localLoss = LocalLossesCalculator.calculateLocalLosses(
      kSum: kSum,
      density_kgm3: density_kgm3,
      velocity_ms: velocity_ms,
    );

    // v1.2: Суммарные потери = динамические + местные
    final dpTotal = dynamicLoss + localLoss;

    return CalculationResult.success(
      valueSI: dpTotal, // Па
      type: CalculationType.pressureLoss,
      derived: {
        'length_m': length_m,
        'diameter_m': diameter_m,
        'density_kgm3': density_kgm3,
        'velocity_ms': velocity_ms,
        'Re': re,
        'regime': regime == FlowRegime.laminar ? 0.0 : 1.0, // 0 = laminar, 1 = turbulent
        'f': frictionFactor, // v1.2: автоматически вычисленный коэффициент трения
        'roughness_m': roughness_m,
        'k_sum': kSum, // v1.2: сумма K-факторов местных сопротивлений
        'dp_dynamic': dynamicLoss, // v1.2: динамические потери (Darcy-Weisbach)
        'dp_local': localLoss, // v1.2: местные потери (K-factor)
      },
    );
  }

  /// Гидравлические расчеты (устаревший тип)
  /// 
  /// Используйте конкретные типы: flowVelocity, reynolds, pressureLoss
  @Deprecated('Используйте конкретные типы расчетов')
  CalculationResult _hydraulics(CalculationInput input) {
    throw CalculationError.notSupported(
      'Используйте CalculationType.flowVelocity, reynolds или pressureLoss',
    );
  }

  /// Специальные функции (sin, cos, sqrt и т.п.)
  /// 
  /// Пока заглушка - будет реализовано в следующих шагах
  CalculationResult _special(CalculationInput input) {
    throw CalculationError.notSupported(
      'Special functions will be migrated in Step 2',
    );
  }
}
