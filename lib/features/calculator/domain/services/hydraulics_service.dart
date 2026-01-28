import 'dart:math' as math;

/// {@template hydraulics_service.class}
/// Сервис для гидравлических расчетов.
/// Реализует формулы для расчета потока, скорости, падения напора и других гидравлических параметров.
/// {@endtemplate}
abstract interface class IHydraulicsService {
  /// Вычислить объемный расход (Q) в GPM из скорости и внутреннего диаметра.
  /// Формула: Q_gpm = V_fps * A_in2 * 448.831
  /// где A_in2 = π * (ID/2)²
  double gpmFromVelocity({
    required double velocityFps, // Скорость в футах в секунду
    required double idInch, // Внутренний диаметр в дюймах
  });

  /// Вычислить скорость в FPS из расхода и внутреннего диаметра.
  /// Формула: V_fps = Q_gpm / (A_in2 * 448.831)
  double velocityFromGpm({
    required double gpm, // Расход в галлонах в минуту
    required double idInch, // Внутренний диаметр в дюймах
  });

  /// Вычислить число Рейнольдса.
  /// Формула: Re = (V * D) / nu
  /// где V в м/с, D в м, nu - кинематическая вязкость в м²/с
  double reynolds({
    required double velocityFps, // Скорость в футах в секунду
    required double idInch, // Внутренний диаметр в дюймах
    required double kinematicViscosity, // Кинематическая вязкость в м²/с
  });

  /// Вычислить коэффициент трения по формуле Swamee-Jain.
  /// Формула: f = 0.25 / (log10((e/(3.7D)) + (5.74/Re^0.9)))^2
  double swameeJain({
    required double roughnessInch, // Шероховатость в дюймах
    required double idInch, // Внутренний диаметр в дюймах
    required double reynoldsNumber, // Число Рейнольдса
  });

  /// Вычислить падение напора по формуле Darcy-Weisbach.
  /// Формула: h_f = f * (L/D) * (V² / (2g))
  /// где h_f в футах, L в футах, D в дюймах, V в футах в секунду
  double darcyWeisbachHeadLoss({
    required double frictionFactor, // Коэффициент трения
    required double lengthFt, // Длина трубы в футах
    required double velocityFps, // Скорость в футах в секунду
    required double idInch, // Внутренний диаметр в дюймах
  });

  /// Вычислить площадь внутреннего сечения трубы.
  /// Формула: A = π * (ID/2)²
  double areaFromId(double idInch);

  /// Вычислить падение напора на единицу длины (футы на фут).
  double headLossPerFoot({
    required double frictionFactor,
    required double velocityFps,
    required double idInch,
  });
}

/// {@macro hydraulics_service.class}
final class HydraulicsService implements IHydraulicsService {
  /// Ускорение свободного падения в футах в секунду в квадрате
  static const double _gravityFtPerS2 = 32.174;

  /// Коэффициент конвертации из ft³/s в GPM
  static const double _cubicFeetPerSecondToGpm = 448.831;

  @override
  double gpmFromVelocity({
    required double velocityFps,
    required double idInch,
  }) {
    if (velocityFps < 0 || idInch <= 0) {
      throw Exception('Скорость должна быть неотрицательной, диаметр положительным');
    }

    // Площадь в квадратных дюймах
    final areaIn2 = areaFromId(idInch);
    
    // Площадь в квадратных футах
    final areaFt2 = areaIn2 / 144.0;
    
    // Объемный расход в кубических футах в секунду
    final qCubicFtPerSec = velocityFps * areaFt2;
    
    // Конвертация в GPM
    return qCubicFtPerSec * _cubicFeetPerSecondToGpm;
  }

  @override
  double velocityFromGpm({
    required double gpm,
    required double idInch,
  }) {
    if (gpm < 0 || idInch <= 0) {
      throw Exception('Расход должен быть неотрицательным, диаметр положительным');
    }

    // Площадь в квадратных дюймах
    final areaIn2 = areaFromId(idInch);
    
    // Площадь в квадратных футах
    final areaFt2 = areaIn2 / 144.0;
    
    // Объемный расход в кубических футах в секунду
    final qCubicFtPerSec = gpm / _cubicFeetPerSecondToGpm;
    
    // Скорость в футах в секунду
    return qCubicFtPerSec / areaFt2;
  }

  @override
  double reynolds({
    required double velocityFps,
    required double idInch,
    required double kinematicViscosity,
  }) {
    if (velocityFps < 0 || idInch <= 0 || kinematicViscosity <= 0) {
      throw Exception('Параметры должны быть положительными');
    }

    // Конвертируем скорость из ft/s в m/s
    final velocityMs = velocityFps * 0.3048;
    
    // Конвертируем диаметр из дюймов в метры
    final diameterM = idInch * 0.0254;
    
    // Re = (V * D) / nu
    return (velocityMs * diameterM) / kinematicViscosity;
  }

  @override
  double swameeJain({
    required double roughnessInch,
    required double idInch,
    required double reynoldsNumber,
  }) {
    if (roughnessInch < 0 || idInch <= 0 || reynoldsNumber <= 0) {
      throw Exception('Параметры должны быть положительными');
    }

    // Конвертируем в метры
    final roughnessM = roughnessInch * 0.0254;
    final diameterM = idInch * 0.0254;
    
    // Вычисляем член формулы Swamee-Jain
    final term = (roughnessM / (3.7 * diameterM)) + (5.74 / math.pow(reynoldsNumber, 0.9));
    
    // Логарифм по основанию 10
    final logTerm = math.log(term) / math.ln10;
    
    // Коэффициент трения
    return 0.25 / (logTerm * logTerm);
  }

  @override
  double darcyWeisbachHeadLoss({
    required double frictionFactor,
    required double lengthFt,
    required double velocityFps,
    required double idInch,
  }) {
    if (frictionFactor < 0 || lengthFt < 0 || velocityFps < 0 || idInch <= 0) {
      throw Exception('Параметры должны быть неотрицательными, диаметр положительным');
    }

    // Диаметр в футах
    final diameterFt = idInch / 12.0;
    
    // Падение напора по формуле Darcy-Weisbach
    // h_f = f * (L/D) * (V² / (2g))
    return frictionFactor * (lengthFt / diameterFt) * 
           (velocityFps * velocityFps / (2 * _gravityFtPerS2));
  }

  @override
  double areaFromId(double idInch) {
    if (idInch <= 0) {
      throw Exception('Диаметр должен быть положительным');
    }
    // A = π * (ID/2)²
    return math.pi * math.pow(idInch / 2.0, 2.0);
  }

  @override
  double headLossPerFoot({
    required double frictionFactor,
    required double velocityFps,
    required double idInch,
  }) {
    if (frictionFactor < 0 || velocityFps < 0 || idInch <= 0) {
      throw Exception('Параметры должны быть неотрицательными, диаметр положительным');
    }

    // Диаметр в футах
    final diameterFt = idInch / 12.0;
    
    // Падение напора на фут
    // h_f/L = f * (1/D) * (V² / (2g))
    return frictionFactor * (1.0 / diameterFt) * 
           (velocityFps * velocityFps / (2 * _gravityFtPerS2));
  }
}
