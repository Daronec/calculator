import 'dart:math' as math;

/// {@template special_functions_service.class}
/// Сервис для специальных математических функций.
/// Отвечает за тригонометрические, геометрические и другие специальные функции.
/// {@endtemplate}
abstract interface class ISpecialFunctionsService {
  /// Вычислить синус
  double sin(double value);
  
  /// Вычислить косинус
  double cos(double value);
  
  /// Вычислить тангенс
  double tan(double value);
  
  /// Вычислить арксинус
  double asin(double value);
  
  /// Вычислить арккосинус
  double acos(double value);
  
  /// Вычислить арктангенс
  double atan(double value);
  
  /// Вычислить квадратный корень
  double sqrt(double value);
  
  /// Вычислить степень
  double pow(double base, double exponent);
  
  /// Вычислить логарифм
  double log(double value);
  
  /// Вычислить натуральный логарифм
  double ln(double value);
  
  /// Вычислить обратное значение (1/x)
  double reciprocal(double value);
  
  /// Изменить знак
  double changeSign(double value);
  
  /// Вычислить площадь круга
  double circleArea(double radius);
  
  /// Вычислить длину окружности
  double circleCircumference(double radius);
  
  /// Вычислить угол наклона
  double angleSlope(double rise, double run);
  
  /// Вычислить длину дуги
  double arcLength(double radius, double angle);
  
  /// Вычислить площадь сектора
  double sectorArea(double radius, double angle);

  /// Вычислить площадь внутреннего сечения трубы из внутреннего диаметра
  double areaCircleSqInchFromId(double idInch);

  /// Вычислить объём трубы на фут из внутреннего диаметра
  double volumeCubicFeetPerFootFromIdInch(double idInch);

  /// Вычислить галлоны на фут из внутреннего диаметра
  double gallonsPerFootFromIdInch(double idInch);

  /// Вычислить вес наполненной трубы на фут
  /// Формула: weight_filled = pipeWeight + (fluidDensity * volume)
  double filledWeightPerFoot({
    required double pipePoundPerFt, // Вес трубы на фут в фунтах
    required double idInch, // Внутренний диаметр в дюймах
    required double fluidPoundPerGallon, // Плотность жидкости в фунтах на галлон
  });
}

/// {@macro special_functions_service.class}
final class SpecialFunctionsService implements ISpecialFunctionsService {
  @override
  double sin(double value) {
    return math.sin(value * math.pi / 180); // Конвертируем градусы в радианы
  }

  @override
  double cos(double value) {
    return math.cos(value * math.pi / 180); // Конвертируем градусы в радианы
  }

  @override
  double tan(double value) {
    return math.tan(value * math.pi / 180); // Конвертируем градусы в радианы
  }

  @override
  double asin(double value) {
    if (value < -1 || value > 1) {
      throw Exception('Значение арксинуса должно быть в диапазоне [-1, 1]');
    }
    return math.asin(value) * 180 / math.pi; // Конвертируем радианы в градусы
  }

  @override
  double acos(double value) {
    if (value < -1 || value > 1) {
      throw Exception('Значение арккосинуса должно быть в диапазоне [-1, 1]');
    }
    return math.acos(value) * 180 / math.pi; // Конвертируем радианы в градусы
  }

  @override
  double atan(double value) {
    // atan принимает безразмерное число (отношение тангенса), а не угол
    // Результат возвращается в градусах
    final result = math.atan(value) * 180 / math.pi;
    return result;
  }

  @override
  double sqrt(double value) {
    if (value < 0) {
      throw Exception('Квадратный корень из отрицательного числа');
    }
    return math.sqrt(value);
  }

  @override
  double pow(double base, double exponent) {
    return math.pow(base, exponent).toDouble();
  }

  @override
  double log(double value) {
    if (value <= 0) {
      throw Exception('Логарифм определен только для положительных чисел');
    }
    return math.log(value) / math.ln10; // Логарифм по основанию 10
  }

  @override
  double ln(double value) {
    if (value <= 0) {
      throw Exception('Натуральный логарифм определен только для положительных чисел');
    }
    return math.log(value);
  }

  @override
  double reciprocal(double value) {
    if (value == 0) {
      throw Exception('Деление на ноль');
    }
    return 1.0 / value;
  }

  @override
  double changeSign(double value) {
    return -value;
  }

  @override
  double circleArea(double radius) {
    if (radius < 0) {
      throw Exception('Радиус не может быть отрицательным');
    }
    return math.pi * radius * radius;
  }

  @override
  double circleCircumference(double radius) {
    if (radius < 0) {
      throw Exception('Радиус не может быть отрицательным');
    }
    return 2 * math.pi * radius;
  }

  @override
  double angleSlope(double rise, double run) {
    if (run == 0) {
      throw Exception('Горизонтальное расстояние не может быть нулевым');
    }
    return math.atan(rise / run) * 180 / math.pi; // Возвращаем угол в градусах
  }

  @override
  double arcLength(double radius, double angle) {
    if (radius < 0) {
      throw Exception('Радиус не может быть отрицательным');
    }
    return radius * angle * math.pi / 180; // Конвертируем угол в радианы
  }

  @override
  double sectorArea(double radius, double angle) {
    if (radius < 0) {
      throw Exception('Радиус не может быть отрицательным');
    }
    return 0.5 * radius * radius * angle * math.pi / 180; // Конвертируем угол в радианы
  }

  @override
  double areaCircleSqInchFromId(double idInch) {
    if (idInch <= 0) {
      throw Exception('Внутренний диаметр должен быть положительным');
    }
    // A = π * (ID/2)²
    return math.pi * math.pow(idInch / 2.0, 2.0);
  }

  @override
  double volumeCubicFeetPerFootFromIdInch(double idInch) {
    if (idInch <= 0) {
      throw Exception('Внутренний диаметр должен быть положительным');
    }
    // Площадь в квадратных дюймах
    final areaIn2 = areaCircleSqInchFromId(idInch);
    // Площадь в квадратных футах
    final areaFt2 = areaIn2 / 144.0;
    // Объём на фут (площадь * 1 фут)
    return areaFt2 * 1.0;
  }

  @override
  double gallonsPerFootFromIdInch(double idInch) {
    if (idInch <= 0) {
      throw Exception('Внутренний диаметр должен быть положительным');
    }
    // Объём в кубических футах на фут
    final cuft = volumeCubicFeetPerFootFromIdInch(idInch);
    // Конвертация в галлоны (1 ft³ = 7.48051945 галлонов)
    return cuft * 7.48051945;
  }

  @override
  double filledWeightPerFoot({
    required double pipePoundPerFt,
    required double idInch,
    required double fluidPoundPerGallon,
  }) {
    if (pipePoundPerFt < 0 || idInch <= 0 || fluidPoundPerGallon < 0) {
      throw Exception('Параметры должны быть неотрицательными, диаметр положительным');
    }
    // Галлоны на фут
    final galPerFt = gallonsPerFootFromIdInch(idInch);
    // Вес наполненной трубы: вес трубы + вес жидкости
    return pipePoundPerFt + galPerFt * fluidPoundPerGallon;
  }
}
