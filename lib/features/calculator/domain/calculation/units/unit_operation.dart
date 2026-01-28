import 'package:calc/core/units/unit.dart';
import 'package:calc/core/units/temperature_unit.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_transform.dart';

/// {@template unit_operation.class}
/// Операция преобразования единиц измерения.
///
/// Представляет одну конверсию из одной единицы в другую.
/// Не является частью математического выражения - это слой над числом.
///
/// Поддерживает как линейные преобразования (длина, давление),
/// так и аффинные преобразования (температура с offset).
/// {@endtemplate}
class UnitOperation {
  /// Единица измерения "откуда"
  final Unit from;

  /// Единица измерения "куда"
  final Unit to;

  /// {@macro unit_operation.class}
  const UnitOperation({
    required this.from,
    required this.to,
  });

  /// Получить преобразование для единицы измерения.
  ///
  /// Для обычных единиц использует [LinearUnit],
  /// для температур - [AffineUnit] через [TemperatureUnit].
  UnitTransform _getTransform(Unit unit) {
    if (unit is TemperatureUnit) {
      // Для температур используем аффинное преобразование
      return AffineUnit(
        a: 1.0, // Температура всегда масштабируется 1:1 относительно Кельвина
        b: 0.0, // Offset обрабатывается через TemperatureUnit
      );
    } else {
      // Для обычных единиц используем линейное преобразование
      return LinearUnit(unit.toBase);
    }
  }

  /// Применить конверсию к значению.
  ///
  /// [valueInFrom] - значение в единицах [from].
  /// Возвращает значение в единицах [to].
  ///
  /// Выбрасывает [ArgumentError], если единицы относятся к разным физическим величинам.
  double apply(double valueInFrom) {
    if (from.quantity != to.quantity) {
      throw ArgumentError(
        'Нельзя конвертировать между разными физическими величинами: '
        '${from.quantity} -> ${to.quantity}',
      );
    }

    // Получаем преобразования для обеих единиц
    final fromTransform = _getTransform(from);
    final toTransform = _getTransform(to);

    // Для температур используем специальную логику
    if (from is TemperatureUnit && to is TemperatureUnit) {
      final fromTemp = from as TemperatureUnit;
      final toTemp = to as TemperatureUnit;
      // Конвертируем через Кельвин
      final kelvin = fromTemp.convertToKelvin(valueInFrom);
      return toTemp.convertFromKelvin(kelvin);
    }

    // Для обычных единиц используем стандартную логику
    final baseValue = fromTransform.toBase(valueInFrom);
    return toTransform.fromBase(baseValue);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnitOperation &&
          runtimeType == other.runtimeType &&
          from.id == other.from.id &&
          to.id == other.to.id;

  @override
  int get hashCode => from.id.hashCode ^ to.id.hashCode;

  @override
  String toString() => '${from.symbol} → ${to.symbol}';
}

