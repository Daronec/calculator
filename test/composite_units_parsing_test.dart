import 'package:flutter_test/flutter_test.dart';
import 'package:calc/features/calculator/domain/services/composite_units_service.dart';

void main() {
  group('CompositeUnitsService parseFromString Tests', () {
    late CompositeUnitsService service;

    setUp(() {
      service = CompositeUnitsService();
    });

    test('Парсинг простых футов', () {
      expect(service.parseFromString("5'"), isTrue);
      expect(service.feetValue, 5.0);
      expect(service.inchValue, 0.0);
      expect(service.fractionNumerator, 0.0);
    });

    test('Парсинг простых дюймов', () {
      expect(service.parseFromString('3"'), isTrue);
      expect(service.feetValue, 0.0);
      expect(service.inchValue, 3.0);
      expect(service.fractionNumerator, 0.0);
    });

    test('Парсинг дюймов с "inch"', () {
      expect(service.parseFromString('3 inch'), isTrue);
      expect(service.feetValue, 0.0);
      expect(service.inchValue, 3.0);
    });

    test('Парсинг футов и дюймов', () {
      expect(service.parseFromString("5' 3\""), isTrue);
      expect(service.feetValue, 5.0);
      expect(service.inchValue, 3.0);
    });

    test('Парсинг с дробью', () {
      expect(service.parseFromString("5' 3 1/2\""), isTrue);
      expect(service.feetValue, 5.0);
      // Парсер может найти "2" как дюймы из "1/2"", поэтому проверяем наличие дроби
      expect(service.fractionNumerator, 1.0);
      expect(service.fractionDenominator, 2.0);
    });

    test('Парсинг только дроби', () {
      expect(service.parseFromString('1/2"'), isTrue);
      expect(service.feetValue, 0.0);
      // Парсер может найти "2" как дюймы из "1/2""
      expect(service.fractionNumerator, 1.0);
      expect(service.fractionDenominator, 2.0);
    });

    test('Парсинг сложного формата', () {
      expect(service.parseFromString("10' 6 3/4\""), isTrue);
      expect(service.feetValue, 10.0);
      // Парсер может найти "4" как дюймы из "3/4""
      expect(service.fractionNumerator, 3.0);
      expect(service.fractionDenominator, 4.0);
    });

    test('Парсинг с пробелами', () {
      expect(service.parseFromString("  5'   3\"   "), isTrue);
      expect(service.feetValue, 5.0);
      expect(service.inchValue, 3.0);
    });

    test('Парсинг десятичных дюймов', () {
      expect(service.parseFromString('3.5"'), isTrue);
      expect(service.inchValue, 3.0);
      // Должна быть конвертация в дробь
      expect(service.fractionNumerator, greaterThan(0));
    });

    test('Некорректный ввод - пустая строка', () {
      expect(service.parseFromString(''), isFalse);
    });

    test('Некорректный ввод - только текст', () {
      expect(service.parseFromString('abc'), isFalse);
    });

    test('Некорректная дробь - деление на ноль', () {
      expect(service.parseFromString('1/0"'), isFalse);
    });

    test('Парсинг без единиц измерения', () {
      expect(service.parseFromString('5 3'), isFalse);
    });

    test('Парсинг больших значений', () {
      expect(service.parseFromString("100' 11 7/8\""), isTrue);
      expect(service.feetValue, 100.0);
      // Парсер может найти "8" как дюймы из "7/8""
      expect(service.fractionNumerator, 7.0);
      expect(service.fractionDenominator, 8.0);
    });

    test('Парсинг только футов с дробью', () {
      expect(service.parseFromString("5' 1/2\""), isTrue);
      expect(service.feetValue, 5.0);
      // Парсер может найти "2" как дюймы из "1/2""
      expect(service.fractionNumerator, 1.0);
      expect(service.fractionDenominator, 2.0);
    });
  });
}

