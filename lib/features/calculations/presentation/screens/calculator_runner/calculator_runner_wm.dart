import 'package:calc/core/calculators/calculator.dart';
import 'package:calc/core/calculators/field_id.dart';
import 'package:calc/core/calculators/result.dart';
import 'package:calc/core/units/unit.dart';
import 'package:calc/core/units/unit_value.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// {@template calculator_runner_wm.class}
/// WidgetModel для CalculatorRunnerScreen.
/// 
/// Минимальный WM - только техническая логика:
/// - хранение ввода
/// - валидация полей
/// - смена единиц измерения
/// - вызов calculate()
/// - хранение результатов
/// 
/// Никакой бизнес-логики, никаких формул.
/// {@endtemplate}
class CalculatorRunnerWM extends ChangeNotifier {
  /// Калькулятор
  final Calculator calculator;

  /// Входные данные (FieldId -> UnitValue)
  final Map<FieldId, UnitValue> _input = {};

  /// Ошибки валидации (FieldId -> сообщение об ошибке)
  final Map<FieldId, String?> _errors = {};

  /// Результаты расчета
  List<CalculationResult> _results = [];

  /// {@macro calculator_runner_wm.class}
  CalculatorRunnerWM({
    required this.calculator,
  });

  /// Получить входные данные
  Map<FieldId, UnitValue> get input => Map.unmodifiable(_input);

  /// Получить результаты
  List<CalculationResult> get results => List.unmodifiable(_results);

  /// Получить значение поля
  UnitValue? valueOf(FieldId id) => _input[id];

  /// Получить ошибку поля
  String? errorOf(FieldId id) => _errors[id];

  /// Установить значение поля
  /// 
  /// [silent] - если true, не вызывает notifyListeners() (для ввода в реальном времени)
  void setValue(FieldId id, UnitValue value, {bool silent = false}) {
    _input[id] = value;
    _validateField(id);
    if (!silent) {
      notifyListeners();
    }
  }

  /// Удалить значение поля
  /// 
  /// Используется для очистки поля при пустом вводе.
  /// 
  /// [silent] - если true, не вызывает notifyListeners() (для ввода в реальном времени)
  void clearValue(FieldId id, {bool silent = false}) {
    _input.remove(id);
    _validateField(id);
    if (!silent) {
      notifyListeners();
    }
  }

  /// Зафиксировать значение поля (вызывается при потере фокуса)
  /// 
  /// Вызывает notifyListeners() для обновления UI после завершения ввода.
  void commitValue(FieldId id) {
    _validateField(id);
    notifyListeners();
  }

  /// Изменить единицу измерения поля
  /// 
  /// Конвертирует текущее значение в новую единицу.
  /// Если поле не заполнено, ничего не делает.
  void changeUnit(FieldId id, Unit newUnit) {
    final current = _input[id];
    if (current == null) return;

    try {
      _input[id] = current.to(newUnit);
      _validateField(id);
      notifyListeners();
    } catch (e) {
      // Ошибка конвертации (разные Quantity) - игнорируем
      final message = _l10n?.unitConversionError ?? 'Ошибка конвертации единиц';
      debugPrint('$message: $e');
    }
  }

  /// Валидировать все поля
  /// 
  /// Возвращает true, если все поля валидны.
  bool validateAll() {
    _errors.clear();
    for (final field in calculator.schema.fields) {
      _validateField(field.id);
    }
    notifyListeners();
    return _errors.values.every((e) => e == null);
  }

  /// Локализация (опциональная, для сообщений об ошибках)
  AppLocalizations? _l10n;

  /// Установить локализацию
  void setLocalization(AppLocalizations l10n) {
    _l10n = l10n;
  }

  /// Локализовать сообщение об ошибке валидации
  String _localizeValidationError(String error) {
    if (_l10n == null) return error;

    // Пытаемся распознать тип ошибки и перевести
    if (error.startsWith('Минимальное значение:')) {
      final value = error.substring('Минимальное значение: '.length).trim();
      return _l10n!.minValueError(value);
    }
    if (error.startsWith('Максимальное значение:')) {
      final value = error.substring('Максимальное значение: '.length).trim();
      return _l10n!.maxValueError(value);
    }
    if (error == 'Значение должно быть больше 0') {
      return _l10n!.valueMustBePositive;
    }
    if (error == 'Значение не может быть отрицательным') {
      return _l10n!.valueCannotBeNegative;
    }

    // Если не распознали - возвращаем как есть
    return error;
  }

  /// Валидировать одно поле
  void _validateField(FieldId id) {
    final field = calculator.schema.fields.firstWhere(
      (f) => f.id == id,
      orElse: () => throw ArgumentError('Field not found: $id'),
    );

    final value = _input[id];

    // Проверка обязательности
    if (field.required && value == null) {
      _errors[id] = _l10n?.requiredFieldError ?? 'Обязательное поле';
      return;
    }

    // Если поле не заполнено и не обязательное - ошибок нет
    if (value == null) {
      _errors[id] = null;
      return;
    }

    // Проверка валидаторами
    for (final validator in field.validators) {
      final error = validator(value);
      if (error != null) {
        // Переводим сообщение об ошибке, если есть локализация
        _errors[id] = _localizeValidationError(error);
        return;
      }
    }

    // Всё в порядке
    _errors[id] = null;
  }

  /// Выполнить расчет
  /// 
  /// Расчет выполняется только если все поля валидны.
  void calculate() {
    if (!validateAll()) {
      return;
    }

    _results = calculator.calculate(_input);
    notifyListeners();
  }

  /// Проверить, можно ли выполнить расчет
  /// 
  /// Расчет возможен, если все обязательные поля заполнены и валидны.
  /// 
  /// ВАЖНО: Не вызывает notifyListeners(), чтобы избежать setState() during build.
  bool get canCalculate {
    // Проверяем обязательные поля без вызова validateAll()
    final requiredFields = calculator.schema.fields
        .where((f) => f.required)
        .map((f) => f.id)
        .toSet();
    final filledFields = _input.keys.toSet();
    
    // Если не все обязательные поля заполнены
    if (requiredFields.difference(filledFields).isNotEmpty) {
      return false;
    }

    // Проверяем валидность заполненных полей без notifyListeners()
    for (final fieldId in requiredFields) {
      final value = _input[fieldId];
      if (value == null) {
        return false;
      }

      // Проверяем валидаторами без сохранения ошибок
      final field = calculator.schema.fields.firstWhere(
        (f) => f.id == fieldId,
        orElse: () => throw ArgumentError('Field not found: $fieldId'),
      );

      for (final validator in field.validators) {
        final error = validator(value);
        if (error != null) {
          return false;
        }
      }
    }

    return true;
  }
}

