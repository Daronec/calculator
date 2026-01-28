import 'dart:math' as math;
import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/services/composite_units_service.dart';
import 'package:calc/features/calculator/domain/services/unit_conversion_service.dart';
import 'package:calc/features/calculator/domain/services/calculator_memory_service.dart';
import 'package:calc/features/calculator/domain/services/special_functions_service.dart';

void main() {
  group('CalculatorExpressionService Tests', () {
    late CalculatorExpressionService service;

    setUp(() {
      service = CalculatorExpressionService();
    });

    test('Базовые математические операции', () {
      // Сложение
      service.clearExpression();
      service.addCharacter('2');
      service.addCharacter('+');
      service.addCharacter('3');
      expect(service.currentExpression, '2+3');

      // Вычитание
      service.clearExpression();
      service.addCharacter('5');
      service.addCharacter('-');
      service.addCharacter('2');
      expect(service.currentExpression, '5-2');

      // Умножение
      service.clearExpression();
      service.addCharacter('4');
      service.addCharacter('*');
      service.addCharacter('3');
      expect(service.currentExpression, '4*3');

      // Деление
      service.clearExpression();
      service.addCharacter('8');
      service.addCharacter('/');
      service.addCharacter('2');
      expect(service.currentExpression, '8/2');
    });

    test('Вычисления с базовыми операциями', () async {
      // Тест сложения
      final result1 = await service.calculate('2+3');
      expect(result1, '5');

      // Тест вычитания
      final result2 = await service.calculate('5-2');
      expect(result2, '3');

      // Тест умножения
      final result3 = await service.calculate('4*3');
      expect(result3, '12');

      // Тест деления
      final result4 = await service.calculate('8/2');
      expect(result4, '4');
    });

    test('Сложные выражения со скобками', () async {
      // Тест скобок
      final result1 = await service.calculate('(2+3)*4');
      expect(result1, '20');

      // Тест вложенных скобок
      final result2 = await service.calculate('((2+3)*4)/2');
      expect(result2, '10');

      // Тест сложного выражения
      final result3 = await service.calculate('(10+5)*2-3');
      expect(result3, '27');
    });

    test('Тригонометрические функции', () async {
      // Тест sin
      final result1 = await service.calculate('sin(0)');
      expect(result1, '0');

      // Тест cos
      final result2 = await service.calculate('cos(0)');
      expect(result2, '1');

      // Тест sqrt
      final result3 = await service.calculate('sqrt(16)');
      expect(result3, '4');

      // Тест ln
      final result4 = await service.calculate('ln(1)');
      expect(result4, '0');
    });

    test('Степени', () async {
      // Тест степени
      final result1 = await service.calculate('2^3');
      expect(result1, '8');

      // Тест степени с дробными числами
      final result2 = await service.calculate('4^0.5');
      expect(result2, '2');
    });

    test('Константы', () async {
      // Тест π
      final result1 = await service.calculate('π');
      final numResult1 = double.parse(result1);
      expect(numResult1, closeTo(3.141592653589793, 0.000001));

      // Тест e
      final result2 = await service.calculate('e');
      final numResult2 = double.parse(result2);
      expect(numResult2, closeTo(2.718281828459045, 0.000001));
    });

    test('Сложные комбинированные выражения', () async {
      // Тест сложного выражения с функциями и константами
      final result1 = await service.calculate('sin(1.5707963267948966)');
      expect(result1, '1');

      // Тест выражения с несколькими функциями
      final result2 = await service.calculate('sqrt(16) + 2^3');
      expect(result2, '12');

      // Тест выражения со скобками и функциями
      final result3 = await service.calculate('(sin(0) + cos(0)) * 2');
      expect(result3, '2');
    });

    test('Обработка ошибок', () async {
      // Тест деления на ноль
      final result1 = await service.calculate('5/0');
      expect(result1, 'Ошибка');

      // Тест некорректного выражения (несбалансированные скобки)
      final result2 = await service.calculate('(2+3');
      expect(result2, 'Ошибка');
      
      // Тест пустого выражения
      final result3 = await service.calculate('');
      expect(result3, 'Ошибка');
    });

    test('Функции addFunction и addConstant', () {
      service.clearExpression();
      service.addFunction('sin');
      expect(service.currentExpression, 'sin(');

      service.clearExpression();
      service.addConstant('π');
      expect(service.currentExpression, 'π');
    });

    test('Удаление символов', () {
      service.clearExpression();
      service.addCharacter('1');
      service.addCharacter('2');
      service.addCharacter('3');
      expect(service.currentExpression, '123');

      service.deleteLastCharacter();
      expect(service.currentExpression, '12');

      service.deleteLastCharacter();
      expect(service.currentExpression, '1');

      service.deleteLastCharacter();
      expect(service.currentExpression, '');
    });
  });

  group('CompositeUnitsService Tests', () {
    late CompositeUnitsService service;

    setUp(() {
      service = CompositeUnitsService();
    });

    test('Базовые операции с составными единицами', () {
      // Установка значений
      service.setFeetValue(6.0);
      service.setInchValue(2.0);
      expect(service.feetValue, 6.0);
      expect(service.inchValue, 2.0);

      // Включение режима составных единиц
      service.enableFeetInchInput();
      expect(service.hasFeetInchInput, true);

      // Включение режима дроби
      service.enableFractionInput();
      expect(service.hasFractionInput, true);
    });

    test('Конвертация футов в дюймы', () {
      final inches = service.feetToInches(2.0);
      expect(inches, 24.0);

      final feet = service.inchesToFeet(36.0);
      expect(feet, 3.0);
    });

    test('Вычисления с составными единицами', () {
      final result = service.calculateCompositeOperation(
        6.0, 2.0, 0.0, 0.0,  // 6 футов 2 дюйма
        3.0, 4.0, 0.0, 0.0,  // 3 фута 4 дюйма
        'add',
      );

      expect(result['feet'], 9.0);
      expect(result['inches'], 6.0);
    });

    test('Форматирование результата', () {
      final formatted = service.formatResult(2.5);
      expect(formatted, '2.5');

      final formattedInt = service.formatResult(3.0);
      expect(formattedInt, '3');
    });

    test('Сброс состояния', () {
      service.setFeetValue(5.0);
      service.setInchValue(3.0);
      service.enableFeetInchInput();
      service.enableFractionInput();

      service.reset();

      expect(service.feetValue, 0.0);
      expect(service.inchValue, 0.0);
      expect(service.hasFeetInchInput, false);
      expect(service.hasFractionInput, false);
    });
  });

  group('UnitConversionService Tests', () {
    late UnitConversionService service;

    setUp(() {
      service = UnitConversionService();
    });

    test('Конвертация длины', () {
      // Футы в метры
      final meters = service.convertToBaseUnit(3.0, 'feet');
      expect(meters, closeTo(0.9144, 0.001));

      // Дюймы в метры
      final meters2 = service.convertToBaseUnit(12.0, 'inch');
      expect(meters2, closeTo(0.3048, 0.001));

      // Метры в футы
      final feet = service.convertFromBaseUnit(0.9144, 'feet');
      expect(feet, closeTo(3.0, 0.001));
    });

    test('Конвертация температуры', () {
      // Цельсий в Фаренгейт
      final fahrenheit = service.convertFromBaseUnit(0.0, 'fahrenheit');
      expect(fahrenheit, 32.0);

      // Фаренгейт в Цельсий
      final celsius = service.convertToBaseUnit(32.0, 'fahrenheit');
      expect(celsius, 0.0);
    });

    test('Проверка поддерживаемых единиц', () {
      expect(service.isUnitSupported('feet'), true);
      expect(service.isUnitSupported('inch'), true);
      expect(service.isUnitSupported('celsius'), true);
      expect(service.isUnitSupported('invalid_unit'), false);
    });

    test('Получение коэффициента конвертации', () {
      final factor = service.getConversionFactor('feet', 'inch');
      expect(factor, closeTo(12.0, 0.001));

      final factor2 = service.getConversionFactor('inch', 'feet');
      expect(factor2, closeTo(0.0833, 0.001));
    });
  });

  group('SpecialFunctionsService Tests', () {
    late SpecialFunctionsService service;

    setUp(() {
      service = SpecialFunctionsService();
    });

    test('Тригонометрические функции', () {
      // sin(0) = 0
      expect(service.sin(0), 0.0);

      // cos(0) = 1
      expect(service.cos(0), 1.0);

      // tan(0) = 0
      expect(service.tan(0), 0.0);
    });

    test('Обратные тригонометрические функции', () {
      // asin(0) = 0
      expect(service.asin(0), 0.0);

      // acos(1) = 0
      expect(service.acos(1), 0.0);

      // atan(0) = 0
      expect(service.atan(0), 0.0);
    });

    test('Квадратный корень', () {
      expect(service.sqrt(16), 4.0);
      expect(service.sqrt(25), 5.0);
    });

    test('Степень', () {
      expect(service.pow(2, 3), 8.0);
      expect(service.pow(5, 2), 25.0);
    });

    test('Логарифмы', () {
      expect(service.ln(math.e), closeTo(1.0, 0.001));
      expect(service.log(100), closeTo(2.0, 0.001));
    });

    test('Обратное значение', () {
      expect(service.reciprocal(2), 0.5);
      expect(service.reciprocal(4), 0.25);
    });

    test('Изменение знака', () {
      expect(service.changeSign(5), -5);
      expect(service.changeSign(-3), 3);
    });

    test('Геометрические функции', () {
      // Площадь круга
      expect(service.circleArea(2), closeTo(12.566, 0.1));

      // Длина окружности
      expect(service.circleCircumference(2), closeTo(12.566, 0.1));

      // Угол наклона
      expect(service.angleSlope(3, 4), closeTo(36.87, 0.1));
    });

    test('Обработка ошибок', () {
      // Квадратный корень из отрицательного числа
      expect(() => service.sqrt(-1), throwsException);

      // Деление на ноль
      expect(() => service.reciprocal(0), throwsException);

      // Логарифм от отрицательного числа
      expect(() => service.ln(-1), throwsException);
    });
  });

  group('CalculatorMemoryService Tests', () {
    late CalculatorMemoryService service;

    setUp(() {
      service = CalculatorMemoryService();
    });

    test('Сохранение и извлечение из памяти', () {
      service.storeToMemory('123', 'feet');
      expect(service.memoryValue, '123');
      expect(service.memoryUnit, 'feet');

      final recalled = service.recallFromMemory();
      expect(recalled, '123');
    });

    test('Операции с накопительной памятью', () {
      service.addToMemory(10.0);
      expect(service.accumulativeMemory, 10.0);

      service.addToMemory(5.0);
      expect(service.accumulativeMemory, 15.0);

      service.subtractFromMemory(3.0);
      expect(service.accumulativeMemory, 12.0);
    });

    test('Очистка памяти', () {
      service.storeToMemory('456', 'inch');
      service.addToMemory(20.0);

      service.clearMemory();

      expect(service.memoryValue, '');
      expect(service.memoryUnit, '');
      expect(service.accumulativeMemory, 0.0);
    });

    test('Проверка наличия значения в памяти', () {
      expect(service.hasMemoryValue(), false);

      service.storeToMemory('789', 'mm');
      expect(service.hasMemoryValue(), true);
    });
  });

  group('CalculatorDisplayService Tests', () {
    late CalculatorDisplayService service;

    setUp(() {
      service = CalculatorDisplayService();
    });

    test('Форматирование результата', () {
      expect(service.formatResult(5.0), '5');
      expect(service.formatResult(5.5), '5.5');
      expect(service.formatResult(5.123456), '5.123456');
    });

    test('Форматирование составных единиц', () {
      final formatted = service.formatCompositeUnits(6.0, 2.0, 0.0, 0.0);
      expect(formatted, '6 - 2');

      final formattedWithFraction = service.formatCompositeUnits(6.0, 2.0, 1.0, 2.0);
      expect(formattedWithFraction, '6 - 2 1/2');
    });

    test('Форматирование дробей', () {
      expect(service.formatFraction(1.0, 2.0), '1/2');
      expect(service.formatFraction(2.0, 4.0), '1/2'); // Упрощение
      expect(service.formatFraction(3.0, 1.0), '3'); // Целое число
    });

    // ❗ УДАЛЕНО: Тест shouldUseCompositeUnitDisplay
    // Метод удалён, так как формат теперь определяется через DisplayResultKind
    // Вместо угадывания по строке используется явный контекст

    test('Управление отображением', () {
      service.setDisplayString('Test');
      expect(service.getDisplayString(), 'Test');

      service.clearDisplay();
      expect(service.getDisplayString(), '0');
    });
  });
}
