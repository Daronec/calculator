import 'dart:math' as math;

/// {@template calculator_expression_service.class}
/// Сервис для управления выражением калькулятора и сложными вычислениями.
/// Отвечает за парсинг, валидацию и выполнение математических операций,
/// включая тригонометрические функции, степени, скобки и составные единицы.
/// {@endtemplate}
abstract interface class ICalculatorExpressionService {
  /// Добавить символ к выражению
  void addCharacter(String character);
  
  /// Очистить выражение
  void clearExpression();
  
  /// Удалить последний символ
  void deleteLastCharacter();
  
  /// Вычислить выражение
  Future<String> calculate(String expression);
  
  /// Проверить, является ли символ математическим оператором
  bool isMathOperator(String character);
  
  /// Проверить, является ли символ цифрой
  bool isDigit(String character);
  
  /// Получить текущее выражение
  String get currentExpression;
  
  /// Получить текущий результат
  String get currentResult;
  
  /// Добавить математическую функцию
  void addFunction(String function);
  
  /// Добавить математическую константу
  void addConstant(String constant);

  /// Установить выражение напрямую (для синхронизации)
  void setExpression(String expression);

  /// Обработать математические функции в выражении
  String processFunctions(String expression);
  
  /// Обработать операцию возведения в степень
  String processPower(String expression);
  
  /// Оценить выражение со скобками
  double evaluateWithParentheses(String expression);
  
  /// Простая оценка без скобок
  double evaluateSimple(String expression);
}

/// {@macro calculator_expression_service.class}
final class CalculatorExpressionService implements ICalculatorExpressionService {
  String _expression = '';
  String _result = '0';

  @override
  String get currentExpression => _expression;

  @override
  String get currentResult => _result;

  @override
  void addCharacter(String character) {
    // Если результат содержит ошибку, очищаем её и начинаем новое выражение
    if (_result == 'Ошибка') {
      _result = '0';
      _expression = '';
    }

    // Если результат не равен '0', это означает, что у нас есть результат вычисления
    // В этом случае очищаем выражение и результат, чтобы начать новое вычисление
    // НО: не очищаем, если выражение уже содержит оператор (продолжаем вычисление)
    // И не очищаем, если добавляем оператор (продолжаем вычисление с результатом)
    if (_result != '0' && _result != '' && !_hasOperator() && !isMathOperator(character)) {
      _expression = '';
      _result = '0';
    }

    if (isDigit(character) || isMathOperator(character) || character == '.' || character == '(' || character == ')') {
      _expression += character;
    }
  }
  
  /// Проверяет, содержит ли выражение оператор
  bool _hasOperator() {
    return _expression.contains(RegExp(r'[+\-*/×÷]'));
  }

  @override
  void clearExpression() {
    _expression = '';
    _result = '0';
  }

  @override
  void deleteLastCharacter() {
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
    }
  }

  @override
  bool isMathOperator(String character) {
    return ['+', '-', '*', '/', '=', '×', '÷', '^'].contains(character);
  }

  @override
  bool isDigit(String character) {
    return RegExp(r'[0-9]').hasMatch(character);
  }

  @override
  void addFunction(String function) {
    // Если результат не равен '0', это означает, что у нас есть результат вычисления
    // В этом случае очищаем выражение и результат, чтобы начать новое вычисление
    if (_result != '0') {
      clearExpression();
    }

    // Добавляем функцию с открывающей скобкой
    _expression += '$function(';
  }

  @override
  void addConstant(String constant) {
    // Если результат не равен '0', это означает, что у нас есть результат вычисления
    // В этом случае очищаем выражение и результат, чтобы начать новое вычисление
    if (_result != '0') {
      clearExpression();
    }

    // Добавляем константу
    _expression += constant;
  }

  @override
  void setExpression(String expression) {
    _expression = expression;
    // Если выражение пустое, очищаем результат
    if (expression.isEmpty) {
      _result = '0';
      return;
    }
    // Если выражение содержит только число (возможно отрицательное), обновляем результат
    if (!_hasOperator()) {
      try {
        final number = double.parse(expression);
        _result = _formatResult(number);
      } catch (e) {
        // Если не удалось распарсить, оставляем результат как есть
        _result = '0';
      }
    } else {
      // Если выражение содержит оператор, сбрасываем результат
      _result = '0';
    }
  }

  @override
  Future<String> calculate(String expression) async {
    try {
      if (expression.isEmpty) {
        _result = 'Ошибка';
        return _result;
      }
      
      // Нормализуем выражение: убираем пробелы, обрабатываем двойные знаки
      expression = expression.replaceAll(' ', '');
      expression = expression.replaceAll('+-', '-');
      expression = expression.replaceAll('--', '+');
      expression = expression.replaceAll('++', '+');
      
      // Нормализуем символы умножения и деления
      expression = expression.replaceAll('×', '*');
      expression = expression.replaceAll('÷', '/');
      
      // Обрабатываем математические функции и степени
      expression = processFunctions(expression);
      
      // Оцениваем выражение (скобки обрабатываются внутри)
      final result = evaluateWithParentheses(expression);
      
      // Форматируем результат: целые числа без десятичной части
      _result = _formatResult(result);
      return _result;
    } catch (e) {
      _result = 'Ошибка';
      return _result;
    }
  }

  /// Форматирование результата для отображения
  /// Целые числа отображаются без десятичной части (3 вместо 3.0)
  String _formatResult(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    } else {
      // Убираем лишние нули в конце
      final formatted = value.toStringAsFixed(6);
      return formatted.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
  }

  @override
  String processFunctions(String expression) {
    // Сначала обрабатываем константы
    expression = expression.replaceAll('π', math.pi.toString());
    expression = expression.replaceAll('e', math.e.toString());

    // Обработка функций sin, cos, tan, ln, log, sqrt
    final functionPatterns = [
      (RegExp(r'sin\(([^)]+)\)'), (double x) => math.sin(x)), // Работаем в радианах
      (RegExp(r'cos\(([^)]+)\)'), (double x) => math.cos(x)), // Работаем в радианах
      (RegExp(r'tan\(([^)]+)\)'), (double x) => math.tan(x)), // Работаем в радианах
      (RegExp(r'ln\(([^)]+)\)'), (double x) => math.log(x)),
      (RegExp(r'log\(([^)]+)\)'), (double x) => math.log(x) / math.ln10),
      (RegExp(r'sqrt\(([^)]+)\)'), (double x) => math.sqrt(x)),
      (RegExp(r'exp\(([^)]+)\)'), (double x) => math.exp(x)),
    ];

    for (final (pattern, function) in functionPatterns) {
      while (pattern.hasMatch(expression)) {
        final match = pattern.firstMatch(expression)!;
        final argument = match.group(1)!;
        final argumentValue = evaluateWithParentheses(argument);
        final result = function(argumentValue);
        expression = expression.replaceFirst(pattern, result.toString());
      }
    }

    // Обработка степени (^)
    expression = processPower(expression);

    return expression;
  }

  @override
  String processPower(String expression) {
    // Обрабатываем степени, включая отрицательные числа и выражения в скобках
    // Ищем паттерн: число (возможно отрицательное) ^ число (возможно отрицательное)
    final powerPattern = RegExp(r'(-?\d+(?:\.\d+)?)\^(-?\d+(?:\.\d+)?)');

    while (powerPattern.hasMatch(expression)) {
      final match = powerPattern.firstMatch(expression)!;
      final base = double.parse(match.group(1)!);
      final exponent = double.parse(match.group(2)!);
      final result = math.pow(base, exponent).toDouble();
      expression = expression.replaceFirst(powerPattern, result.toString());
    }

    return expression;
  }

  @override
  double evaluateWithParentheses(String expression) {
    // Удаляем пробелы
    expression = expression.replaceAll(' ', '');
    
    // Обрабатываем скобки (изнутри наружу)
    while (expression.contains('(')) {
      final start = expression.lastIndexOf('(');
      final end = expression.indexOf(')', start);
      if (end == -1) throw Exception('Несбалансированные скобки');
      
      final subExpression = expression.substring(start + 1, end);
      
      // Обрабатываем функции и степени внутри скобок
      String processedSubExpression = processFunctions(subExpression);
      
      // Вычисляем подвыражение
      final subResult = evaluateSimple(processedSubExpression);
      expression = expression.substring(0, start) + 
                  subResult.toString() + 
                  expression.substring(end + 1);
    }
    
    // После обработки всех скобок обрабатываем оставшиеся функции и степени
    expression = processFunctions(expression);
    
    return evaluateSimple(expression);
  }

  @override
  double evaluateSimple(String expression) {
    if (expression.isEmpty) throw Exception('Пустое выражение');
    
    // Обработка сложения и вычитания (справа налево для правильного приоритета)
    for (int i = expression.length - 1; i >= 0; i--) {
      if (expression[i] == '+' || expression[i] == '-') {
        // Пропускаем знак в начале (это унарный минус, обработаем позже)
        if (i == 0 && expression[i] == '-') {
          // Это отрицательное число в начале
          return -evaluateSimple(expression.substring(1));
        }
        if (i == 0) continue;
        
        // Проверяем, что это не часть отрицательного числа
        // (не должно быть оператора перед этим знаком)
        bool isOperator = true;
        if (i > 0) {
          final prevChar = expression[i - 1];
          if (prevChar == '+' || prevChar == '-' || prevChar == '*' || prevChar == '/' || prevChar == '^') {
            isOperator = false;
          }
        }

        if (isOperator) {
          double left = evaluateSimple(expression.substring(0, i));
          double right = evaluateSimple(expression.substring(i + 1));

          return expression[i] == '+' ? left + right : left - right;
        }
      }
    }

    // Обработка умножения и деления (справа налево для правильного приоритета)
    for (int i = expression.length - 1; i >= 0; i--) {
      if (expression[i] == '*' || expression[i] == '/') {
        double left = evaluateSimple(expression.substring(0, i));
        double right = evaluateSimple(expression.substring(i + 1));

        if (expression[i] == '/') {
          if (right == 0) throw Exception('Деление на ноль');
          return left / right;
        }
        return left * right;
      }
    }

    // Если это просто число (может быть отрицательным)
    if (expression.startsWith('-')) {
      return -double.parse(expression.substring(1));
    }
    return double.parse(expression);
  }
}