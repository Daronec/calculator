import 'package:flutter/material.dart';
import 'calc_button_kind.dart';

/// Класс для хранения свойств кнопки.
class PropertiesButtonEntity {
  /// Основной текст кнопки.
  final String mainText;

  /// Второстепенный текст над кнопкой.
  final String secondText;

  /// Тип основной функции кнопки.
  final CalcButtonKind? mainKind;

  /// Тип второстепенной функции кнопки (если есть).
  final CalcButtonKind? secondaryKind;

  /// Цвет фона кнопки.
  final StyleCalculatorButtonEntity style;



  /// Конструктор класса PropertiesButton.
  PropertiesButtonEntity({
    required this.mainText,
    required this.secondText,
    required this.style,
    this.mainKind,
    this.secondaryKind,
  });
}

/// Стиль кнопки калькулятор
class StyleCalculatorButtonEntity {
  /// Цвет фона кнопки.
  final Color backgroundColor;

  /// Цвет основного текста кнопки.
  final Color colorMainText;

  /// Цвет второго текста над кнопкой.
  final Color colorSecondText;

  /// Размер основного текста кнопки.
  final double mainFontSize;

  /// Размер второго текста над кнопкой.
  final double secondFontSize;

  /// Конструктор класса StyleCalculatorButtonEntity.
  StyleCalculatorButtonEntity({
    required this.backgroundColor,
    required this.colorMainText,
    required this.colorSecondText,
    required this.mainFontSize,
    required this.secondFontSize,
  });
}