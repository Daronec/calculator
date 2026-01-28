import 'package:flutter/material.dart';

/// {@template calculator_button.class}
/// Кнопка калькулятора с настраиваемым стилем.
/// {@endtemplate}
class CalculatorButton extends StatelessWidget {
  /// Текст кнопки.
  final String mainText;

  /// текст вспомогательной функции.
  final String secondText;

  /// Цвет фона кнопки.
  final Color backgroundColor;

  /// Цвет текста кнопки.
  final Color textColor;

  /// Размер шрифта основной функции.
  final double mainFontSize;

  /// Размер шрифта вспомогательной функции.
  final double secondFontSize;

  /// Обработчик нажатия.
  final VoidCallback? onPressed;

  /// Обработчик длительного нажатия.
  final VoidCallback? onLongPress;

  /// Гибкость кнопки (для кнопки 0).
  final int flex;

  /// Режим конвертации активен.
  final bool isConvActive;

  /// Подсветить вторичный текст (легкий акцент в Conv mode).
  final bool highlightSecondary;

  /// Кнопка отключена (цифры в Conv mode).
  final bool isDisabled;

  /// {@macro calculator_button.class}
  const CalculatorButton({
    super.key,
    required this.mainText,
    required this.secondText,
    required this.backgroundColor,
    this.textColor = Colors.white,
    required this.mainFontSize,
    required this.secondFontSize,
    this.onPressed,
    this.onLongPress,
    this.flex = 1,
    this.isConvActive = false,
    this.highlightSecondary = false,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    // Подсветка кнопки Conv в активном режиме
    final effectiveBackgroundColor = isConvActive && mainText == 'Conv'
        ? Colors.orangeAccent
        : backgroundColor;

    return Opacity(
      opacity: isDisabled ? 0.4 : 1.0,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            secondText,
            style: TextStyle(
              fontSize: secondFontSize,
              color: highlightSecondary ? Colors.orange : Colors.black,
              fontWeight: highlightSecondary ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          InkWell(
            onTap: isDisabled ? null : onPressed,
            onLongPress: isDisabled ? null : onLongPress,
            child: Container(
              height: 36,
              decoration: BoxDecoration(
                color: effectiveBackgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  mainText,
                  style: TextStyle(
                    fontSize: _getAdjustedFontSize(mainFontSize),
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    height: 1,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Получает скорректированный размер шрифта в зависимости от длины текста
  double _getAdjustedFontSize(double fontSize) {
    if (mainText.length == 1) {
      return fontSize;
    } else if (mainText.length == 2) {
      return fontSize * 0.8;
    } else {
      return fontSize * 0.6;
    }
  }
}
