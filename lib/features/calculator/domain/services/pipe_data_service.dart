import 'dart:convert';
import 'package:flutter/services.dart';

import 'package:calc/features/calculator/domain/entities/pipe_spec.dart';

/// {@template pipe_data_service.class}
/// Сервис для работы с данными о трубах.
/// Загружает данные из JSON файла и предоставляет методы для поиска спецификаций труб.
/// {@endtemplate}
abstract interface class IPipeDataService {
  /// Загрузить базу данных труб из JSON файла.
  Future<void> loadDatabase();

  /// Найти спецификацию трубы по материалу и номинальному размеру.
  /// Возвращает null, если труба не найдена.
  PipeSpec? lookupPipe(String material, double nominalSize);

  /// Получить список доступных материалов.
  List<String> getAvailableMaterials();

  /// Получить список доступных размеров для указанного материала.
  List<double> getAvailableSizes(String material);

  /// Проверить, загружена ли база данных.
  bool get isDatabaseLoaded;
}

/// {@macro pipe_data_service.class}
final class PipeDataService implements IPipeDataService {
  /// База данных труб: материал -> размер -> спецификация
  final Map<String, Map<double, PipeSpec>> _pipeDatabase = {};

  bool _isDatabaseLoaded = false;

  @override
  bool get isDatabaseLoaded => _isDatabaseLoaded;

  @override
  Future<void> loadDatabase() async {
    try {
      // Загружаем JSON файл из assets
      final String jsonString = await rootBundle.loadString(
        'lib/features/calculator/data/pipes_database.json',
      );

      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Очищаем существующую базу данных
      _pipeDatabase.clear();

      // Парсим JSON и заполняем базу данных
      jsonData.forEach((material, sizesMap) {
        final Map<double, PipeSpec> sizes = {};
        
        if (sizesMap is Map<String, dynamic>) {
          sizesMap.forEach((sizeStr, specJson) {
            final size = double.parse(sizeStr);
            final spec = PipeSpec.fromJson(specJson as Map<String, dynamic>);
            sizes[size] = spec;
          });
        }
        
        _pipeDatabase[material] = sizes;
      });

      _isDatabaseLoaded = true;
    } catch (e) {
      throw Exception('Ошибка загрузки базы данных труб: $e');
    }
  }

  @override
  PipeSpec? lookupPipe(String material, double nominalSize) {
    if (!_isDatabaseLoaded) {
      throw Exception('База данных не загружена. Вызовите loadDatabase() сначала.');
    }

    final materialData = _pipeDatabase[material.toUpperCase()];
    if (materialData == null) {
      return null;
    }

    // Ищем точное совпадение размера
    if (materialData.containsKey(nominalSize)) {
      return materialData[nominalSize];
    }

    // Если точного совпадения нет, ищем ближайший размер
    final availableSizes = materialData.keys.toList()..sort();
    
    // Ищем ближайший размер (меньший или равный)
    double? closestSize;
    for (final size in availableSizes.reversed) {
      if (size <= nominalSize) {
        closestSize = size;
        break;
      }
    }

    // Если не нашли меньший, берем наименьший доступный
    if (closestSize == null && availableSizes.isNotEmpty) {
      closestSize = availableSizes.first;
    }

    return closestSize != null ? materialData[closestSize] : null;
  }

  @override
  List<String> getAvailableMaterials() {
    if (!_isDatabaseLoaded) {
      return [];
    }
    return _pipeDatabase.keys.toList()..sort();
  }

  @override
  List<double> getAvailableSizes(String material) {
    if (!_isDatabaseLoaded) {
      return [];
    }

    final materialData = _pipeDatabase[material.toUpperCase()];
    if (materialData == null) {
      return [];
    }

    return materialData.keys.toList()..sort();
  }
}
