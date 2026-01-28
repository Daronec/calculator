import 'package:flutter/material.dart';

/// {@template fraction_display.class}
/// FractionDisplay - виджет для отображения дробей в вертикальном формате.
/// Поддерживает LaTeX-подобный синтаксис \frac{numerator}{denominator}
/// {@endtemplate}
class FractionDisplay extends StatelessWidget {
  /// Числитель дроби
  final int numerator;
  
  /// Знаменатель дроби
  final int denominator;
  
  /// Размер шрифта
  final double fontSize;
  
  /// Цвет текста
  final Color color;

  /// {@macro fraction_display.class}
  const FractionDisplay({
    super.key,
    required this.numerator,
    required this.denominator,
    this.fontSize = 24.0,
    this.color = Colors.black87,
  });

  /// Создает FractionDisplay из LaTeX-подобной строки \frac{numerator}{denominator}
  factory FractionDisplay.fromLatex(String latexString, {double fontSize = 24.0, Color color = Colors.black87}) {
    final regex = RegExp(r'\\frac\{(\d+)\}\{(\d+)\}');
    final match = regex.firstMatch(latexString);
    
    if (match != null) {
      final numerator = int.parse(match.group(1)!);
      final denominator = int.parse(match.group(2)!);
      return FractionDisplay(
        numerator: numerator,
        denominator: denominator,
        fontSize: fontSize,
        color: color,
      );
    }
    
    // Если не удалось распарсить, возвращаем дробь 1/1
    return const FractionDisplay(numerator: 1, denominator: 1);
  }

  @override
  Widget build(BuildContext context) {
    // Если знаменатель равен 0, показываем только числитель с "/" (частичная дробь)
    if (denominator == 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            numerator > 0 ? numerator.toString() : '',
            style: TextStyle(
              fontSize: fontSize * 0.7,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            '/',
            style: TextStyle(
              fontSize: fontSize * 0.7,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      );
    }
    
    // Полная дробь
    return SizedBox(
      width: 36,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Числитель
          Text(
            numerator > 0 ? numerator.toString() : '',
            style: TextStyle(
              fontSize: fontSize * 0.7, // Немного меньше для числителя
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          // Горизонтальная черта
          Container(
            width: fontSize * 0.8, // Ширина черты
            height: 2,
            color: color,
          ),
          // Знаменатель
          Text(
            denominator > 0 ? denominator.toString() : '',
            style: TextStyle(
              fontSize: fontSize * 0.7, // Немного меньше для знаменателя
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
