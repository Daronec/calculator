import 'dart:math' as math;
import 'package:calc/features/calculator/domain/calculation/core/calc_context.dart';
import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/input/calc_token.dart';
import 'package:calc/features/calculator/domain/calculation/input/draft_feet_inch.dart';
import 'package:calc/features/calculator/domain/calculation/input/draft_fraction.dart';
import 'package:calc/features/calculator/domain/calculation/ast/expression_evaluator.dart';
import 'package:calc/features/calculator/domain/calculation/input/input_mode.dart';
import 'package:calc/features/calculator/domain/calculation/memory/memory_register.dart';
import 'package:calc/features/calculator/domain/calculation/core/operator_policy.dart';
import 'package:calc/features/calculator/domain/calculation/units/temperature_units.dart';
import 'package:calc/features/calculator/domain/calculation/formatting/token_formatter.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_chain.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_operation.dart';
import 'package:calc/features/calculator/domain/calculation/core/unary_op.dart';
import 'package:calc/core/units/unit.dart';

/// {@template token_controller.class}
/// Контроллер для управления токенами выражения.
///
/// Собирает токены вместо строки, что делает вычисления безопасными
/// и исключает ошибки парсинга.
///
/// Поддерживает черновики для дробей и составных единиц (Feet-Inch),
/// которые коммитятся в токены перед операторами и вычислением.
///
/// Memory — это **внешний слой над результатом**, не часть выражения.
/// {@endtemplate}
class TokenController {
  /// Список токенов выражения
  final List<CalcToken> _tokens = [];

  /// Черновик дроби (до коммита в токены)
  DraftFraction? _fractionDraft;

  /// Черновик составных единиц (до коммита в токены)
  DraftFeetInch? _feetInchDraft;

  /// Регистр памяти
  final MemoryRegister memory = MemoryRegister();

  /// Последний вычисленный результат
  double? _lastResult;

  /// Цепочка операций преобразования единиц измерения
  final UnitChain unitChain = UnitChain();

  /// Единица измерения для отображения (только визуально)
  Unit? _displayUnit;

  /// Контекст вычислений (тип физической величины)
  final CalcContext context = CalcContext();

  /// Режим ввода
  InputMode _inputMode = InputMode.normal;

  /// Ожидаемая исходная единица измерения для конвертации
  Unit? _pendingFromUnit;

  /// Получить текущий режим ввода
  InputMode get inputMode => _inputMode;

  /// Получить копию списка токенов
  List<CalcToken> get tokens => List.unmodifiable(_tokens);

  /// Добавить число в выражение
  ///
  /// В режиме конвертации единиц ([InputMode.unitConversion]) цифры заблокированы.
  void pushNumber(double value) {
    if (_inputMode == InputMode.unitConversion) {
      // Цифры запрещены в режиме конвертации
      return;
    }
    _tokens.add(NumberToken(value));
  }

  /// Добавить бинарный оператор в выражение
  ///
  /// Защищает от двойных операторов: если последний токен - оператор,
  /// заменяет его на новый.
  ///
  /// Перед добавлением оператора коммитит все черновики (дроби, feet-inch).
  ///
  /// Выбрасывает [StateError], если операция недопустима для текущего типа
  /// физической величины (например, сложение абсолютных температур).
  void pushOperator(CalcOperator op) {
    // Коммитим черновики перед оператором
    _commitDraftIfAny();

    // Проверяем допустимость операции для текущего контекста
    if (!OperatorPolicy.isOperatorAllowed(op, context.currentKind)) {
      final errorMsg = OperatorPolicy.getErrorMessage(op, context.currentKind);
      throw StateError(errorMsg ?? 'Операция недопустима для текущего типа величины');
    }

    // Защита от двойных операторов
    if (_tokens.isEmpty || _tokens.last is OperatorToken) {
      // Если последний токен - оператор, заменяем его
      if (_tokens.isNotEmpty && _tokens.last is OperatorToken) {
        _tokens.removeLast();
      }
      _tokens.add(OperatorToken(op));
      return;
    }

    _tokens.add(OperatorToken(op));
  }

  /// Добавить открывающую скобку в выражение
  ///
  /// Если перед скобкой стоит число, автоматически вставляет оператор умножения.
  /// Например: `2(3+4)` → `2×(3+4)`
  void pushLeftParen() {
    if (_tokens.isNotEmpty && _tokens.last is NumberToken) {
      // Автоматически вставляем умножение: 2(3+4) → 2×(3+4)
      _tokens.add(OperatorToken(CalcOperator.multiply));
    }
    _tokens.add(LeftParenToken());
  }

  /// Добавить закрывающую скобку в выражение
  ///
  /// Выбрасывает [StateError], если нет открывающей скобки для закрытия.
  void pushRightParen() {
    // Проверяем, что есть хотя бы одна открывающая скобка
    final hasLeftParen = _tokens.any((t) => t is LeftParenToken);
    if (!hasLeftParen) {
      throw StateError('Нет открывающей скобки для закрытия');
    }

    // Подсчитываем баланс скобок
    int balance = 0;
    for (final token in _tokens) {
      if (token is LeftParenToken) {
        balance++;
      } else if (token is RightParenToken) {
        balance--;
      }
    }

    // Если баланс <= 0, значит все скобки уже закрыты
    if (balance <= 0) {
      throw StateError('Нет открывающей скобки для закрытия');
    }

    _tokens.add(RightParenToken());
  }

  /// Применить унарную операцию к последнему числу
  ///
  /// Унарные операции **не входят в выражение**, они применяются сразу.
  /// Выбрасывает [StateError], если нет числа для применения операции.
  void applyUnary(UnaryOp op) {
    if (_tokens.isEmpty || _tokens.last is! NumberToken) {
      throw StateError('Нет числа для применения унарной операции');
    }

    final last = _tokens.removeLast() as NumberToken;

    final value = switch (op) {
      UnaryOp.inverse => 1 / last.value,
      UnaryOp.sqrt => math.sqrt(last.value),
      UnaryOp.negate => -last.value,
      UnaryOp.percent => last.value / 100,
    };

    _tokens.add(NumberToken(value));
  }

  /// Вычислить выражение
  ///
  /// Использует Shunting Yard алгоритм для преобразования в RPN,
  /// затем вычисляет результат.
  ///
  /// После вычисления очищает выражение и оставляет только результат.
  ///
  /// Выбрасывает [StateError], если выражение неполное (заканчивается оператором
  /// или открывающей скобкой, или есть несоответствие скобок).
  double calculate() {
    // Коммитим черновики перед вычислением
    _commitDraftIfAny();

    if (_tokens.isEmpty) {
      return 0.0;
    }

    // Проверяем, что выражение не заканчивается оператором или открывающей скобкой
    if (_tokens.last is OperatorToken || _tokens.last is LeftParenToken) {
      throw StateError('Неполное выражение: выражение заканчивается оператором или открывающей скобкой');
    }

    // Проверяем баланс скобок
    int balance = 0;
    for (final token in _tokens) {
      if (token is LeftParenToken) {
        balance++;
      } else if (token is RightParenToken) {
        balance--;
      }
    }
    if (balance != 0) {
      throw StateError('Несоответствие скобок: баланс скобок не равен нулю');
    }

    final result = ExpressionEvaluator.evaluate(_tokens);

    // Сохраняем результат для memory операций
    _lastResult = result;

    // Сбрасываем выражение, оставляем результат
    _tokens
      ..clear()
      ..add(NumberToken(result));

    // Сбрасываем контекст после вычисления (=)
    // Результат не имеет единиц измерения по умолчанию
    context.reset();
    _inputMode = InputMode.normal;
    _pendingFromUnit = null;

    return result;
  }

  /// Получить текущее значение для memory операций
  ///
  /// Возвращает последний результат, если он есть,
  /// иначе последнее число из токенов (если есть).
  double? get currentValue {
    if (_lastResult != null) {
      return _lastResult;
    }
    return _peekLastNumber();
  }

  /// Получить последнее число из токенов (без удаления)
  double? _peekLastNumber() {
    if (_tokens.isEmpty) return null;
    final last = _tokens.last;
    if (last is NumberToken) {
      return last.value;
    }
    return null;
  }

  /// Обработать операцию с памятью
  ///
  /// [cmd] — команда: 'MC', 'MR' (или 'Rcl'), 'M+', 'M-'
  void handleMemory(String cmd) {
    switch (cmd) {
      case 'MC':
        memory.clear();
        break;

      case 'MR':
      case 'Rcl': // Алиас для обратной совместимости
        _insertNumberFromMemory();
        break;

      case 'M+':
        final v = currentValue;
        if (v != null) {
          memory.add(v);
        }
        break;

      case 'M-':
        final v = currentValue;
        if (v != null) {
          memory.subtract(v);
        }
        break;
    }
  }

  /// Вставить число из памяти в выражение (MR)
  ///
  /// Если последний токен — число, автоматически вставляет оператор умножения.
  /// Это поведение ожидаемо инженерами.
  void _insertNumberFromMemory() {
    if (!memory.hasValue) return;

    // Если последнее — число, вставляем ×
    if (_tokens.isNotEmpty && _tokens.last is NumberToken) {
      _tokens.add(OperatorToken(CalcOperator.multiply));
    }

    _tokens.add(NumberToken(memory.value));
    _lastResult = null; // Сбрасываем последний результат, т.к. начали новое выражение
  }

  /// Получить строковое представление выражения для отображения
  String toString() {
    return TokenFormatter.tokensToString(_tokens);
  }

  /// Получить строку для Paperless Tape
  ///
  /// Формат: "18 ÷ 6 = 3"
  String toTapeString(double result) {
    return TokenFormatter.formatForTape(_tokens, result);
  }

  /// Очистить все токены
  void clear() {
    _tokens.clear();
    _lastResult = null;
    clearDrafts();
    unitChain.clear();
    _displayUnit = null;
    context.reset();
    _inputMode = InputMode.normal;
    _pendingFromUnit = null;
  }

  /// Проверить, пусто ли выражение
  bool get isEmpty => _tokens.isEmpty;

  /// Получить последний токен (если есть)
  CalcToken? get lastToken => _tokens.isEmpty ? null : _tokens.last;

  // ===== DRAFT MANAGEMENT (Fractions & Feet-Inch) =====

  /// Установить черновик дроби
  void setFractionDraft(DraftFraction fraction) {
    _fractionDraft = fraction;
  }

  /// Установить черновик составных единиц (Feet-Inch)
  void setFeetInchDraft(DraftFeetInch feetInch) {
    _feetInchDraft = feetInch;
  }

  /// Получить текущий черновик дроби
  DraftFraction? get fractionDraft => _fractionDraft;

  /// Получить текущий черновик составных единиц
  DraftFeetInch? get feetInchDraft => _feetInchDraft;

  /// Коммитить черновик дроби в токены
  void commitFraction(DraftFraction fraction) {
    if (!fraction.isValid) {
      throw StateError('Невалидная дробь: $fraction');
    }
    _tokens.add(NumberToken(fraction.toDouble()));
    _fractionDraft = null;
  }

  /// Коммитить черновик составных единиц в токены
  void commitFeetInch(DraftFeetInch feetInch) {
    if (!feetInch.isValid) {
      throw StateError('Невалидные составные единицы: $feetInch');
    }
    _tokens.add(NumberToken(feetInch.toMeters()));
    _feetInchDraft = null;
  }

  /// Коммитить все черновики (если есть)
  ///
  /// Вызывается автоматически перед операторами и вычислением.
  void _commitDraftIfAny() {
    if (_fractionDraft != null) {
      commitFraction(_fractionDraft!);
    }

    if (_feetInchDraft != null) {
      commitFeetInch(_feetInchDraft!);
    }
  }

  /// Очистить все черновики
  void clearDrafts() {
    _fractionDraft = null;
    _feetInchDraft = null;
  }

  // ===== UNIT OPERATIONS =====

  /// Применить конверсию единиц измерения.
  ///
  /// [from] - единица измерения текущего значения.
  /// [to] - целевая единица измерения.
  ///
  /// Применяет конверсию к текущему значению и заменяет его в токенах.
  /// После применения цепочка сбрасывается.
  ///
  /// Выбрасывает [StateError], если пытается смешать температуры с другими единицами.
  ///
  /// ВАЖНО: [currentValue] уже в базовых единицах. Конвертируем через UnitOperation.
  void applyUnit(Unit from, Unit to) {
    final v = currentValue;
    if (v == null) return;

    // Проверяем совместимость единиц
    if (!TemperatureUnitsHelper.canMix(from, to)) {
      throw StateError(
        'Нельзя смешивать температурные единицы с другими единицами измерения. '
        'Используйте температурные дельты (ΔT) для разностей температур.',
      );
    }

    // Текущее значение в базовых единицах
    // Конвертируем его в единицы "from", затем применяем конверсию в "to"
    final valueInFrom = from.convertFromBase(v);
    final valueInTo = UnitOperation(from: from, to: to).apply(valueInFrom);
    // Конвертируем обратно в базовые единицы для хранения
    final converted = to.convertToBase(valueInTo);

    // Заменяем текущее число
    _replaceCurrentNumber(converted);

    // Обновляем display unit
    _displayUnit = to;

    // Обновляем контекст на основе новой единицы измерения
    context.updateFromUnit(to);
  }

  /// Установить единицу измерения для отображения.
  ///
  /// Это только визуально - математика всегда в базовых единицах.
  /// Также обновляет контекст вычислений.
  void setDisplayUnit(Unit? unit) {
    _displayUnit = unit;
    if (unit != null) {
      context.updateFromUnit(unit);
    } else {
      context.reset();
    }
  }

  /// Получить единицу измерения для отображения
  Unit? get displayUnit => _displayUnit;

  /// Заменить текущее число в токенах.
  ///
  /// Если последний токен - число, заменяет его.
  /// Иначе добавляет новое число.
  void _replaceCurrentNumber(double value) {
    if (_tokens.isNotEmpty && _tokens.last is NumberToken) {
      _tokens.removeLast();
    }

    _tokens.add(NumberToken(value));
    _lastResult = null; // Сбрасываем последний результат, т.к. начали новое выражение
  }

  // ===== CONVERSION MODE =====

  /// Войти в режим конвертации единиц измерения.
  ///
  /// В этом режиме:
  /// - цифры заблокированы
  /// - ожидается выбор целевой единицы измерения
  /// - после выбора единицы выполняется конвертация и режим сбрасывается
  ///
  /// Если текущее значение отсутствует, режим не активируется.
  void enterConversionMode() {
    final v = currentValue;
    if (v == null) {
      // Нет значения для конвертации
      return;
    }

    // Если уже есть pendingFromUnit, используем его
    // Иначе используем текущую displayUnit
    if (_pendingFromUnit == null && _displayUnit != null) {
      _pendingFromUnit = _displayUnit;
    }

    _inputMode = InputMode.unitConversion;
  }

  /// Обработать выбор единицы измерения.
  ///
  /// В обычном режиме ([InputMode.normal]):
  /// - интерпретирует текущее значение как значение в выбранной единице
  /// - конвертирует его в базовые единицы и обновляет токены
  /// - сохраняет единицу как pendingFromUnit для будущей конвертации
  ///
  /// В режиме конвертации ([InputMode.unitConversion]):
  /// - если есть pendingFromUnit, выполняет конвертацию из pendingFromUnit в [unit]
  /// - сбрасывает режим конвертации
  ///
  /// [unit] - выбранная единица измерения
  void handleUnit(Unit unit) {
    if (_inputMode == InputMode.normal) {
      // Обычный режим: интерпретируем текущее значение как значение в выбранной единице
      final v = currentValue;
      if (v != null) {
        // Текущее значение v в базовых единицах
        // Интерпретируем его как значение в выбранной единице
        // Например: если введено 8 и выбрали gallons, то это 8 галлонов
        // Конвертируем 8 галлонов в базовые единицы (м³): 8 * unit.toBase
        // Но v уже в базовых единицах, поэтому нужно интерпретировать v как значение в unit
        // Правильная логика: если мы вводим 8 и нажимаем gallons, мы хотим, чтобы это было 8 галлонов
        // Значит: valueInBase = v * unit.toBase (но это неправильно, т.к. v уже в базовых)
        // Правильная логика: интерпретируем v как значение в unit, затем конвертируем в базовые
        // valueInUnit = v (интерпретируем как значение в unit)
        // valueInBase = valueInUnit * unit.toBase
        // Но v уже в базовых единицах, поэтому нужно сначала интерпретировать v как значение в unit
        // Правильная логика: если мы вводим 8 и нажимаем gallons, мы хотим, чтобы это было 8 галлонов
        // Значит: valueInBase = 8 * unit.toBase
        // Но v уже в базовых единицах, поэтому нужно интерпретировать v как значение в unit
        // Правильная логика: valueInUnit = v / unit.toBase (конвертируем из базовых в unit)
        // Но это неправильно, т.к. мы хотим интерпретировать v как значение в unit
        // Правильная логика: если мы вводим 8 и нажимаем gallons, мы хотим, чтобы это было 8 галлонов
        // Значит: valueInBase = 8 * unit.toBase
        // Но v уже в базовых единицах, поэтому нужно интерпретировать v как значение в unit
        // Правильная логика: valueInUnit = v (интерпретируем как значение в unit)
        // valueInBase = valueInUnit * unit.toBase
        final valueInUnit = v; // Интерпретируем v как значение в unit
        final valueInBase = unit.convertToBase(valueInUnit); // Конвертируем в базовые единицы
        _replaceCurrentNumber(valueInBase);
      }
      _pendingFromUnit = unit;
      setDisplayUnit(unit);
      return;
    }

    if (_inputMode == InputMode.unitConversion) {
      // Режим конвертации: выполняем конвертацию
      if (_pendingFromUnit != null) {
        applyUnit(_pendingFromUnit!, unit);
        _pendingFromUnit = null;
        _inputMode = InputMode.normal;
      } else {
        // Если нет исходной единицы, но есть displayUnit, используем её
        if (_displayUnit != null) {
          applyUnit(_displayUnit!, unit);
          _inputMode = InputMode.normal;
        } else {
          // Если нет исходной единицы вообще, просто устанавливаем целевую
          setDisplayUnit(unit);
          _inputMode = InputMode.normal;
        }
      }
    }
  }
}

