import 'dart:math';

import 'equipment_type.dart';
import 'installation_type.dart';
import 'duct_material.dart';
import 'insulation_factor.dart';
import 'ventilation_schedule.dart';

/// {@template hvac_calculation.class}
/// Расчеты отопления, вентиляции и кондиционирования.
/// {@endtemplate}
class HvacCalculation {
  /// {@macro hvac_calculation.class}
  const HvacCalculation();

  /// Расчет размера вытяжного вентилятора по оборудованию
  /// Формула: CFM = (BTU/час) / 1.08 × ΔT
  /// где CFM - кубические футы в минуту, BTU - британские тепловые единицы
  static double calculateExhaustFanSizeByEquipment({
    required double btuPerHour, // BTU в час
    required double temperatureDifference, // Разница температур в °F
  }) {
    if (temperatureDifference == 0) {
      throw ArgumentError('Разница температур не может быть равна нулю');
    }
    return btuPerHour / (1.08 * temperatureDifference);
  }

  /// Расчет размера вытяжного вентилятора по размеру помещения
  /// Формула: CFM = (Длина × Ширина × Высота) × ACH / 60
  /// где ACH - воздухообмен в час
  static double calculateExhaustFanSizeByRoomSize({
    required double length, // Длина в футах
    required double width,  // Ширина в футах
    required double height, // Высота в футах
    required double airChangesPerHour, // Воздухообмен в час
  }) {
    final roomVolume = length * width * height;
    return (roomVolume * airChangesPerHour) / 60;
  }

  /// Расчет вентилятора для всего дома
  /// Формула: CFM = Площадь дома × 0.35
  /// где площадь в квадратных футах
  static double calculateWholeHouseFanSize({
    required double houseArea, // Площадь дома в кв. футах
  }) {
    return houseArea * 0.35;
  }

  /// Расчет потока воздуха
  /// Формула: CFM = (Площадь × Скорость) / 144
  /// где площадь в кв. дюймах, скорость в футах в минуту
  static double calculateAirFlow({
    required double area, // Площадь в кв. дюймах
    required double velocity, // Скорость в футах в минуту
  }) {
    return (area * velocity) / 144;
  }

  /// Расчет вентиляции чердака
  /// Формула: CFM = Площадь чердака × 0.7
  /// где площадь в квадратных футах
  static double calculateAtticVentilation({
    required double atticArea, // Площадь чердака в кв. футах
  }) {
    return atticArea * 0.7;
  }

  /// Оценщик отопления
  /// Формула: BTU = Площадь × Коэффициент × Разница температур
  /// где коэффициент зависит от типа помещения
  static double calculateHeatingEstimate({
    required double area, // Площадь в кв. футах
    required double temperatureDifference, // Разница температур в °F
    required double roomTypeMultiplier, // Коэффициент типа помещения
  }) {
    return area * roomTypeMultiplier * temperatureDifference;
  }

  /// Коэффициенты для разных типов помещений
  static const Map<String, double> roomTypeMultipliers = {
    'Жилая комната': 1.0,
    'Спальня': 0.8,
    'Кухня': 1.2,
    'Ванная': 1.5,
    'Гараж': 0.6,
    'Подвал': 0.7,
    'Чердак': 0.5,
  };

  /// Улучшенный расчет размера вытяжного вентилятора по оборудованию
  /// Формула: CFM = (Q_оборудование × K_тип × K_эффективность × K_безопасность) / (1.08 × ΔT × ρ_воздуха)
  static double calculateExhaustFanSizeByEquipmentAdvanced({
    required double equipmentPower, // Мощность оборудования в BTU/час
    required EquipmentType equipmentType, // Тип оборудования
    required InstallationType installationType, // Тип установки
    required double temperatureDifference, // Разница температур в °F
    required double altitude, // Высота над уровнем моря в метрах
    required double safetyFactor, // Коэффициент безопасности (1.1-1.3)
    required double roomLength, // Длина помещения в футах
    required double roomWidth, // Ширина помещения в футах
    required double roomHeight, // Высота помещения в футах
    required int peopleCount, // Количество людей
    required InsulationFactor insulationFactor, // Коэффициент теплоизоляции
    required VentilationSchedule schedule, // График работы
    double additionalHeatSources = 0, // Дополнительные источники тепла в BTU/час
  }) {
    // Плотность воздуха в зависимости от высоты
    final airDensity = _calculateAirDensity(altitude);
    
    // Общая тепловая нагрузка
    final totalHeatLoad = _calculateTotalHeatLoad(
      equipmentPower,
      equipmentType,
      roomLength,
      roomWidth,
      roomHeight,
      peopleCount,
      additionalHeatSources,
      insulationFactor,
    );

    // Расчет CFM
    final cfm = (totalHeatLoad * 
                 equipmentType.coefficient * 
                 installationType.efficiencyCoefficient * 
                 safetyFactor) / 
                (1.08 * temperatureDifference * airDensity);

    // Применяем коэффициент использования по графику
    return cfm * schedule.usageFactor;
  }

  /// Расчет потери давления в воздуховоде
  /// Формула: ΔP = (L × V² × ρ × f) / (2 × D)
  static double calculatePressureDrop({
    required double ductLength, // Длина воздуховода в футах
    required double airVelocity, // Скорость воздуха в футах в минуту
    required double ductDiameter, // Диаметр воздуховода в дюймах
    required DuctMaterial material, // Материал воздуховода
    required double altitude, // Высота над уровнем моря в метрах
    int bends = 0, // Количество поворотов
    int filters = 0, // Количество фильтров
  }) {
    final airDensity = _calculateAirDensity(altitude);
    final frictionCoefficient = material.frictionCoefficient;
    
    // Основные потери давления
    final basicPressureDrop = (ductLength * 
                               airVelocity * airVelocity * 
                               airDensity * 
                               frictionCoefficient) / 
                              (2 * ductDiameter);
    
    // Дополнительные потери от поворотов (0.1 дюйма водяного столба на поворот)
    final bendLosses = bends * 0.1;
    
    // Дополнительные потери от фильтров (0.2 дюйма водяного столба на фильтр)
    final filterLosses = filters * 0.2;
    
    return basicPressureDrop + bendLosses + filterLosses;
  }

  /// Расчет мощности вентилятора
  /// Формула: P = (CFM × ΔP) / (6356 × η)
  static double calculateFanPower({
    required double cfm, // Расход воздуха в CFM
    required double pressureDrop, // Потери давления в дюймах водяного столба
    required double efficiency, // КПД вентилятора (0.6-0.9)
  }) {
    return (cfm * pressureDrop) / (6356 * efficiency);
  }

  /// Расчет энергопотребления вентилятора
  static double calculateEnergyConsumption({
    required double fanPower, // Мощность вентилятора в л.с.
    required VentilationSchedule schedule, // График работы
    required double electricityCost, // Стоимость электроэнергии за кВт⋅ч
  }) {
    // Конвертируем л.с. в кВт
    final powerInKw = fanPower * 0.746;
    
    // Энергопотребление в день
    final dailyConsumption = powerInKw * schedule.hoursPerDay;
    
    // Энергопотребление в месяц
    final monthlyConsumption = dailyConsumption * 30;
    
    // Стоимость в месяц
    return monthlyConsumption * electricityCost;
  }

  /// Расчет уровня шума вентилятора
  static double calculateNoiseLevel({
    required double cfm, // Расход воздуха в CFM
    required InstallationType installationType, // Тип установки
    required double distance, // Расстояние от вентилятора в футах
  }) {
    // Базовый уровень шума зависит от типа установки
    double baseNoise = installationType.noiseLevel;
    
    // Увеличение шума с ростом CFM (логарифмическая зависимость)
    final cfmFactor = 10 * log(cfm / 1000);
    
    // Уменьшение шума с расстоянием
    final distanceFactor = -20 * log(distance / 10);
    
    return baseNoise + cfmFactor + distanceFactor;
  }

  /// Расчет плотности воздуха в зависимости от высоты
  static double _calculateAirDensity(double altitude) {
    // Стандартная плотность воздуха на уровне моря: 0.075 lb/ft³
    // Уменьшается с высотой примерно на 1% на каждые 300 футов
    final altitudeInFeet = altitude * 3.28084; // метры в футы
    final densityReduction = altitudeInFeet / 300 * 0.01;
    return 0.075 * (1 - densityReduction);
  }

  /// Расчет общей тепловой нагрузки
  static double _calculateTotalHeatLoad(
    double equipmentPower,
    EquipmentType equipmentType,
    double roomLength,
    double roomWidth,
    double roomHeight,
    int peopleCount,
    double additionalHeatSources,
    InsulationFactor insulationFactor,
  ) {
    // Тепловая нагрузка от оборудования
    final equipmentHeat = equipmentPower * equipmentType.coefficient;
    
    // Тепловая нагрузка от людей (400 BTU/час на человека)
    final peopleHeat = peopleCount * 400;
    
    // Тепловая нагрузка от помещения (зависит от объема и теплоизоляции)
    final roomVolume = roomLength * roomWidth * roomHeight;
    final roomHeat = roomVolume * 0.5 * insulationFactor.coefficient;
    
    // Дополнительные источники тепла
    final additionalHeat = additionalHeatSources;
    
    return equipmentHeat + peopleHeat + roomHeat + additionalHeat;
  }
}
