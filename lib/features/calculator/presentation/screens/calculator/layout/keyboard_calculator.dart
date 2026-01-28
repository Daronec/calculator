import 'package:calc/features/calculator/domain/entities/calc_button_kind.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_wm.dart';
import 'package:calc/util/app_consts.dart';
import 'package:flutter/material.dart';

import 'package:calc/features/calculator/presentation/widgets/calculator_button.dart';

/// {@template keyboard_calculator.class}
/// Клавиатура калькулятора, занимающая всё доступное пространство.
/// 
/// Использует Column с Expanded для строк, чтобы клавиатура
/// автоматически заполняла всё свободное место после Display/Context-зоны.
/// {@endtemplate}
class KeyboardCalculator extends StatelessWidget {
  /// {@macro keyboard_calculator.class}
  const KeyboardCalculator({super.key, required this.wm});

  /// WidgetModel калькулятора
  final ICalculatorWM wm;

  /// Количество кнопок в строке
  static const int _buttonsPerRow = AppConsts.countCalculatorButton;

  /// Отступы между кнопками
  static const double _spacing = 5.0;

  /// Отступы вокруг клавиатуры
  static const double _padding = 8.0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: wm.isConversionMode,
      builder: (context, isConvActive, child) {
        // Разбиваем кнопки на строки
        final rows = _buildRows(isConvActive);

        return Padding(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            children: rows,
          ),
        );
      },
    );
  }

  /// Строит строки клавиатуры
  List<Widget> _buildRows(bool isConvActive) {
    final rows = <Widget>[];
    final buttons = AppConsts.propCalcButton;
    final totalButtons = buttons.length;

    // Разбиваем кнопки на строки по _buttonsPerRow
    for (int rowStart = 0; rowStart < totalButtons; rowStart += _buttonsPerRow) {
      final rowEnd = (rowStart + _buttonsPerRow < totalButtons)
          ? rowStart + _buttonsPerRow
          : totalButtons;

      final rowButtons = <Widget>[];
      for (int i = rowStart; i < rowEnd; i++) {
        final propsButton = buttons[i];
        if (propsButton == null) {
          // Если кнопка null, добавляем пустое место
          rowButtons.add(const Expanded(child: SizedBox.shrink()));
          continue;
        }

        // Отключаем цифры в Conv mode (кроме тех, у которых есть secondary unit)
        final isDigitDisabled = isConvActive &&
            propsButton.mainKind == CalcButtonKind.digit &&
            propsButton.secondaryKind == null;

        // Легкий акцент на secondary тексте в Conv mode (опционально)
        final highlightSecondary = isConvActive &&
            propsButton.secondaryKind != null &&
            propsButton.secondaryKind != CalcButtonKind.service;

        rowButtons.add(
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: i < rowEnd - 1 ? _spacing : 0,
              ),
              child: CalculatorButton(
                onPressed: () {
                  wm.handleButtonPress(propsButton);
                },
                onLongPress: () {
                  // Long-press активирует secondary функцию или показывает описание
                  wm.handleButtonLongPress(propsButton);
                },
                mainText: propsButton.mainText,
                secondText: propsButton.secondText,
                backgroundColor: propsButton.style.backgroundColor,
                mainFontSize: propsButton.style.mainFontSize,
                secondFontSize: propsButton.style.secondFontSize,
                isConvActive: isConvActive && propsButton.mainText == 'Conv',
                highlightSecondary: highlightSecondary,
                isDisabled: isDigitDisabled,
              ),
            ),
          ),
        );
      }

      // Если строка неполная, добавляем пустые Expanded для заполнения
      while (rowButtons.length < _buttonsPerRow) {
        rowButtons.add(const Expanded(child: SizedBox.shrink()));
      }

      // Каждая строка занимает равную долю доступной высоты
      rows.add(
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: rowStart + _buttonsPerRow < totalButtons ? _spacing : 0,
            ),
            child: Row(
              children: rowButtons,
            ),
          ),
        ),
      );
    }

    return rows;
  }
}
