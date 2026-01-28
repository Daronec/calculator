import 'package:calc/core/units/quantity.dart';
import 'package:calc/core/units/quantities/density.dart';
import 'package:calc/core/units/quantities/electrical_current.dart';
import 'package:calc/core/units/quantities/electrical_power.dart';
import 'package:calc/core/units/quantities/electrical_voltage.dart';
import 'package:calc/core/units/quantities/flow_rate.dart';
import 'package:calc/core/units/quantities/length.dart';
import 'package:calc/core/units/quantities/moment.dart';
import 'package:calc/core/units/quantities/power.dart';
import 'package:calc/core/units/quantities/pressure.dart';
import 'package:calc/core/units/quantities/temperature.dart';
import 'package:calc/core/units/quantities/torque.dart';
import 'package:calc/core/units/quantities/volume.dart';
import 'package:calc/core/units/quantities/weight.dart';
import 'package:calc/core/units/quantities/weight_of_liquids.dart';
import 'package:calc/features/calculations/domain/converters/converter_config.dart';

/// {@template converters_registry.class}
/// Реестр всех конвертеров единиц измерения.
/// 
/// Единый источник правды для:
/// - навигации
/// - категорий
/// - поиска
/// 
/// Все конвертеры регистрируются здесь.
/// {@endtemplate}
class ConvertersRegistry {
  /// Список всех конвертеров
  static final List<ConverterConfig> all = [
    // Объём
    ConverterConfig(
      id: 'volume',
      titleKey: 'Конвертер объёма',
      quantity: Quantity.volume,
      defaultFrom: VolumeUnits.liter,
      defaultTo: VolumeUnits.gallon,
    ),

    // Температура
    ConverterConfig(
      id: 'temperature',
      titleKey: 'Конвертер температуры',
      quantity: Quantity.temperature,
      defaultFrom: TemperatureUnits.celsius,
      defaultTo: TemperatureUnits.fahrenheit,
    ),

    // Давление
    ConverterConfig(
      id: 'pressure',
      titleKey: 'Конвертер давления',
      quantity: Quantity.pressure,
      defaultFrom: PressureUnits.bar,
      defaultTo: PressureUnits.psi,
    ),

    // Длина
    ConverterConfig(
      id: 'length',
      titleKey: 'Конвертер длины',
      quantity: Quantity.length,
      defaultFrom: LengthUnits.meter,
      defaultTo: LengthUnits.foot,
    ),

    // Масса/Вес
    ConverterConfig(
      id: 'weight',
      titleKey: 'Конвертер веса',
      quantity: Quantity.weight,
      defaultFrom: WeightUnits.kilogram,
      defaultTo: WeightUnits.pound,
    ),

    // Скорость потока
    ConverterConfig(
      id: 'flowRate',
      titleKey: 'Конвертер расхода',
      quantity: Quantity.flowRate,
      defaultFrom: FlowRateUnits.literPerSecond,
      defaultTo: FlowRateUnits.gallonPerMinute,
    ),

    // Плотность
    ConverterConfig(
      id: 'density',
      titleKey: 'Конвертер плотности',
      quantity: Quantity.density,
      defaultFrom: DensityUnits.kilogramPerCubicMeter,
      defaultTo: DensityUnits.gramPerCubicCentimeter,
    ),

    // Крутящий момент
    ConverterConfig(
      id: 'torque',
      titleKey: 'Конвертер крутящего момента',
      quantity: Quantity.torque,
      defaultFrom: TorqueUnits.newtonMeter,
      defaultTo: TorqueUnits.footPound,
    ),

    // Момент
    ConverterConfig(
      id: 'moment',
      titleKey: 'Конвертер момента',
      quantity: Quantity.moment,
      defaultFrom: MomentUnits.newtonMeter,
      defaultTo: MomentUnits.footPound,
    ),

    // Механическая мощность
    ConverterConfig(
      id: 'mechanicalPower',
      titleKey: 'Конвертер механической мощности',
      quantity: Quantity.mechanicalPower,
      defaultFrom: PowerUnits.kilowatt,
      defaultTo: PowerUnits.horsepower,
    ),

    // Электрический ток
    ConverterConfig(
      id: 'electricalCurrent',
      titleKey: 'Конвертер электрического тока',
      quantity: Quantity.electricalCurrent,
      defaultFrom: ElectricalCurrentUnits.ampere,
      defaultTo: ElectricalCurrentUnits.milliampere,
    ),

    // Электрическое напряжение
    ConverterConfig(
      id: 'electricalVoltage',
      titleKey: 'Конвертер электрического напряжения',
      quantity: Quantity.electricalVoltage,
      defaultFrom: ElectricalVoltageUnits.volt,
      defaultTo: ElectricalVoltageUnits.kilovolt,
    ),

    // Электрическая мощность
    ConverterConfig(
      id: 'electricalPower',
      titleKey: 'Конвертер электрической мощности',
      quantity: Quantity.electricalPower,
      defaultFrom: ElectricalPowerUnits.kilowatt,
      defaultTo: ElectricalPowerUnits.megawatt,
    ),

    // Вес жидкостей
    ConverterConfig(
      id: 'weightOfLiquids',
      titleKey: 'Конвертер веса жидкостей',
      quantity: Quantity.weightOfLiquids,
      defaultFrom: WeightOfLiquidsUnits.kilogramPerLiter,
      defaultTo: WeightOfLiquidsUnits.poundPerGallon,
    ),

    // Жидкость (объем жидкостей)
    ConverterConfig(
      id: 'fluid',
      titleKey: 'Конвертер жидкости',
      quantity: Quantity.volume,
      defaultFrom: VolumeUnits.liter,
      defaultTo: VolumeUnits.gallon,
    ),
  ];

  /// Найти конвертер по ID
  static ConverterConfig? findById(String id) {
    try {
      return all.firstWhere((config) => config.id == id);
    } catch (e) {
      return null;
    }
  }
}
