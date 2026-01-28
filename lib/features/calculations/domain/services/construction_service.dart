import 'package:calc/features/calculator/domain/services/special_functions_service.dart';
import 'package:calc/features/calculator/domain/services/unit_conversion_service_v2.dart' as v2;

/// {@template construction_service.class}
/// Сервис строительных расчетов.
/// Отвечает за расчеты, используемые при строительстве частного дома.
/// {@endtemplate}
abstract interface class IConstructionService {
  /// Площадь прямоугольника
  /// Формула: A = длина × ширина
  double rectangleArea(double length, double width);

  /// Площадь треугольника
  /// Формула: A = 0.5 × основание × высота
  double triangleArea(double base, double height);

  /// Объем параллелепипеда
  /// Формула: V = длина × ширина × высота
  double boxVolume(double length, double width, double height);

  /// Уклон в процентах
  /// Формула: уклон = (подъем / горизонтальное_расстояние) × 100
  double slopePercent(double rise, double run);

  /// Уклон в градусах
  /// Формула: угол = atan(подъем / горизонтальное_расстояние)
  double slopeDegrees(double rise, double run);

  /// Превышение по уклону
  /// Формула: превышение = (уклон / 100) × расстояние
  double elevationFromSlope(double slopePercent, double distance);

  /// Расстояние по превышению и уклону
  /// Формула: расстояние = превышение / (уклон / 100)
  double distanceFromElevation(double elevation, double slopePercent);

  /// Площадь трапеции
  /// Формула: A = 0.5 × (основание1 + основание2) × высота
  double trapezoidArea(double base1, double base2, double height);

  /// Объем цилиндра
  /// Формула: V = π × r² × высота
  double cylinderVolume(double radius, double height);

  /// Длина стропила (по ширине и высоте)
  /// Формула: L = √(ширина² + высота²)
  double rafterLengthFromDimensions(double width, double height);

  /// Длина стропила (по ширине и углу)
  /// Формула: L = ширина / cos(угол)
  double rafterLengthFromAngle(double width, double angleDegrees);

  /// Площадь односкатной кровли
  /// Формула: A = длина × ширина / cos(угол)
  double roofAreaSingle(double length, double width, double angleDegrees);

  /// Площадь двускатной кровли
  /// Формула: A = 2 × (длина × ширина / cos(угол))
  double roofAreaDouble(double length, double width, double angleDegrees);

  /// Объем бетона для фундамента
  /// Формула: V = длина × ширина × высота
  double concreteVolumeFoundation(double length, double width, double height);

  /// Количество кирпичей/блоков
  /// Формула: количество = (площадь_стены - площадь_проемов) / площадь_одного_блока × (1 + запас)
  double brickCount({
    required double wallArea,
    required double openingArea,
    required double brickArea,
    required double wasteFactor, // коэффициент запаса (обычно 1.05-1.10)
  });

  /// Количество мешков цемента
  /// Формула: мешки = (объем_бетона × кг_цемента_на_м³) / вес_мешка
  double cementBagsCount({
    required double concreteVolume, // в кубометрах
    required double cementPerCubicMeter, // кг цемента на м³
    required double bagWeight, // вес мешка в кг
  });
}

/// {@macro construction_service.class}
final class ConstructionService implements IConstructionService {
  final ISpecialFunctionsService _functionsService;
  // ignore: unused_field
  final v2.IUnitConversionService _conversionService; // Будет использоваться в моделях экранов для конвертации единиц

  /// {@macro construction_service.class}
  ConstructionService({
    required ISpecialFunctionsService functionsService,
    required v2.IUnitConversionService conversionService,
  })  : _functionsService = functionsService,
        _conversionService = conversionService;

  @override
  double rectangleArea(double length, double width) {
    if (length < 0 || width < 0) {
      throw Exception('Длина и ширина должны быть неотрицательными');
    }
    return length * width;
  }

  @override
  double triangleArea(double base, double height) {
    if (base < 0 || height < 0) {
      throw Exception('Основание и высота должны быть неотрицательными');
    }
    return 0.5 * base * height;
  }

  @override
  double boxVolume(double length, double width, double height) {
    if (length < 0 || width < 0 || height < 0) {
      throw Exception('Длина, ширина и высота должны быть неотрицательными');
    }
    return length * width * height;
  }

  @override
  double slopePercent(double rise, double run) {
    if (run == 0) {
      throw Exception('Горизонтальное расстояние не может быть нулевым');
    }
    return (rise / run) * 100;
  }

  @override
  double slopeDegrees(double rise, double run) {
    return _functionsService.angleSlope(rise, run);
  }

  @override
  double elevationFromSlope(double slopePercent, double distance) {
    if (distance < 0) {
      throw Exception('Расстояние должно быть неотрицательным');
    }
    return (slopePercent / 100) * distance;
  }

  @override
  double distanceFromElevation(double elevation, double slopePercent) {
    if (slopePercent == 0) {
      throw Exception('Уклон не может быть нулевым');
    }
    return elevation / (slopePercent / 100);
  }

  @override
  double trapezoidArea(double base1, double base2, double height) {
    if (base1 < 0 || base2 < 0 || height < 0) {
      throw Exception('Основания и высота должны быть неотрицательными');
    }
    return 0.5 * (base1 + base2) * height;
  }

  @override
  double cylinderVolume(double radius, double height) {
    if (radius < 0 || height < 0) {
      throw Exception('Радиус и высота должны быть неотрицательными');
    }
    // Используем площадь круга из SpecialFunctionsService
    final area = _functionsService.circleArea(radius);
    return area * height;
  }

  @override
  double rafterLengthFromDimensions(double width, double height) {
    if (width < 0 || height < 0) {
      throw Exception('Ширина и высота должны быть неотрицательными');
    }
    // L = √(ширина² + высота²)
    return _functionsService.sqrt(
      _functionsService.pow(width, 2) + _functionsService.pow(height, 2),
    );
  }

  @override
  double rafterLengthFromAngle(double width, double angleDegrees) {
    if (width < 0) {
      throw Exception('Ширина должна быть неотрицательной');
    }
    if (angleDegrees <= 0 || angleDegrees >= 90) {
      throw Exception('Угол должен быть в диапазоне (0, 90) градусов');
    }
    // L = ширина / cos(угол)
    final cosAngle = _functionsService.cos(angleDegrees);
    if (cosAngle == 0) {
      throw Exception('Косинус угла не может быть нулевым');
    }
    return width / cosAngle;
  }

  @override
  double roofAreaSingle(double length, double width, double angleDegrees) {
    if (length < 0 || width < 0) {
      throw Exception('Длина и ширина должны быть неотрицательными');
    }
    if (angleDegrees <= 0 || angleDegrees >= 90) {
      throw Exception('Угол должен быть в диапазоне (0, 90) градусов');
    }
    // A = длина × ширина / cos(угол)
    final cosAngle = _functionsService.cos(angleDegrees);
    if (cosAngle == 0) {
      throw Exception('Косинус угла не может быть нулевым');
    }
    return length * width / cosAngle;
  }

  @override
  double roofAreaDouble(double length, double width, double angleDegrees) {
    // Двускатная кровля = 2 × односкатная
    return 2 * roofAreaSingle(length, width, angleDegrees);
  }

  @override
  double concreteVolumeFoundation(double length, double width, double height) {
    // Аналогично boxVolume, но с более понятным названием для строительства
    return boxVolume(length, width, height);
  }

  @override
  double brickCount({
    required double wallArea,
    required double openingArea,
    required double brickArea,
    required double wasteFactor,
  }) {
    if (wallArea < 0 || openingArea < 0 || brickArea <= 0 || wasteFactor < 1) {
      throw Exception(
        'Площади должны быть неотрицательными, площадь блока положительной, '
        'коэффициент запаса >= 1',
      );
    }
    if (openingArea > wallArea) {
      throw Exception('Площадь проемов не может быть больше площади стены');
    }
    // количество = (площадь_стены - площадь_проемов) / площадь_одного_блока × (1 + запас)
    final netArea = wallArea - openingArea;
    return (netArea / brickArea) * wasteFactor;
  }

  @override
  double cementBagsCount({
    required double concreteVolume,
    required double cementPerCubicMeter,
    required double bagWeight,
  }) {
    if (concreteVolume < 0 || cementPerCubicMeter < 0 || bagWeight <= 0) {
      throw Exception(
        'Объем и расход цемента должны быть неотрицательными, '
        'вес мешка положительным',
      );
    }
    // мешки = (объем_бетона × кг_цемента_на_м³) / вес_мешка
    final totalCement = concreteVolume * cementPerCubicMeter;
    return totalCement / bagWeight;
  }
}

