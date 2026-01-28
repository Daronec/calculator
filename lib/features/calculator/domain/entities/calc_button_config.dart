import 'calc_button_kind.dart';
import 'properties_button_entity.dart';
import 'package:flutter/material.dart';

/// {@template calc_button_config.class}
/// Конфигурация кнопки калькулятора.
///
/// Содержит полное описание кнопки:
/// - текст (основной и вторичный)
/// - типы действий (основной и вторичный)
/// - стиль
/// - правила маршрутизации
///
/// Это **единственный источник правды** для всех кнопок калькулятора.
/// {@endtemplate}
class CalcButtonConfig {
  /// Основной текст кнопки
  final String mainText;

  /// Вторичный текст кнопки (если есть)
  final String secondText;

  /// Тип основной функции кнопки
  final CalcButtonKind mainKind;

  /// Тип вторичной функции кнопки (если есть)
  final CalcButtonKind? secondaryKind;

  /// Стиль кнопки
  final StyleCalculatorButtonEntity style;

  /// {@macro calc_button_config.class}
  const CalcButtonConfig({
    required this.mainText,
    required this.secondText,
    required this.mainKind,
    this.secondaryKind,
    required this.style,
  });

  /// Преобразовать в PropertiesButtonEntity для UI
  PropertiesButtonEntity toEntity() {
    return PropertiesButtonEntity(
      mainText: mainText,
      secondText: secondText,
      style: style,
      mainKind: mainKind,
      secondaryKind: secondaryKind,
    );
  }
}

/// {@template calc_buttons_table.class}
/// Полная таблица всех кнопок калькулятора.
///
/// Это **единственный источник правды** для определения:
/// - какие кнопки есть в калькуляторе
/// - какой тип у каждой кнопки
/// - как маршрутизировать нажатия
///
/// Используется для:
/// - генерации UI
/// - тестирования
/// - документации
/// {@endtemplate}
class CalcButtonsTable {
  /// Стиль кнопки по умолчанию
  static final StyleCalculatorButtonEntity defaultStyle = StyleCalculatorButtonEntity(
    backgroundColor: Colors.green,
    colorMainText: Colors.white,
    colorSecondText: Colors.black,
    mainFontSize: 24,
    secondFontSize: 9,
  );

  /// Полная таблица всех кнопок калькулятора
  static final List<CalcButtonConfig> all = [
    // === СПЕЦИАЛЬНЫЕ ФУНКЦИИ ===
    CalcButtonConfig(
      mainText: 'Angle',
      secondText: 'T.O. / ARC',
      mainKind: CalcButtonKind.specialFunction, // Angle - специальная функция (FSM)
      secondaryKind: CalcButtonKind.specialFunction, // T.O. / ARC - специальная функция
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Offset',
      secondText: 'Welder`s Gap',
      mainKind: CalcButtonKind.specialFunction,
      secondaryKind: CalcButtonKind.specialFunction, // Welder`s Gap - специальная функция
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Run',
      secondText: 'Cut',
      mainKind: CalcButtonKind.specialFunction, // Run - специальная функция (FSM)
      secondaryKind: CalcButtonKind.specialFunction, // Cut - специальная функция
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Travel',
      secondText: 'Roll',
      mainKind: CalcButtonKind.specialFunction,
      secondaryKind: CalcButtonKind.specialFunction, // Roll - специальная функция
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Pipe Mat`l',
      secondText: 'Elbow Type',
      mainKind: CalcButtonKind.specialFunction,
      secondaryKind: CalcButtonKind.specialFunction, // Elbow Type - специальная функция
                  style: defaultStyle,
    ),

    // === МАТЕМАТИЧЕСКИЕ ФУНКЦИИ ===
    CalcButtonConfig(
      mainText: 'xʸ',
      secondText: 'x^(1/ʸ)',
      mainKind: CalcButtonKind.specialFunction,
      secondaryKind: CalcButtonKind.specialFunction,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Sine',
      secondText: 'ArcSine',
      mainKind: CalcButtonKind.specialFunction,
      secondaryKind: CalcButtonKind.specialFunction,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Cos',
      secondText: 'ArcCos',
      mainKind: CalcButtonKind.specialFunction,
      secondaryKind: CalcButtonKind.specialFunction,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Tan',
      secondText: 'ArcTan',
      mainKind: CalcButtonKind.specialFunction,
      secondaryKind: CalcButtonKind.specialFunction,
                  style: defaultStyle,
    ),

    // === ПАРАМЕТРЫ ТРУБ ===
    CalcButtonConfig(
      mainText: 'Pipe Size',
      secondText: 'Pipe Type',
      mainKind: CalcButtonKind.specialFunction, // 🔥 Pipe Size - специальная функция (FSM)
      secondaryKind: CalcButtonKind.specialFunction, // Pipe Type - специальная функция
                  style: defaultStyle,
    ),

    // === СКОБКИ И ФУНКЦИИ ===
    CalcButtonConfig(
      mainText: '(',
      secondText: 'Flow',
      mainKind: CalcButtonKind.operator, // 🔥 КРИТИЧЕСКИ ВАЖНО: Скобка - часть выражения, не service
      secondaryKind: CalcButtonKind.specialFunction, // Flow - специальная функция
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: ')',
      secondText: 'Velocity',
      mainKind: CalcButtonKind.operator, // 🔥 КРИТИЧЕСКИ ВАЖНО: Скобка - часть выражения, не service
      secondaryKind: CalcButtonKind.specialFunction, // Velocity - специальная функция
                  style: defaultStyle,
    ),

    // === ГЕОМЕТРИЯ И ДАВЛЕНИЕ ===
    CalcButtonConfig(
      mainText: 'Circle',
      secondText: 'Pressure',
      mainKind: CalcButtonKind.specialFunction,
      secondaryKind: CalcButtonKind.specialFunction, // Pressure - специальная функция
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'x²',
      secondText: 'Force',
      mainKind: CalcButtonKind.unaryFunction, // x² - унарная функция
      secondaryKind: CalcButtonKind.specialFunction, // Force - специальная функция
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: '√',
      secondText: 'Area',
      mainKind: CalcButtonKind.unaryFunction, // √ - унарная функция
      secondaryKind: CalcButtonKind.specialFunction, // Area - специальная функция
                  style: defaultStyle,
    ),

    // === ЕДИНИЦЫ ИЗМЕРЕНИЯ ===
    CalcButtonConfig(
      mainText: 'mm',
      secondText: 'm',
      mainKind: CalcButtonKind.unit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Feet',
      secondText: ' ',
      mainKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Inch',
      secondText: ' ',
      mainKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),

    // === ОПЕРАТОРЫ И ОЧИСТКА ===
    CalcButtonConfig(
      mainText: '/',
      secondText: 'kg',
      mainKind: CalcButtonKind.operator, // / - это бинарный оператор
      secondaryKind: CalcButtonKind.unit, // kg - единица измерения
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: 'Clear',
      secondText: '%',
      mainKind: CalcButtonKind.service, // Clear - сервисная операция (очистка ввода)
      secondaryKind: CalcButtonKind.unaryFunction, // % - унарная функция
                  style: defaultStyle,
    ),
    // === УНАРНАЯ ФУНКЦИЯ % ===
    // Примечание: % может быть отдельной кнопкой или вторичной функцией Clear
    // В Pipe Trades Pro % обычно вторичная функция Clear

    // === РЕЖИМ КОНВЕРТАЦИИ ===
    CalcButtonConfig(
      mainText: 'Conv',
      secondText: ' ',
      mainKind: CalcButtonKind.service,
                  style: defaultStyle,
    ),

    // === ЦИФРЫ С ЕДИНИЦАМИ ===
    CalcButtonConfig(
      mainText: '7',
      secondText: 'lbs',
      mainKind: CalcButtonKind.digit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: '8',
      secondText: 'gallons',
      mainKind: CalcButtonKind.digit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: '9',
      secondText: 'liters',
      mainKind: CalcButtonKind.digit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),

    // === КРИТИЧЕСКИ ВАЖНО: ОПЕРАТОР ДЕЛЕНИЯ ===
    CalcButtonConfig(
      mainText: '÷',
      secondText: '1/x',
      mainKind: CalcButtonKind.operator, // ÷ - ВСЕГДА бинарный оператор
      secondaryKind: CalcButtonKind.unaryFunction, // 1/x - унарная функция
                  style: defaultStyle,
    ),

    // === ПАМЯТЬ И НАСТРОЙКИ ===
    CalcButtonConfig(
      mainText: 'Store',
      secondText: 'Prefs',
      mainKind: CalcButtonKind.memory, // Store - операция памяти
      secondaryKind: CalcButtonKind.service, // Prefs - сервисная операция
                  style: defaultStyle,
    ),

    // === ЦИФРЫ С ЕДИНИЦАМИ (продолжение) ===
    CalcButtonConfig(
      mainText: '4',
      secondText: 'cfm',
      mainKind: CalcButtonKind.digit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: '5',
      secondText: 'cfs',
      mainKind: CalcButtonKind.digit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: '6',
      secondText: '°F',
      mainKind: CalcButtonKind.digit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),

    // === КРИТИЧЕСКИ ВАЖНО: ОПЕРАТОР УМНОЖЕНИЯ ===
    CalcButtonConfig(
      mainText: '×',
      secondText: 'Clear All',
      mainKind: CalcButtonKind.operator, // × - ВСЕГДА бинарный оператор
      secondaryKind: CalcButtonKind.service, // Clear All - сервисная операция
                  style: defaultStyle,
    ),

    // === ПАМЯТЬ ===
    CalcButtonConfig(
      mainText: 'Rcl',
      secondText: 'MC',
      mainKind: CalcButtonKind.memory, // Rcl (MR) - операция памяти
      secondaryKind: CalcButtonKind.memory, // MC - операция памяти
                  style: defaultStyle,
    ),

    // === ЦИФРЫ С ЕДИНИЦАМИ (продолжение) ===
    CalcButtonConfig(
      mainText: '1',
      secondText: 'gpm',
      mainKind: CalcButtonKind.digit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: '2',
      secondText: 'l/s',
      mainKind: CalcButtonKind.digit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),
    CalcButtonConfig(
      mainText: '3',
      secondText: '°C',
      mainKind: CalcButtonKind.digit,
      secondaryKind: CalcButtonKind.unit,
                  style: defaultStyle,
    ),

    // === КРИТИЧЕСКИ ВАЖНО: ОПЕРАТОР ВЫЧИТАНИЯ ===
    CalcButtonConfig(
      mainText: '-',
      secondText: '+/-',
      mainKind: CalcButtonKind.operator, // - - ВСЕГДА бинарный оператор
      secondaryKind: CalcButtonKind.unaryFunction, // +/- - унарная функция
                  style: defaultStyle,
    ),

    // === ПАМЯТЬ ===
    CalcButtonConfig(
      mainText: 'M+',
      secondText: 'M-',
      mainKind: CalcButtonKind.memory, // M+ - операция памяти
      secondaryKind: CalcButtonKind.memory, // M- - операция памяти
                  style: defaultStyle,
    ),

    // === ЦИФРА 0 ===
    CalcButtonConfig(
      mainText: '0',
      secondText: 'Cost',
      mainKind: CalcButtonKind.digit, // 0 - цифра
      secondaryKind: CalcButtonKind.specialFunction, // Cost - специальная функция (FSM)
                  style: defaultStyle,
    ),

    // === ДЕСЯТИЧНАЯ ТОЧКА ===
    CalcButtonConfig(
      mainText: '.',
      secondText: 'dms←→deg',
      mainKind: CalcButtonKind.digit, // . - десятичная точка (digit)
      secondaryKind: CalcButtonKind.specialFunction, // dms←→deg - специальная функция
                  style: defaultStyle,
    ),

    // === РАВНО ===
    CalcButtonConfig(
      mainText: '=',
      secondText: 'Tape',
      mainKind: CalcButtonKind.equals, // 🔥 КРИТИЧЕСКИ ВАЖНО: = должен быть equals, не service
      secondaryKind: CalcButtonKind.service, // Tape - сервисная операция
                  style: defaultStyle,
    ),

    // === КРИТИЧЕСКИ ВАЖНО: ОПЕРАТОР СЛОЖЕНИЯ ===
    CalcButtonConfig(
      mainText: '+',
      secondText: 'π',
      mainKind: CalcButtonKind.operator, // + - ВСЕГДА бинарный оператор
      secondaryKind: CalcButtonKind.constant, // π - константа
                  style: defaultStyle,
    ),
  ];

  /// Получить конфигурацию кнопки по индексу
  static CalcButtonConfig? at(int index) {
    if (index < 0 || index >= all.length) return null;
    return all[index];
  }

  /// Найти конфигурацию кнопки по основному тексту
  static CalcButtonConfig? findByMainText(String mainText) {
    try {
      return all.firstWhere((config) => config.mainText == mainText);
    } catch (e) {
      return null;
    }
  }

  /// Получить все кнопки определенного типа
  static List<CalcButtonConfig> byKind(CalcButtonKind kind) {
    return all.where((config) => config.mainKind == kind).toList();
  }

  /// Преобразовать все конфигурации в PropertiesButtonEntity для UI
  static List<PropertiesButtonEntity> toEntities() {
    return all.map((config) => config.toEntity()).toList();
  }

  /// Преобразовать в Map для обратной совместимости с app_consts.dart
  static Map<int, PropertiesButtonEntity> toMap() {
    final map = <int, PropertiesButtonEntity>{};
    for (int i = 0; i < all.length; i++) {
      map[i] = all[i].toEntity();
    }
    return map;
  }

  /// Получить количество кнопок
  static int get length => all.length;
}

