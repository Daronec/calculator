import 'dart:convert';
import 'package:flutter/services.dart';

/// Материал трубы
enum PipeMaterial {
  steel,
  copper,
  pvc,
  // Добавить другие материалы по необходимости
}

/// График трубы (schedule)
enum PipeSchedule {
  schedule40,
  schedule80,
  // Добавить другие графики по необходимости
}

/// Ключ для поиска трубы в каталоге
class PipeKey {
  final PipeMaterial material;
  final double nominalInch;
  final PipeSchedule schedule;

  const PipeKey({
    required this.material,
    required this.nominalInch,
    required this.schedule,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PipeKey &&
          runtimeType == other.runtimeType &&
          material == other.material &&
          nominalInch == other.nominalInch &&
          schedule == other.schedule;

  @override
  int get hashCode => Object.hash(material, nominalInch, schedule);
}

/// Запись в каталоге труб с данными в SI единицах
/// 
/// Все размеры хранятся в метрах (м).
/// Конвертация из дюймов выполняется один раз при загрузке данных.
class PipeStandardEntry {
  /// Номинальный размер трубы в дюймах (для UI)
  final double nominalInch;

  /// Внешний диаметр в метрах
  final double outerDiameter_m;

  /// Внутренний диаметр в метрах
  final double innerDiameter_m;

  /// Толщина стенки в метрах
  final double thickness_m;

  /// Вес на метр в килограммах
  final double weightPerMeter_kg;

  /// Площадь внутреннего сечения в квадратных метрах
  final double innerArea_m2;

  const PipeStandardEntry({
    required this.nominalInch,
    required this.outerDiameter_m,
    required this.innerDiameter_m,
    required this.thickness_m,
    required this.weightPerMeter_kg,
    required this.innerArea_m2,
  });

  /// Создать из JSON (данные в дюймах, конвертируем в метры)
  factory PipeStandardEntry.fromJson(Map<String, dynamic> json) {
    // Константы конвертации
    const inchToMeter = 0.0254;
    const poundPerFootToKgPerMeter = 0.453592 / 0.3048; // lb/ft -> kg/m
    const sqInchToSqMeter = 0.00064516;

    final nominalInch = (json['nominalInch'] as num).toDouble();
    final odInch = (json['odInch'] as num).toDouble();
    final idInch = (json['idInch'] as num).toDouble();
    final thkInch = (json['thkInch'] as num).toDouble();
    final poundPerFoot = (json['poundPerFoot'] as num).toDouble();
    final areaSqInch = (json['areaSqInch'] as num).toDouble();

    return PipeStandardEntry(
      nominalInch: nominalInch,
      outerDiameter_m: odInch * inchToMeter,
      innerDiameter_m: idInch * inchToMeter,
      thickness_m: thkInch * inchToMeter,
      weightPerMeter_kg: poundPerFoot * poundPerFootToKgPerMeter,
      innerArea_m2: areaSqInch * sqInchToSqMeter,
    );
  }
}

/// Каталог стандартных труб
/// 
/// Хранит данные о трубах в SI единицах.
/// Все размеры в метрах (м), вес в килограммах (кг).
class PipeCatalog {
  final Map<PipeKey, PipeStandardEntry> _data;

  PipeCatalog(this._data);

  /// Получить запись о трубе по ключу
  /// 
  /// Выбрасывает ArgumentError, если труба не найдена.
  PipeStandardEntry get(PipeKey key) {
    final entry = _data[key];
    if (entry == null) {
      throw ArgumentError('Pipe not found: $key');
    }
    return entry;
  }

  /// Найти запись по материалу и номинальному размеру
  /// 
  /// Возвращает null, если труба не найдена.
  PipeStandardEntry? lookup({
    required PipeMaterial material,
    required double nominalInch,
    PipeSchedule schedule = PipeSchedule.schedule40,
  }) {
    final key = PipeKey(
      material: material,
      nominalInch: nominalInch,
      schedule: schedule,
    );
    return _data[key];
  }

  /// Получить список доступных материалов
  List<PipeMaterial> getAvailableMaterials() {
    return _data.keys.map((key) => key.material).toSet().toList();
  }

  /// Получить список доступных размеров для материала
  List<double> getAvailableSizes(PipeMaterial material) {
    return _data.keys
        .where((key) => key.material == material)
        .map((key) => key.nominalInch)
        .toSet()
        .toList()
      ..sort();
  }

  /// Загрузить каталог из JSON файла
  /// 
  /// Конвертирует все данные из дюймов в метры при загрузке.
  static Future<PipeCatalog> loadFromJson() async {
    try {
      // Загружаем JSON файл из assets
      final String jsonString = await rootBundle.loadString(
        'lib/features/calculator/data/pipes_database.json',
      );

      final Map<String, dynamic> jsonData = json.decode(jsonString);

      final Map<PipeKey, PipeStandardEntry> catalog = {};

      // Парсим JSON и заполняем каталог
      jsonData.forEach((materialStr, sizesMap) {
        final material = _parseMaterial(materialStr);
        if (material == null) return;

        if (sizesMap is Map<String, dynamic>) {
          sizesMap.forEach((sizeStr, specJson) {
            final nominalInch = double.parse(sizeStr);
            final entry = PipeStandardEntry.fromJson(
              specJson as Map<String, dynamic>,
            );

            // Используем schedule40 по умолчанию
            // В будущем можно добавить поддержку разных графиков
            final key = PipeKey(
              material: material,
              nominalInch: nominalInch,
              schedule: PipeSchedule.schedule40,
            );

            catalog[key] = entry;
          });
        }
      });

      return PipeCatalog(catalog);
    } catch (e) {
      throw Exception('Ошибка загрузки каталога труб: $e');
    }
  }

  /// Парсинг материала из строки
  static PipeMaterial? _parseMaterial(String materialStr) {
    switch (materialStr.toUpperCase()) {
      case 'STEEL':
        return PipeMaterial.steel;
      case 'COPPER':
        return PipeMaterial.copper;
      case 'PVC':
        return PipeMaterial.pvc;
      default:
        return null;
    }
  }
}
