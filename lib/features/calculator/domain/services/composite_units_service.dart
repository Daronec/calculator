/// {@template composite_units_service.class}
/// Сервис для работы с составными единицами измерения (Feet/Inch).
/// Отвечает за обработку ввода, конвертацию и вычисления с составными единицами.
/// {@endtemplate}
abstract interface class ICompositeUnitsService {
  /// Значение футов
  double get feetValue;

  /// Значение дюймов
  double get inchValue;

  /// Числитель дроби
  double get fractionNumerator;

  /// Знаменатель дроби
  double get fractionDenominator;

  /// Флаг режима ввода составных единиц
  bool get hasFeetInchInput;

  /// Флаг режима ввода дроби
  bool get hasFractionInput;

  /// Ожидание ввода второй единицы
  bool get waitingForSecondUnit;

  /// Последняя операция между составными единицами
  String get lastOperation;

  /// Список составных единиц в выражении
  List<Map<String, dynamic>> get compositeUnitsInExpression;

  /// Установить значение футов
  void setFeetValue(double value);

  /// Установить значение дюймов
  void setInchValue(double value);

  /// Установить дробь
  void setFraction(double numerator, double denominator);

  /// Включить режим ввода составных единиц
  void enableFeetInchInput();

  /// Включить режим ввода дроби
  void enableFractionInput();

  /// Сбросить все значения
  void reset();

  /// Сбросить только состояние ввода дроби
  /// 
  /// Используется при переходе между режимами ввода:
  /// - после calculate()
  /// - при начале нового выражения после результата
  /// - при нажатии бинарного оператора
  /// - при Clear/ClearAll
  void resetFractionState();

  /// Обработать ввод футов
  void handleFeetInput();

  /// Обработать кнопку Feet с полной логикой
  void handleFeetConversion(double value, String expression, bool hasOperator);

  /// Обработать ввод дюймов
  void handleInchInput();

  /// Обработать кнопку Inch с полной логикой
  void handleInchConversion(double value, bool waitingForSecondUnit);

  /// Обработать ввод дроби
  void handleFractionInput(String value);

  /// Конвертировать футы в дюймы
  double feetToInches(double feet);

  /// Конвертировать дюймы в футы
  double inchesToFeet(double inches);

  /// Вычислить результат операции между составными единицами
  Map<String, double> calculateCompositeOperation(
    double feet1,
    double inches1,
    double numerator1,
    double denominator1,
    double feet2,
    double inches2,
    double numerator2,
    double denominator2,
    String operation,
  );

  /// Форматировать результат для отображения
  String formatResult(double value);

  /// Парсить строку формата ft-in-frac (например, "5' 3 1/2"" или "5' 3.5"")
  /// Поддерживает форматы:
  /// - "5' 3 1/2"" - футы, дюймы и дробь
  /// - "5' 3"" - футы и дюймы
  /// - "3 1/2"" - только дюймы с дробью
  /// - "3.5"" - только дюймы в десятичном формате
  bool parseFromString(String input);

  /// Конвертировать дюймы обратно в составные единицы с дробью
  ///
  /// Конвертирует общее количество дюймов в футы, дюймы и дробь.
  /// Дробная часть конвертируется в простую дробь (1/2, 1/4, 1/8, и т.д.).
  Map<String, double> convertInchesToComposite(double totalInches);
}

/// {@macro composite_units_service.class}
final class CompositeUnitsService implements ICompositeUnitsService {
  double _feetValue = 0.0;
  double _inchValue = 0.0;
  double _fractionNumerator = 0.0;
  double _fractionDenominator = 0.0;
  bool _hasFeetInchInput = false;
  bool _hasFractionInput = false;
  bool _waitingForSecondUnit = false;
  String _lastOperation = 'add';
  List<Map<String, dynamic>> _compositeUnitsInExpression = [];

  @override
  double get feetValue => _feetValue;

  @override
  double get inchValue => _inchValue;

  @override
  double get fractionNumerator => _fractionNumerator;

  @override
  double get fractionDenominator => _fractionDenominator;

  @override
  bool get hasFeetInchInput => _hasFeetInchInput;

  @override
  bool get hasFractionInput => _hasFractionInput;

  @override
  bool get waitingForSecondUnit => _waitingForSecondUnit;

  @override
  String get lastOperation => _lastOperation;

  @override
  List<Map<String, dynamic>> get compositeUnitsInExpression =>
      _compositeUnitsInExpression;

  @override
  void setFeetValue(double value) {
    _feetValue = value;
  }

  @override
  void setInchValue(double value) {
    if (_inchValue != value) {
      print('_inchValue изменен с $_inchValue на $value');
    }
    _inchValue = value;
  }

  @override
  void setFraction(double numerator, double denominator) {
    _fractionNumerator = numerator;
    _fractionDenominator = denominator;
  }

  @override
  void enableFeetInchInput() {
    _hasFeetInchInput = true;
  }

  @override
  void enableFractionInput() {
    _hasFractionInput = true;
  }

  @override
  void reset() {
    _feetValue = 0.0;
    _inchValue = 0.0;
    _fractionNumerator = 0.0;
    _fractionDenominator = 0.0;
    _hasFeetInchInput = false;
    _hasFractionInput = false;
    _waitingForSecondUnit = false;
    _lastOperation = 'add';
    _compositeUnitsInExpression.clear();
  }

  @override
  void resetFractionState() {
    _fractionNumerator = 0.0;
    _fractionDenominator = 0.0;
    _hasFractionInput = false;
  }

  @override
  void handleFeetInput() {
    _hasFeetInchInput = true;
    _waitingForSecondUnit = true;
  }

  /// Обработка кнопки Feet с полной логикой из оригинального CalculatorWM
  void handleFeetConversion(double value, String expression, bool hasOperator) {
    print(
      'handleFeetConversion: value=$value, expression=$expression, hasOperator=$hasOperator',
    );

    // Если expression содержит оператор, это означает, что мы создаем новые составные единицы
    if (hasOperator) {
      print('Создаем новые составные единицы после оператора');
      _feetValue = value;
      _inchValue = 0.0;
      _hasFeetInchInput = true;
      _waitingForSecondUnit = true;
      _hasFractionInput =
          false; // Пока не включен, будет включен после ввода Inch
      _fractionNumerator = 0.0;
      _fractionDenominator = 0.0;
      print(
        'Feet нажатие: ${_feetValue} Feet, ожидаем Inch для составных единиц',
      );
      return;
    }

    // Обычная логика для одиночных футов
    _feetValue = value;
    _hasFeetInchInput = true;
    _waitingForSecondUnit = true;
    _hasFractionInput = false;
    _fractionNumerator = 0.0;
    _fractionDenominator = 0.0;

    print('Feet нажатие: $value Feet, ожидаем Inch для составных единиц');
  }

  @override
  void handleInchInput() {
    _hasFractionInput = true;
    _fractionNumerator = 0.0;
    _fractionDenominator = 0.0;
  }

  /// Обработка кнопки Inch с полной логикой из оригинального CalculatorWM
  void handleInchConversion(double value, bool waitingForSecondUnit) {
    print(
      'handleInchConversion: value=$value, waitingForSecondUnit=$waitingForSecondUnit',
    );

    // Если ожидаем вторую единицу (Inch после Feet), создаем составные единицы
    if (waitingForSecondUnit && _feetValue > 0) {
      _inchValue = value;
      _hasFeetInchInput = true;
      _waitingForSecondUnit = false;

      // Автоматически переходим в режим ввода дроби после создания составных единиц
      _hasFractionInput = true;
      _fractionNumerator = 0.0;
      _fractionDenominator = 0.0;
      print(
        'Автоматически включен режим ввода дроби после создания составных единиц',
      );
      print('Созданы составные единицы: $_feetValue Feet $_inchValue Inch');
      return;
    }

    // Обычная логика для одиночных дюймов
    _inchValue = value;
    _hasFeetInchInput = true;
    _hasFractionInput = true;
    _fractionNumerator = 0.0;
    _fractionDenominator = 0.0;

    print('Ввод дюймов: $_inchValue дюймов');
  }

  /// Обработка ввода дроби в режиме составных единиц
  void handleFractionInput(String value) {
    if (!_hasFeetInchInput || !_hasFractionInput) return;

    try {
      final numValue = double.parse(value);
      print(
        '_handleFractionInput: вводим значение "$value" (парсим как $numValue), текущий числитель: $_fractionNumerator, текущий знаменатель: $_fractionDenominator',
      );

      if (_fractionNumerator == 0) {
        // Вводим числитель
        _fractionNumerator = numValue;
        print('Введен числитель дроби: $_fractionNumerator');
      } else if (_fractionDenominator == 0) {
        // Вводим знаменатель
        _fractionDenominator = numValue;
        print('Введен знаменатель дроби: $_fractionDenominator');
        print('Дробь завершена: $_fractionNumerator/$_fractionDenominator');
      } else {
        print(
          '_handleFractionInput: дробь уже завершена, игнорируем ввод $value',
        );
      }
    } catch (e) {
      print('Ошибка обработки дроби: $e');
    }
  }

  @override
  double feetToInches(double feet) {
    return feet * 12.0;
  }

  @override
  double inchesToFeet(double inches) {
    return inches / 12.0;
  }

  @override
  Map<String, double> calculateCompositeOperation(
    double feet1,
    double inches1,
    double numerator1,
    double denominator1,
    double feet2,
    double inches2,
    double numerator2,
    double denominator2,
    String operation,
  ) {
    // Конвертируем все в дюймы для вычисления
    double totalInches1 = feetToInches(feet1) + inches1;
    if (denominator1 > 0) {
      totalInches1 += numerator1 / denominator1;
    }

    double totalInches2 = feetToInches(feet2) + inches2;
    if (denominator2 > 0) {
      totalInches2 += numerator2 / denominator2;
    }

    double resultInches;
    switch (operation) {
      case 'add':
        resultInches = totalInches1 + totalInches2;
        break;
      case 'subtract':
        resultInches = totalInches1 - totalInches2;
        break;
      case 'multiply':
        resultInches = totalInches1 * totalInches2;
        break;
      case 'divide':
        if (totalInches2 == 0) throw Exception('Деление на ноль');
        resultInches = totalInches1 / totalInches2;
        break;
      default:
        throw Exception('Неизвестная операция: $operation');
    }

    // Конвертируем результат обратно в футы и дюймы
    final resultFeet = (resultInches / 12.0).floor();
    final remainingInches = resultInches % 12.0;

    // Вычисляем дробную часть
    final fractionalPart = remainingInches - remainingInches.floor();
    final resultNumerator = (fractionalPart * 8).round(); // Округляем до 1/8
    final resultDenominator = 8;

    return {
      'feet': resultFeet.toDouble(),
      'inches': remainingInches.floor().toDouble(),
      'numerator': resultNumerator.toDouble(),
      'denominator': resultDenominator.toDouble(),
    };
  }

  @override
  String formatResult(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    } else {
      return value
          .toStringAsFixed(6)
          .replaceAll(RegExp(r'0+$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }
  }

  /// Конвертация составных единиц в общее количество дюймов
  double convertCompositeToInches(
    double feet,
    double inches,
    double numerator,
    double denominator,
  ) {
    // Все значения теперь всегда положительные, операция определяется отдельно
    double totalInches = (feet * 12.0) + inches;
    if (numerator > 0 && denominator > 0) {
      totalInches += numerator / denominator;
    }
    print(
      'Конвертация: $feet футов + $inches дюймов + $numerator/$denominator = $totalInches дюймов',
    );
    return totalInches;
  }

  /// Вычисление наибольшего общего делителя
  int _gcd(int a, int b) {
    while (b != 0) {
      final temp = b;
      b = a % b;
      a = temp;
    }
    return a;
  }

  /// Конвертация дюймов обратно в составные единицы
  Map<String, double> convertInchesToComposite(double totalInches) {
    final totalFeet = (totalInches / 12.0).floor();
    final remainingInches = totalInches % 12.0;

    // Разделяем дюймы на целую часть и дробную
    final wholeInches = remainingInches.floor();
    final fractionalPart = remainingInches - wholeInches;

    // Конвертируем дробную часть в простую дробь
    double numerator = 0;
    double denominator = 1;

    if (fractionalPart > 0) {
      // Находим ближайшую простую дробь, начиная с самых простых
      final commonDenominators = [2, 4, 8, 16, 32, 64];
      for (final denom in commonDenominators) {
        final num = (fractionalPart * denom).round();
        if ((num / denom - fractionalPart).abs() < 0.001) {
          numerator = num.toDouble();
          denominator = denom.toDouble();
          // Упрощаем дробь
          final gcd = _gcd(num, denom);
          numerator = (num / gcd).toDouble();
          denominator = (denom / gcd).toDouble();
          break;
        }
      }
    }

    return {
      'feet': totalFeet.toDouble(),
      'inches': wholeInches.toDouble(),
      'numerator': numerator,
      'denominator': denominator,
    };
  }

  @override
  bool parseFromString(String input) {
    try {
      // Очищаем входную строку от лишних пробелов
      input = input.trim();

      // Регулярные выражения для парсинга
      final ftRegex = RegExp(r"(\d+(?:\.\d+)?)\s*'"); // Футы: 5'
      // Дюймы: 3" или 3inch
      final inRegex = RegExp(r'(\d+(?:\.\d+)?)\s*(?:"|inch)');
      final fracRegex = RegExp(r"(\d+)\s*/\s*(\d+)"); // Дробь: 1/2

      int feet = 0;
      double inches = 0.0;
      int numerator = 0;
      int denominator = 1;

      // Парсим футы
      final ftMatch = ftRegex.firstMatch(input);
      if (ftMatch != null) {
        feet = double.parse(ftMatch.group(1)!).toInt();
      }

      // Парсим дюймы
      final inMatch = inRegex.firstMatch(input);
      if (inMatch != null) {
        inches = double.parse(inMatch.group(1)!);
      }

      // Парсим дробь
      final fracMatch = fracRegex.firstMatch(input);
      if (fracMatch != null) {
        numerator = int.parse(fracMatch.group(1)!);
        denominator = int.parse(fracMatch.group(2)!);

        if (denominator == 0) {
          return false; // Некорректная дробь
        }
      }

      // Если дюймы в десятичном формате и есть дробная часть, конвертируем в дробь
      if (inches > 0 && inches != inches.toInt() && numerator == 0) {
        final fractionalPart = inches - inches.toInt();
        // Конвертируем в простую дробь (1/2, 1/4, 1/8, 1/16, 3/8, 5/8, 7/8)
        final commonDenominators = [2, 4, 8, 16, 32, 64];
        for (final denom in commonDenominators) {
          final num = (fractionalPart * denom).round();
          if ((num / denom - fractionalPart).abs() < 0.001) {
            numerator = num;
            denominator = denom;
            inches = inches.toInt().toDouble();
            break;
          }
        }
      }

      // Устанавливаем значения
      _feetValue = feet.toDouble();
      _inchValue = inches;
      _fractionNumerator = numerator.toDouble();
      _fractionDenominator = denominator.toDouble();

      // Включаем режим составных единиц, если есть хотя бы одно значение
      if (feet > 0 || inches > 0 || numerator > 0) {
        _hasFeetInchInput = true;
        if (inches > 0 || numerator > 0) {
          _hasFractionInput = true;
        }
        _waitingForSecondUnit = false;
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }
}
