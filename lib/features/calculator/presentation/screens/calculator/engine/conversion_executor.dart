import 'package:calc/features/calculator/presentation/screens/calculator/engine/conversion_state.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/temperature_converter.dart';
import 'package:calc/core/units/temperature_unit.dart';

/// {@template conversion_executor.class}
/// Выполнение конвертации единиц измерения.
///
/// Отдельный слой для выполнения конвертации, не смешивается с calculate().
/// 
/// ❗ ПРАВИЛО: Conversion не использует calculate().
/// {@endtemplate}
class ConversionExecutor {
  /// Выполнить конвертацию на основе состояния
  /// 
  /// Возвращает результат конвертации.
  /// 
  /// ❗ ТРЕБОВАНИЕ: state.isReady должно быть true.
  static double execute(ConversionState state) {
    if (!state.isReady) {
      throw StateError(
        'ConversionState не готово для выполнения конвертации: $state',
      );
    }

    final from = state.sourceUnit!;
    final to = state.targetUnit!;
    final value = state.sourceValue!;

    // Специальная обработка для температуры (offset, не multiplier)
    if (from is TemperatureUnit && to is TemperatureUnit) {
      return TemperatureConverter.convert(value, from, to);
    }

    // Обычная scale-конвертация через базовую единицу
    // Конвертируем в базовую единицу
    final baseValue = from.convertToBase(value);
    
    // Конвертируем из базовой единицы в целевую
    return to.convertFromBase(baseValue);
  }
}
