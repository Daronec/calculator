import 'temperature_unit.dart';
import 'unit.dart';

/// {@template unit_value.class}
/// Значение с единицей измерения.
/// 
/// Инкапсулирует числовое значение и его единицу измерения.
/// Предоставляет удобные методы для конвертации между единицами.
/// {@endtemplate}
class UnitValue {
  /// Числовое значение
  final double value;

  /// Единица измерения
  final Unit unit;

  /// {@macro unit_value.class}
  const UnitValue(this.value, this.unit);

  /// Значение в базовой единице
  double get inBase {
    final tempUnit = unit;
    if (tempUnit is TemperatureUnit) {
      // Для температуры базовая единица - Кельвин
      return tempUnit.convertToKelvin(value);
    }
    return unit.convertToBase(value);
  }

  /// Конвертирует значение в другую единицу
  /// 
  /// Выбрасывает [ArgumentError], если единицы относятся к разным физическим величинам.
  UnitValue to(Unit target) {
    if (unit.quantity != target.quantity) {
      throw ArgumentError(
        'Нельзя конвертировать между разными физическими величинами: '
        '${unit.quantity} -> ${target.quantity}',
      );
    }

    // Специальная обработка для температуры
    final fromTemp = unit;
    final toTemp = target;
    if (fromTemp is TemperatureUnit && toTemp is TemperatureUnit) {
      final kelvin = fromTemp.convertToKelvin(value);
      final convertedValue = toTemp.convertFromKelvin(kelvin);
      return UnitValue(convertedValue, target);
    }

    // Обычная конвертация через базовую единицу
    final baseValue = inBase;
    final convertedValue = target.convertFromBase(baseValue);
    return UnitValue(convertedValue, target);
  }

  @override
  String toString() => '$value ${unit.symbol}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnitValue &&
          runtimeType == other.runtimeType &&
          value == other.value &&
          unit.id == other.unit.id;

  @override
  int get hashCode => value.hashCode ^ unit.id.hashCode;
}

