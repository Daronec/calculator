import 'package:calc/features/calculator/domain/entities/calc_button_kind.dart';
import 'package:calc/features/calculator/domain/calculation/input/input_mode.dart';
import 'package:calc/features/calculator/domain/entities/properties_button_entity.dart';

/// {@template button_routing_context.class}
/// Контекст для маршрутизации кнопок.
///
/// Это read-only snapshot фактов о кнопке, режиме ввода и secondary статусе.
/// Используется ButtonRouter для принятия решений о маршрутизации.
/// {@endtemplate}
class ButtonRoutingContext {
  /// Кнопка, которая была нажата
  final PropertiesButtonEntity button;

  /// Текущий режим ввода
  final InputMode inputMode;

  /// Используется ли вторичная функция (например, через long-press)
  final bool isSecondary;

  /// Это long-press (явный жест пользователя)
  final bool isLongPress;

  const ButtonRoutingContext({
    required this.button,
    required this.inputMode,
    required this.isSecondary,
    this.isLongPress = false,
  });

  /// Разрешенный тип кнопки (main или secondary)
  /// 
  /// Если isSecondary=true и secondaryKind существует, возвращает secondaryKind.
  /// Иначе возвращает mainKind.
  CalcButtonKind? get resolvedKind {
    if (isSecondary && button.secondaryKind != null) {
      return button.secondaryKind;
    }
    return button.mainKind;
  }

  /// Разрешенный текст кнопки (main или secondary)
  /// 
  /// Если isSecondary=true, возвращает secondText.
  /// Иначе возвращает mainText.
  String get resolvedText {
    if (isSecondary && button.secondText.isNotEmpty) {
      return button.secondText;
    }
    return button.mainText;
  }
}
