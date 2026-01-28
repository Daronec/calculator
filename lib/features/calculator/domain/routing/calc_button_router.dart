import '../calculation/units/button_unit_mapper.dart';
import '../calculation/input/input_mode.dart';
import '../entities/calc_button_config.dart';
import '../entities/calc_button_kind.dart';
import '../entities/properties_button_entity.dart';
import 'package:calc/core/units/unit.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/button_routing_context.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/secondary_policy.dart';
import 'package:flutter/foundation.dart';

/// {@template calc_button_router.class}
/// Единый роутер для обработки нажатий кнопок калькулятора.
///
/// Это **единственное место**, где решается «что происходит при нажатии».
/// Использует типы кнопок из [CalcButtonConfig], а не текст кнопки.
///
/// **ЗОЛОТОЕ ПРАВИЛО:** Тип кнопки решает всё, текст кнопки — ничего.
///
/// ❗ КРИТИЧЕСКИ ВАЖНО:
/// WM больше не знает, что такое secondaryKind и когда его можно использовать.
/// Все решения принимаются здесь через SecondaryPolicy.
/// {@endtemplate}
class CalcButtonRouter {
  /// Политика разрешения вторичных функций
  static const SecondaryPolicy _secondaryPolicy = SecondaryPolicy();

  /// Обработать нажатие кнопки калькулятора (legacy метод для совместимости).
  ///
  /// [button] - конфигурация кнопки (CalcButtonConfig или PropertiesButtonEntity)
  /// [isSecondary] - нажата ли вторичная функция (например, через Conv)
  /// [controller] - контроллер калькулятора для выполнения действий
  ///
  /// ⚠️ DEPRECATED: Используйте routeWithContext() вместо этого метода.
  @Deprecated('Используйте routeWithContext()')
  static Future<void> route(
    dynamic button, {
    required bool isSecondary,
    required CalcButtonController controller,
  }) async {
    // Преобразуем PropertiesButtonEntity в CalcButtonConfig если нужно
    CalcButtonConfig config;
    if (button is PropertiesButtonEntity) {
      // Ищем конфигурацию по основному тексту
      final found = CalcButtonsTable.findByMainText(button.mainText);
      if (found == null) {
        // Если не найдено, создаём временную конфигурацию из entity
        // Используем типы из entity, если они заданы
        config = CalcButtonConfig(
          mainText: button.mainText,
          secondText: button.secondText,
          mainKind: button.mainKind ?? CalcButtonKind.service,
          secondaryKind: button.secondaryKind,
          style: button.style,
        );
      } else {
        config = found;
      }
    } else if (button is CalcButtonConfig) {
      config = button;
    } else {
      return Future.value();
    }
    // Определяем тип кнопки в зависимости от того, какая функция нажата
    final kind = isSecondary ? config.secondaryKind : config.mainKind;

    debugPrint(
      'CalcButtonRouter.route: mainText="${config.mainText}", secondText="${config.secondText}", '
      'isSecondary=$isSecondary, mainKind=${config.mainKind}, secondaryKind=${config.secondaryKind}, '
      'kind=$kind',
    );

    // Если тип не определён, ничего не делаем
    if (kind == null) {
      return;
    }

    // Роутинг по типу кнопки
    switch (kind) {
      case CalcButtonKind.digit:
        final text = isSecondary ? config.secondText : config.mainText;
        controller.handleDigit(text);
        break;

      case CalcButtonKind.operator:
        final text = isSecondary ? config.secondText : config.mainText;
        debugPrint('CalcButtonRouter: вызываем handleOperator с text="$text"');
        controller.handleOperator(text);
        break;

      case CalcButtonKind.unaryFunction:
        final text = isSecondary ? config.secondText : config.mainText;
        debugPrint(
          'CalcButtonRouter: вызываем handleUnaryFunction с text="$text"',
        );
        controller.handleUnaryFunction(text);
        break;

      case CalcButtonKind.constant:
        final text = isSecondary ? config.secondText : config.mainText;
        controller.handleConstant(text);
        break;

      case CalcButtonKind.equals:
        controller.calculateFromRouter();
        break;

      case CalcButtonKind.clear:
        final text = isSecondary ? config.secondText : config.mainText;
        controller.handleClear(text);
        break;

      case CalcButtonKind.memory:
        final text = isSecondary ? config.secondText : config.mainText;
        controller.handleMemory(text);
        break;

      case CalcButtonKind.service:
        final text = isSecondary ? config.secondText : config.mainText;
        await controller.handleService(text);
        break;

      case CalcButtonKind.unit:
        // В режиме Conv используем secondText, иначе mainText
        final text = isSecondary ? config.secondText : config.mainText;
        // Получаем Unit объект из текста кнопки
        final unit = ButtonUnitMapper.getUnitByText(text);
        if (unit != null) {
          controller.handleUnit(unit);
        }
        break;

      case CalcButtonKind.specialFunction:
        final text = isSecondary ? config.secondText : config.mainText;
        controller.handleSpecialFunction(text);
        break;
    }
  }

  /// Обработать нажатие кнопки через ButtonRoutingContext.
  ///
  /// Это новый метод, который использует SecondaryPolicy для принятия решений.
  ///
  /// [ctx] - контекст маршрутизации с кнопкой, режимом ввода и secondary статусом
  /// [controller] - контроллер калькулятора для выполнения действий
  static Future<void> routeWithContext(
    ButtonRoutingContext ctx,
    CalcButtonController controller,
  ) async {
    // 🔥 КРИТИЧЕСКИ ВАЖНО: В Conv-режиме unit-кнопки должны активироваться
    // даже если isSecondary=false, потому что в Conv unit - это primary действие
    final isConvMode = ctx.inputMode == InputMode.unitConversion;
    final isUnitInConv =
        isConvMode &&
        ctx.button.secondaryKind == CalcButtonKind.unit &&
        ctx.button.secondText.isNotEmpty;

    // Проверяем, разрешена ли secondary функция через SecondaryPolicy
    final isSecondaryAllowed =
        (ctx.isSecondary && _secondaryPolicy.allow(ctx)) || isUnitInConv;

    // Определяем, какой kind использовать (main или secondary)
    final kind = isSecondaryAllowed && ctx.button.secondaryKind != null
        ? ctx.button.secondaryKind!
        : ctx.button.mainKind;

    // Определяем, какой текст использовать
    final text = isSecondaryAllowed && ctx.button.secondText.isNotEmpty
        ? ctx.button.secondText
        : ctx.button.mainText;

    debugPrint(
      'CalcButtonRouter.routeWithContext: '
      'mainText="${ctx.button.mainText}", secondText="${ctx.button.secondText}", '
      'inputMode=${ctx.inputMode}, isSecondary=${ctx.isSecondary}, '
      'isSecondaryAllowed=$isSecondaryAllowed, kind=$kind, text="$text"',
    );

    // Если тип не определён, ничего не делаем
    if (kind == null) {
      return;
    }

    // Роутинг по типу кнопки
    switch (kind) {
      case CalcButtonKind.digit:
        controller.handleDigit(text);
        break;

      case CalcButtonKind.operator:
        debugPrint('CalcButtonRouter: вызываем handleOperator с text="$text"');
        controller.handleOperator(text);
        break;

      case CalcButtonKind.unaryFunction:
        debugPrint(
          'CalcButtonRouter: вызываем handleUnaryFunction с text="$text"',
        );
        controller.handleUnaryFunction(text);
        break;

      case CalcButtonKind.constant:
        controller.handleConstant(text);
        break;

      case CalcButtonKind.equals:
        controller.calculateFromRouter();
        break;

      case CalcButtonKind.clear:
        controller.handleClear(text);
        break;

      case CalcButtonKind.memory:
        controller.handleMemory(text);
        break;

      case CalcButtonKind.service:
        await controller.handleService(text);
        break;

      case CalcButtonKind.unit:
        // Получаем Unit объект из текста кнопки
        final unit = ButtonUnitMapper.getUnitByText(text);
        if (unit != null) {
          controller.handleUnit(unit);
        }
        break;

      case CalcButtonKind.specialFunction:
        controller.handleSpecialFunction(text);
        break;
    }
  }
}

/// {@template calc_button_controller.class}
/// Контроллер для обработки действий калькулятора.
///
/// Определяет интерфейс для всех действий, которые может выполнить калькулятор.
/// Реализуется в [CalculatorWM] или другом контроллере.
/// {@endtemplate}
abstract class CalcButtonController {
  /// Обработать нажатие цифры
  void handleDigit(String digit);

  /// Обработать нажатие бинарного оператора (+, -, ×, ÷)
  void handleOperator(String operator);

  /// Обработать нажатие унарной функции (1/x, √, %, +/-)
  void handleUnaryFunction(String function);

  /// Обработать нажатие константы (π, e)
  void handleConstant(String constant);

  /// Обработать нажатие кнопки очистки (C, AC, ⌫)
  void handleClear(String command);

  /// Обработать нажатие кнопки памяти (MC, MR, M+, M-)
  void handleMemory(String command);

  /// Обработать нажатие сервисной кнопки (Tape, Settings, Conv)
  Future<void> handleService(String command);

  /// Обработать нажатие единицы измерения
  void handleUnit(Unit unit);

  /// Обработать нажатие специальной функции (sin, cos, log)
  void handleSpecialFunction(String function);

  /// Выполнить вычисление (=)
  ///
  /// Note: This method is void, but implementations may call async methods internally.
  void calculateFromRouter();
}
