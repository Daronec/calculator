import 'package:calc/features/calculator/presentation/screens/calculator/engine/conversion_context.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conversion_state.dart';
import 'package:calc/features/calculator/domain/entities/calc_button_kind.dart';

/// {@template conversion_policy.class}
/// Единое место для обработки конвертации единиц измерения.
///
/// Это чистый decision-layer без побочных эффектов.
/// Все решения о том, как обрабатывать конвертацию, принимаются здесь.
///
/// ❗ ПРАВИЛА:
/// - Unit никогда не пишет в expression
/// - Conv — модальный режим
/// - Unit выбирается ТОЛЬКО в Conv
/// - Conversion не использует calculate()
/// {@endtemplate}
class ConversionPolicy {
  const ConversionPolicy();

  /// Разрешить новое состояние конвертации на основе контекста
  ConversionState resolve(ConversionContext ctx) {
    // Цифра → добавляем к исходному значению
    if (ctx.buttonKind == CalcButtonKind.digit) {
      return _onDigit(ctx);
    }

    // Единица измерения → устанавливаем sourceUnit или targetUnit
    if (ctx.buttonKind == CalcButtonKind.unit) {
      return _onUnit(ctx);
    }

    // Для остальных кнопок состояние не меняется
    return ctx.state;
  }

  // ================= DIGIT =================

  /// Обработка ввода цифры
  ConversionState _onDigit(ConversionContext ctx) {
    final digit = double.tryParse(ctx.mainText);
    if (digit == null) {
      return ctx.state;
    }

    // Получаем текущее значение (или 0, если его нет)
    final current = ctx.state.sourceValue ?? 0.0;

    // Добавляем цифру к значению (умножаем на 10 и прибавляем)
    final newValue = current * 10 + digit;

    return ctx.state.copyWith(sourceValue: newValue);
  }

  // ================= UNIT =================

  /// Обработка выбора единицы измерения
  ConversionState _onUnit(ConversionContext ctx) {
    final unit = ctx.unit;
    if (unit == null) {
      return ctx.state;
    }

    // Первая единица → sourceUnit
    if (ctx.state.sourceUnit == null) {
      return ctx.state.copyWith(sourceUnit: unit);
    }

    // Вторая единица → targetUnit
    // Если targetUnit уже установлен, заменяем его
    return ctx.state.copyWith(targetUnit: unit);
  }
}
