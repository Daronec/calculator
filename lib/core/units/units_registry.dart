import 'quantity.dart';
import 'quantities/density.dart';
import 'quantities/electrical_current.dart';
import 'quantities/electrical_power.dart';
import 'quantities/electrical_voltage.dart';
import 'quantities/flow_rate.dart';
import 'quantities/length.dart';
import 'quantities/moment.dart';
import 'quantities/power.dart';
import 'quantities/pressure.dart';
import 'quantities/temperature.dart';
import 'quantities/torque.dart';
import 'quantities/weight.dart';
import 'quantities/weight_of_liquids.dart';
import 'quantities/area.dart';
import 'quantities/volume.dart';
import 'quantities/dimensionless.dart';
import 'quantities/velocity.dart';
import 'unit.dart';

/// {@template units_registry.class}
/// Реестр единиц измерения по физическим величинам.
/// 
/// Единственный допустимый switch в системе - инфраструктурный.
/// {@endtemplate}
class UnitsRegistry {
  /// Получить все единицы для физической величины
  static List<Unit> forQuantity(Quantity quantity) {
    switch (quantity) {
      case Quantity.length:
        return LengthUnits.all;
      case Quantity.pressure:
        return PressureUnits.all;
      case Quantity.temperature:
        return TemperatureUnits.all;
      case Quantity.weight:
        return WeightUnits.all;
      case Quantity.power:
      case Quantity.mechanicalPower:
        return PowerUnits.all;
      case Quantity.density:
        return DensityUnits.all;
      case Quantity.torque:
        return TorqueUnits.all;
      case Quantity.moment:
        return MomentUnits.all;
      case Quantity.flowRate:
        return FlowRateUnits.all;
      case Quantity.weightOfLiquids:
        return WeightOfLiquidsUnits.all;
      case Quantity.electricalCurrent:
        return ElectricalCurrentUnits.all;
      case Quantity.electricalVoltage:
        return ElectricalVoltageUnits.all;
      case Quantity.electricalPower:
        return ElectricalPowerUnits.all;
      case Quantity.volume:
        return VolumeUnits.all;
      case Quantity.area:
        return AreaUnits.all;
      case Quantity.dimensionless:
        return DimensionlessUnits.all;
      case Quantity.velocity:
        return VelocityUnits.all;
    }
  }
}

