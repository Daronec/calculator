import 'package:calc/core/units/unit.dart';
import 'package:calc/core/units/unit_value.dart';
import 'package:flutter/foundation.dart';

/// {@template converter_wm.class}
/// WidgetModel для конвертера единиц измерения.
/// 
/// Управляет состоянием конвертации:
/// - значение для конвертации
/// - единица "от"
/// - единица "к"
/// - результат конвертации
/// 
/// Автоматически пересчитывает результат при изменении любого параметра.
/// {@endtemplate}
class ConverterWM extends ChangeNotifier {
  double _value = 0.0;
  late Unit _from;
  late Unit _to;
  double _result = 0.0;

  /// Значение для конвертации
  double get value => _value;

  /// Единица измерения "от"
  Unit get from => _from;

  /// Единица измерения "к"
  Unit get to => _to;

  /// Результат конвертации
  double get result => _result;

  /// {@macro converter_wm.class}
  ConverterWM({
    required Unit from,
    required Unit to,
  }) {
    _from = from;
    _to = to;
    _recalculate();
  }

  /// Установить значение для конвертации
  void setValue(double v) {
    _value = v;
    _recalculate();
  }

  /// Установить единицу "от"
  void setFrom(Unit unit) {
    if (_from == unit) return;
    _from = unit;
    _recalculate();
  }

  /// Установить единицу "к"
  void setTo(Unit unit) {
    if (_to == unit) return;
    _to = unit;
    _recalculate();
  }

  /// Поменять единицы местами
  void swapUnits() {
    final tmp = _from;
    _from = _to;
    _to = tmp;
    _recalculate();
  }

  /// Пересчитать результат конвертации
  /// 
  /// Использует UnitValue.to() для корректной обработки
  /// offset units (температура).
  void _recalculate() {
    if (_value == 0.0) {
      _result = 0.0;
      notifyListeners();
      return;
    }

    try {
      final unitValue = UnitValue(_value, _from);
      final converted = unitValue.to(_to);
      _result = converted.value;
    } catch (e) {
      // Ошибка конвертации (разные Quantity) - оставляем 0
      debugPrint('ConverterWM: ошибка конвертации: $e');
      _result = 0.0;
    }

    notifyListeners();
  }
}
