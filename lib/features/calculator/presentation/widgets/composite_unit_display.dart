import 'package:flutter/material.dart';
import 'fraction_display.dart';

/// {@template composite_unit_display.class}
/// CompositeUnitDisplay - виджет для отображения составных единиц с дробями.
/// Поддерживает LaTeX-подобный синтаксис для дробей.
/// {@endtemplate}
class CompositeUnitDisplay extends StatelessWidget {
  /// Значение футов
  final int feetValue;

  /// Значение дюймов
  final double inchValue;

  /// Числитель дроби (опционально)
  final int? fractionNumerator;

  /// Знаменатель дроби (опционально)
  final int? fractionDenominator;

  /// LaTeX-подобная строка дроби (опционально)
  final String? fractionLatex;

  /// Размер шрифта
  final double fontSize;

  /// Цвет текста
  final Color color;

  /// {@macro composite_unit_display.class}
  const CompositeUnitDisplay({
    super.key,
    required this.feetValue,
    required this.inchValue,
    this.fractionNumerator,
    this.fractionDenominator,
    this.fractionLatex,
    this.fontSize = 36.0,
    this.color = Colors.black87,
  });

  /// Создает CompositeUnitDisplay из строки с LaTeX-подобным синтаксисом или простым форматом дробей
  factory CompositeUnitDisplay.fromString(
    String displayString, {
    double fontSize = 36.0,
    Color color = Colors.black87,
  }) {
    
    // Парсим строку вида "6 Feet - 2 Inch 1/2" или "2 Inch 1/2"
    if (displayString.contains(' - ')) {
      // Составные единицы с футами и дюймами
      final parts = displayString.split(' - ');
      if (parts.length == 2) {
        final feetPart = parts[0].trim();
        final inchPart = parts[1].trim();
        
        // Извлекаем значение футов (убираем "Feet" если есть)
        final feetValue = int.tryParse(feetPart.replaceAll(' Feet', '')) ?? 0;

        // Проверяем, есть ли простая дробь в формате "число/число"
        final simpleFractionRegex = RegExp(r'(\d+(?:\.\d+)?)\s*(\d+)/(\d+)');
        final simpleFractionMatch = simpleFractionRegex.firstMatch(inchPart);

        if (simpleFractionMatch != null) {
          final inchValueStr = simpleFractionMatch.group(1)!;
          final inchValue = double.parse(inchValueStr);
          final numerator = int.parse(simpleFractionMatch.group(2)!);
          final denominator = int.parse(simpleFractionMatch.group(3)!);

          return CompositeUnitDisplay(
            feetValue: feetValue,
            inchValue: inchValue,
            fractionNumerator: numerator,
            fractionDenominator: denominator,
            fontSize: fontSize,
            color: color,
          );
        }

        // Проверяем, есть ли числитель дроби без знаменателя в формате "число число/"
        final numeratorOnlyRegex = RegExp(r'(\d+(?:\.\d+)?)\s*(\d+)/');
        final numeratorOnlyMatch = numeratorOnlyRegex.firstMatch(inchPart);

        if (numeratorOnlyMatch != null) {
          final inchValueStr = numeratorOnlyMatch.group(1)!;
          final inchValue = double.parse(inchValueStr);
          final numerator = int.parse(numeratorOnlyMatch.group(2)!);

          return CompositeUnitDisplay(
            feetValue: feetValue,
            inchValue: inchValue,
            fractionNumerator: numerator,
            fractionDenominator: 0,
            fontSize: fontSize,
            color: color,
          );
        }

        // Проверяем, есть ли LaTeX дробь (включая пустые числители/знаменатели)
        final fractionRegex = RegExp(r'(\d+(?:\.\d+)?)\s*\\frac\{(\d*)\}\{(\d*)\}');
        final match = fractionRegex.firstMatch(inchPart);

        if (match != null) {
          final inchValueStr = match.group(1)!;
          final inchValue = double.parse(inchValueStr); // Поддержка дробных чисел
          final numeratorStr = match.group(2)!;
          final denominatorStr = match.group(3)!;
          final numerator = numeratorStr.isNotEmpty
              ? int.parse(numeratorStr)
              : 0;
          final denominator = denominatorStr.isNotEmpty
              ? int.parse(denominatorStr)
              : 0;

          return CompositeUnitDisplay(
            feetValue: feetValue,
            inchValue: inchValue,
            fractionNumerator: numerator,
            fractionDenominator: denominator,
            fontSize: fontSize,
            color: color,
          );
        } else {
          // Обычные дюймы без дроби - извлекаем число из строки с "Inch"
          final inchNumberRegex = RegExp(r'(\d+(?:\.\d+)?)\s*Inch');
          final inchMatch = inchNumberRegex.firstMatch(inchPart);
          final inchValue = inchMatch != null 
              ? double.parse(inchMatch.group(1)!) 
              : (double.tryParse(inchPart) ?? 0.0);
          
          return CompositeUnitDisplay(
            feetValue: feetValue,
            inchValue: inchValue,
            fontSize: fontSize,
            color: color,
          );
        }
      }
    } else {
      // Только дюймы с дробью (без футов)
      // Проверяем простую дробь в формате "число число/число" или "число число/"
      final simpleFractionRegex = RegExp(r'(\d+(?:\.\d+)?)\s*(\d+)/(\d*)');
      final simpleFractionMatch = simpleFractionRegex.firstMatch(displayString);

      if (simpleFractionMatch != null) {
        final inchValueStr = simpleFractionMatch.group(1)!;
        final inchValue = double.parse(inchValueStr);
        final numerator = int.parse(simpleFractionMatch.group(2)!);
        final denominatorStr = simpleFractionMatch.group(3)!;
        final denominator = denominatorStr.isNotEmpty ? int.parse(denominatorStr) : 0;

        return CompositeUnitDisplay(
          feetValue: 0,
          inchValue: inchValue,
          fractionNumerator: numerator,
          fractionDenominator: denominator,
          fontSize: fontSize,
          color: color,
        );
      }

      // Проверяем LaTeX дробь
      final fractionRegex = RegExp(r'(\d+(?:\.\d+)?)\s*\\frac\{(\d*)\}\{(\d*)\}');
      final match = fractionRegex.firstMatch(displayString);

      if (match != null) {
        final inchValueStr = match.group(1)!;
        final inchValue = double.parse(inchValueStr); // Поддержка дробных чисел
        final numeratorStr = match.group(2)!;
        final denominatorStr = match.group(3)!;
        final numerator = numeratorStr.isNotEmpty ? int.parse(numeratorStr) : 0;
        final denominator = denominatorStr.isNotEmpty
            ? int.parse(denominatorStr)
            : 0;

        return CompositeUnitDisplay(
          feetValue: 0,
          // Нет футов
          inchValue: inchValue,
          fractionNumerator: numerator,
          fractionDenominator: denominator,
          fontSize: fontSize,
          color: color,
        );
      } else {
        // Обычные дюймы без дроби (поддержка дробных чисел)
        final inchValue = double.tryParse(displayString) ?? 0.0;
        return CompositeUnitDisplay(
          feetValue: 0, // Нет футов
          inchValue: inchValue,
          fontSize: fontSize,
          color: color,
        );
      }
    }

    // Если не удалось распарсить, возвращаем пустые значения
    return const CompositeUnitDisplay(feetValue: 0, inchValue: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final hasFraction =
        fractionNumerator != null &&
        fractionDenominator != null &&
        (fractionNumerator! > 0 || fractionDenominator! > 0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        /// Первое значение (показываем только если больше 0)
        if (feetValue > 0) ...[
          Text(
            feetValue.toString(),
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          /// Дефис
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              ' - ',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
        /// Второе значение
        Text(
          inchValue % 1 == 0 ? inchValue.toInt().toString() : inchValue.toString(),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        /// Дробь (если есть)
        hasFraction
            ? FractionDisplay(
              numerator: fractionNumerator!,
              denominator: fractionDenominator!,
              fontSize: fontSize * 0.6, // Меньше для дроби
              color: color,
            )
            : SizedBox(
          height: 10,
          width: 36,
        ),
      ],
    );
  }
}
