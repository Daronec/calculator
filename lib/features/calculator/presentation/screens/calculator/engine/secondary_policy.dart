import 'package:calc/features/calculator/domain/calculation/input/input_mode.dart';
import 'package:calc/features/calculator/domain/entities/calc_button_kind.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/button_routing_context.dart';

/// {@template secondary_policy.class}
/// Политика разрешения вторичных функций кнопок.
///
/// Это жёсткий замок для secondary функций.
/// Secondary НЕ может пройти без разрешения.
///
/// ❗ КРИТИЧЕСКИ ВАЖНО:
/// Даже если у кнопки есть secondary, она НЕ активна,
/// пока это не разрешено политикой.
/// {@endtemplate}
class SecondaryPolicy {
  const SecondaryPolicy();

  /// Разрешить ли использование вторичной функции
  /// 
  /// Возвращает true только если:
  /// - isSecondary=true
  /// - И политика разрешает secondary для данного режима и типа кнопки
  /// 
  /// Правила:
  /// 1. Conv mode → разрешены только unit в secondary
  /// 2. Long-press → разрешены operator/unary/service/memory/special (но НЕ digit+unit)
  /// 3. Остальные случаи → запрещены
  bool allow(ButtonRoutingContext ctx) {
    // Если secondary не запрошен, не разрешаем
    if (!ctx.isSecondary) {
      return false;
    }

    // Если у кнопки нет secondaryKind, не разрешаем
    if (ctx.button.secondaryKind == null) {
      return false;
    }

    final mainKind = ctx.button.mainKind;
    final secondaryKind = ctx.button.secondaryKind!;

    // Правило 1: Conv mode → разрешены только unit в secondary
    if (ctx.inputMode == InputMode.unitConversion) {
      return secondaryKind == CalcButtonKind.unit;
    }

    // Правило 2: Long-press → разрешены operator/unary/service/memory/special
    // НО НЕ digit+unit (для digit+unit только Conv mode)
    if (ctx.isLongPress) {
      // Digit + Unit → запрещены даже по long-press (только Conv mode)
      if (mainKind == CalcButtonKind.digit &&
          secondaryKind == CalcButtonKind.unit) {
        return false;
      }

      // Operator/Unary/Service/Memory/Special → разрешены по long-press
      if (mainKind == CalcButtonKind.operator ||
          mainKind == CalcButtonKind.unaryFunction ||
          mainKind == CalcButtonKind.service ||
          mainKind == CalcButtonKind.memory ||
          mainKind == CalcButtonKind.specialFunction) {
        return true;
      }

      // Digit + Service → разрешены по long-press
      if (mainKind == CalcButtonKind.digit &&
          secondaryKind == CalcButtonKind.service) {
        return true;
      }
    }

    // Остальные случаи → запрещаем
    return false;
  }
}
