import 'dart:convert';
import 'package:flutter/services.dart';

import 'package:calc/features/calculator/domain/entities/fitting_radius.dart';

/// @deprecated Используйте [Elbow] из `domain/geometry/elbow.dart` вместо этого.
/// Этот сервис будет удален после завершения рефакторинга (ШАГ 5).
/// 
/// Единственный источник истины для геометрии отвода - Center Line Radius (CLR).
/// Внутренний и внешний радиусы вычисляются динамически на основе CLR и OD трубы.
/// 
/// Сервис для работы с базой данных радиусов фитингов.
/// Загружает данные из JSON файла и предоставляет методы для поиска радиусов фитингов.
abstract interface class IFittingRadiiService {
  /// Загрузить базу данных радиусов фитингов из JSON файла.
  Future<void> loadDatabase();

  /// Найти радиусы фитинга по материалу, типу отвода и размеру.
  /// Возвращает null, если фитинг не найден.
  /// 
  /// Примечание: возвращает только CLR (centerRadius). 
  /// Для получения innerRadius и outerRadius используйте методы calculateInnerRadius() и calculateOuterRadius()
  /// на основе OD трубы.
  FittingRadius? lookupFittingRadius({
    required String material,
    required String elbowType, // 'LONG_RADIUS' или 'SHORT_RADIUS'
    required double pipeSize,
  });

  /// Проверить, загружена ли база данных.
  bool get isDatabaseLoaded;
}

/// {@macro fitting_radii_service.class}
final class FittingRadiiService implements IFittingRadiiService {
  /// База данных радиусов: материал -> тип отвода -> размер -> радиусы
  final Map<String, Map<String, Map<double, FittingRadius>>> _fittingDatabase = {};

  bool _isDatabaseLoaded = false;

  @override
  bool get isDatabaseLoaded => _isDatabaseLoaded;

  @override
  Future<void> loadDatabase() async {
    try {
      // Загружаем JSON файл из assets
      final String jsonString = await rootBundle.loadString(
        'lib/features/calculator/data/fitting_radii_database.json',
      );

      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Очищаем существующую базу данных
      _fittingDatabase.clear();

      // Парсим JSON и заполняем базу данных
      jsonData.forEach((material, elbowTypesMap) {
        final Map<String, Map<double, FittingRadius>> elbowTypes = {};
        
        if (elbowTypesMap is Map<String, dynamic>) {
          elbowTypesMap.forEach((elbowType, sizesMap) {
            final Map<double, FittingRadius> sizes = {};
            
            if (sizesMap is Map<String, dynamic>) {
              sizesMap.forEach((sizeStr, radiusJson) {
                final size = double.parse(sizeStr);
                final radius = FittingRadius.fromJson(radiusJson as Map<String, dynamic>);
                sizes[size] = radius;
              });
            }
            
            elbowTypes[elbowType] = sizes;
          });
        }
        
        _fittingDatabase[material.toUpperCase()] = elbowTypes;
      });

      _isDatabaseLoaded = true;
    } catch (e) {
      throw Exception('Ошибка загрузки базы данных радиусов фитингов: $e');
    }
  }

  @override
  FittingRadius? lookupFittingRadius({
    required String material,
    required String elbowType,
    required double pipeSize,
  }) {
    if (!_isDatabaseLoaded) {
      throw Exception('База данных не загружена. Вызовите loadDatabase() сначала.');
    }

    final materialData = _fittingDatabase[material.toUpperCase()];
    if (materialData == null) {
      return null;
    }

    final elbowTypeData = materialData[elbowType.toUpperCase()];
    if (elbowTypeData == null) {
      return null;
    }

    // Ищем точное совпадение размера
    if (elbowTypeData.containsKey(pipeSize)) {
      return elbowTypeData[pipeSize];
    }

    // Если точного совпадения нет, ищем ближайший размер
    final availableSizes = elbowTypeData.keys.toList()..sort();
    
    // Ищем ближайший размер (меньший или равный)
    double? closestSize;
    for (final size in availableSizes.reversed) {
      if (size <= pipeSize) {
        closestSize = size;
        break;
      }
    }

    // Если не нашли меньший, берем наименьший доступный
    if (closestSize == null && availableSizes.isNotEmpty) {
      closestSize = availableSizes.first;
    }

    return closestSize != null ? elbowTypeData[closestSize] : null;
  }
}

