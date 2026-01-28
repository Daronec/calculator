import 'package:calc/features/calculator/domain/services/special_functions_service.dart';

/// {@template pipe_bend_service.class}
/// 
/// @deprecated Используйте [CalculatorEngine] с [CalculationType.pipeBend] вместо этого.
/// Этот сервис будет удален после завершения рефакторинга (ШАГ 5).
/// 
/// Вся логика расчетов отводов перенесена в CalculatorEngine.
/// Используйте CalculatorEngine.calculate() с CalculationInput(type: CalculationType.pipeBend).
/// {@endtemplate}
/// 
/// @deprecated Используйте CalculatorEngine вместо этого
/// Сервис для расчетов отводов труб (RUN, OFST, TRAV).
/// Реализует формулы из Pipe Trades Pro для вычисления углов и сторон при монтаже труб.
@Deprecated('Используйте CalculatorEngine с CalculationType.pipeBend')
abstract interface class IPipeBendService {
  /// Вычислить TRAV (гипотенузу) из RUN и OFST.
  /// Формула: TRAV = sqrt(RUN² + OFST²)
  double calculateTravelFromRunOffset({
    required double run,
    required double offset,
  });

  /// Вычислить угол из RUN и OFST.
  /// Формула: angle = atan(OFST / RUN) в градусах
  double calculateAngleFromRunOffset({
    required double run,
    required double offset,
  });

  /// Вычислить RUN из TRAV и OFST.
  /// Формула: RUN = sqrt(TRAV² - OFST²)
  double calculateRunFromTravelOffset({
    required double travel,
    required double offset,
  });

  /// Вычислить OFST из TRAV и RUN.
  /// Формула: OFST = sqrt(TRAV² - RUN²)
  double calculateOffsetFromTravelRun({
    required double travel,
    required double run,
  });

  /// Вычислить TRAV из OFST и угла.
  /// Формула: TRAV = OFST / sin(angle)
  double calculateTravelFromOffsetAngle({
    required double offset,
    required double angleDegrees,
  });

  /// Вычислить угол из OFST и TRAV.
  /// Формула: angle = asin(OFST / TRAV) в градусах
  double calculateAngleFromOffsetTravel({
    required double offset,
    required double travel,
  });

  /// Вычислить RUN из OFST и угла.
  /// Формула: RUN = OFST / tan(angle)
  double calculateRunFromOffsetAngle({
    required double offset,
    required double angleDegrees,
  });

  /// Вычислить OFST из RUN и угла.
  /// Формула: OFST = RUN * tan(angle)
  double calculateOffsetFromRunAngle({
    required double run,
    required double angleDegrees,
  });

  /// Вычислить длину обрезаемой трубы (CUT).
  /// Формула: CUT = TRAV - TO - GAP
  double calculateCut({
    required double travel,
    required double takeOut,
    required double gap,
  });

  /// Вычислить длину дуги (IARC, CARC, OARC).
  /// Формула: arcLength = radius * angleRad
  double calculateArcLength({
    required double radius,
    required double angleDegrees,
  });

  /// Вычислить угол фитинга (FIT°).
  /// Формула: FIT° = atan(offset / run) в градусах
  double calculateFitAngle({
    required double offset,
    required double run,
  });

  /// Вычислить длину для отвода со смещением (BEND).
  /// Формула: LNTH = sqrt((run - advance)² + offset²)
  double calculateLengthForOffsetBend({
    required double offset,
    required double run,
    double advance = 0,
  });

  /// Вычислить внутреннюю дугу (IARC) для фитинга
  /// Формула: IARC = innerRadius * angleRad
  double calculateInnerArc({
    required double innerRadius,
    required double angleDegrees,
  });

  /// Вычислить центральную дугу (CARC) для фитинга
  /// Формула: CARC = centerRadius * angleRad
  double calculateCenterArc({
    required double centerRadius,
    required double angleDegrees,
  });

  /// Вычислить внешнюю дугу (OARC) для фитинга
  /// Формула: OARC = outerRadius * angleRad
  double calculateOuterArc({
    required double outerRadius,
    required double angleDegrees,
  });
}

/// {@macro pipe_bend_service.class}
/// 
/// @deprecated Используйте CalculatorEngine вместо этого
@Deprecated('Используйте CalculatorEngine с CalculationType.pipeBend')
final class PipeBendService implements IPipeBendService {
  final ISpecialFunctionsService _specialFunctions;

  /// {@macro pipe_bend_service.class}
  PipeBendService({required ISpecialFunctionsService specialFunctions})
      : _specialFunctions = specialFunctions;

  @override
  double calculateTravelFromRunOffset({
    required double run,
    required double offset,
  }) {
    if (run < 0 || offset < 0) {
      throw Exception('RUN и OFST должны быть неотрицательными');
    }
    // TRAV = sqrt(RUN² + OFST²)
    return _specialFunctions.sqrt(
      _specialFunctions.pow(run, 2) + _specialFunctions.pow(offset, 2),
    );
  }

  @override
  double calculateAngleFromRunOffset({
    required double run,
    required double offset,
  }) {
    if (run == 0) {
      throw Exception('RUN не может быть равен нулю');
    }
    if (run < 0 || offset < 0) {
      throw Exception('RUN и OFST должны быть неотрицательными');
    }
    // angle = atan(OFST / RUN) в градусах
    return _specialFunctions.atan(offset / run);
  }

  @override
  double calculateRunFromTravelOffset({
    required double travel,
    required double offset,
  }) {
    if (travel <= 0 || offset < 0) {
      throw Exception('TRAV должен быть положительным, OFST неотрицательным');
    }
    if (offset >= travel) {
      throw Exception('OFST не может быть больше или равен TRAV');
    }
    // RUN = sqrt(TRAV² - OFST²)
    return _specialFunctions.sqrt(
      _specialFunctions.pow(travel, 2) - _specialFunctions.pow(offset, 2),
    );
  }

  @override
  double calculateOffsetFromTravelRun({
    required double travel,
    required double run,
  }) {
    if (travel <= 0 || run < 0) {
      throw Exception('TRAV должен быть положительным, RUN неотрицательным');
    }
    if (run >= travel) {
      throw Exception('RUN не может быть больше или равен TRAV');
    }
    // OFST = sqrt(TRAV² - RUN²)
    return _specialFunctions.sqrt(
      _specialFunctions.pow(travel, 2) - _specialFunctions.pow(run, 2),
    );
  }

  @override
  double calculateTravelFromOffsetAngle({
    required double offset,
    required double angleDegrees,
  }) {
    if (offset < 0) {
      throw Exception('OFST должен быть неотрицательным');
    }
    if (angleDegrees <= 0 || angleDegrees >= 90) {
      throw Exception('Угол должен быть в диапазоне (0, 90) градусов');
    }
    // TRAV = OFST / sin(angle)
    final sinValue = _specialFunctions.sin(angleDegrees);
    if (sinValue == 0) {
      throw Exception('sin(angle) не может быть равен нулю');
    }
    return offset / sinValue;
  }

  @override
  double calculateAngleFromOffsetTravel({
    required double offset,
    required double travel,
  }) {
    if (offset < 0 || travel <= 0) {
      throw Exception('OFST должен быть неотрицательным, TRAV положительным');
    }
    if (offset >= travel) {
      throw Exception('OFST не может быть больше или равен TRAV');
    }
    // angle = asin(OFST / TRAV) в градусах
    final ratio = offset / travel;
    if (ratio > 1 || ratio < -1) {
      throw Exception('OFST/TRAV должно быть в диапазоне [-1, 1]');
    }
    return _specialFunctions.asin(ratio);
  }

  @override
  double calculateRunFromOffsetAngle({
    required double offset,
    required double angleDegrees,
  }) {
    if (offset < 0) {
      throw Exception('OFST должен быть неотрицательным');
    }
    if (angleDegrees <= 0 || angleDegrees >= 90) {
      throw Exception('Угол должен быть в диапазоне (0, 90) градусов');
    }
    // RUN = OFST / tan(angle)
    final tanValue = _specialFunctions.tan(angleDegrees);
    if (tanValue == 0) {
      throw Exception('tan(angle) не может быть равен нулю');
    }
    return offset / tanValue;
  }

  @override
  double calculateOffsetFromRunAngle({
    required double run,
    required double angleDegrees,
  }) {
    if (run < 0) {
      throw Exception('RUN должен быть неотрицательным');
    }
    if (angleDegrees <= 0 || angleDegrees >= 90) {
      throw Exception('Угол должен быть в диапазоне (0, 90) градусов');
    }
    // OFST = RUN * tan(angle)
    return run * _specialFunctions.tan(angleDegrees);
  }

  @override
  double calculateCut({
    required double travel,
    required double takeOut,
    required double gap,
  }) {
    if (travel < 0 || takeOut < 0 || gap < 0) {
      throw Exception('TRAV, TO и GAP должны быть неотрицательными');
    }
    // CUT = TRAV - TO - GAP
    final result = travel - takeOut - gap;
    if (result < 0) {
      throw Exception('Результат CUT не может быть отрицательным');
    }
    return result;
  }

  @override
  double calculateArcLength({
    required double radius,
    required double angleDegrees,
  }) {
    if (radius < 0) {
      throw Exception('Радиус не может быть отрицательным');
    }
    if (angleDegrees < 0 || angleDegrees > 360) {
      throw Exception('Угол должен быть в диапазоне [0, 360] градусов');
    }
    // arcLength = radius * angleRad
    return _specialFunctions.arcLength(radius, angleDegrees);
  }

  @override
  double calculateFitAngle({
    required double offset,
    required double run,
  }) {
    if (run == 0) {
      throw Exception('RUN не может быть равен нулю');
    }
    if (run < 0 || offset < 0) {
      throw Exception('RUN и OFST должны быть неотрицательными');
    }
    // FIT° = atan(offset / run) в градусах
    return _specialFunctions.atan(offset / run);
  }

  @override
  double calculateLengthForOffsetBend({
    required double offset,
    required double run,
    double advance = 0,
  }) {
    if (run < 0 || offset < 0 || advance < 0) {
      throw Exception('RUN, OFST и advance должны быть неотрицательными');
    }
    // LNTH = sqrt((run - advance)² + offset²)
    final effectiveRun = run - advance;
    if (effectiveRun < 0) {
      throw Exception('effectiveRun (run - advance) не может быть отрицательным');
    }
    return _specialFunctions.sqrt(
      _specialFunctions.pow(effectiveRun, 2) + _specialFunctions.pow(offset, 2),
    );
  }

  @override
  double calculateInnerArc({
    required double innerRadius,
    required double angleDegrees,
  }) {
    if (innerRadius < 0) {
      throw Exception('Внутренний радиус не может быть отрицательным');
    }
    if (angleDegrees < 0 || angleDegrees > 360) {
      throw Exception('Угол должен быть в диапазоне [0, 360] градусов');
    }
    // IARC = innerRadius * angleRad
    return _specialFunctions.arcLength(innerRadius, angleDegrees);
  }

  @override
  double calculateCenterArc({
    required double centerRadius,
    required double angleDegrees,
  }) {
    if (centerRadius < 0) {
      throw Exception('Центральный радиус не может быть отрицательным');
    }
    if (angleDegrees < 0 || angleDegrees > 360) {
      throw Exception('Угол должен быть в диапазоне [0, 360] градусов');
    }
    // CARC = centerRadius * angleRad
    return _specialFunctions.arcLength(centerRadius, angleDegrees);
  }

  @override
  double calculateOuterArc({
    required double outerRadius,
    required double angleDegrees,
  }) {
    if (outerRadius < 0) {
      throw Exception('Внешний радиус не может быть отрицательным');
    }
    if (angleDegrees < 0 || angleDegrees > 360) {
      throw Exception('Угол должен быть в диапазоне [0, 360] градусов');
    }
    // OARC = outerRadius * angleRad
    return _specialFunctions.arcLength(outerRadius, angleDegrees);
  }
}
