import 'package:flutter_test/flutter_test.dart';
import 'package:calc/features/calculator/domain/services/calculator_memory_service.dart';

void main() {
  group('CalculatorMemoryService M1-M9 Tests', () {
    late CalculatorMemoryService service;

    setUp(() {
      service = CalculatorMemoryService();
    });

    test('Инициализация - все регистры пусты', () {
      for (int i = 1; i <= 9; i++) {
        expect(service.hasRegisterValue(i), isFalse);
        expect(service.recallFromRegister(i), '0');
      }
    });

    test('Сохранение в регистр M1', () {
      service.storeToRegister(1, '42.5', '');
      
      expect(service.recallFromRegister(1), '42.5');
      expect(service.hasRegisterValue(1), isTrue);
      expect(service.getRegisterValue(1), '42.5');
    });

    test('Сохранение во все регистры M1-M9', () {
      for (int i = 1; i <= 9; i++) {
        service.storeToRegister(i, '${i * 10.0}', '');
      }
      
      for (int i = 1; i <= 9; i++) {
        expect(service.recallFromRegister(i), '${i * 10.0}');
        expect(service.hasRegisterValue(i), isTrue);
      }
    });

    test('Перезапись регистра', () {
      service.storeToRegister(3, '100.0', '');
      expect(service.recallFromRegister(3), '100.0');
      
      service.storeToRegister(3, '200.0', '');
      expect(service.recallFromRegister(3), '200.0');
    });

    test('Очистка отдельного регистра', () {
      service.storeToRegister(5, '50.0', '');
      expect(service.recallFromRegister(5), '50.0');
      
      service.clearRegister(5);
      expect(service.recallFromRegister(5), '0');
      expect(service.hasRegisterValue(5), isFalse);
      
      // Другие регистры не должны быть затронуты
      service.storeToRegister(4, '40.0', '');
      service.storeToRegister(6, '60.0', '');
      service.clearRegister(5);
      expect(service.recallFromRegister(4), '40.0');
      expect(service.recallFromRegister(6), '60.0');
    });

    test('Очистка всей памяти', () {
      // Заполняем все регистры
      for (int i = 1; i <= 9; i++) {
        service.storeToRegister(i, '${i * 10.0}', '');
      }
      
      // Очищаем всю память
      service.clearMemory();
      
      // Основная память должна быть очищена
      expect(service.accumulativeMemory, 0.0);
      expect(service.hasMemoryValue(), isFalse);
      
      // Регистры не должны быть очищены clearMemory
      // (они очищаются через clearAllRegisters)
      for (int i = 1; i <= 9; i++) {
        expect(service.hasRegisterValue(i), isTrue);
      }
    });

    test('Очистка всех регистров', () {
      // Заполняем все регистры
      for (int i = 1; i <= 9; i++) {
        service.storeToRegister(i, '${i * 10.0}', '');
      }
      
      // Очищаем все регистры
      service.clearAllRegisters();
      
      // Проверяем, что все регистры очищены
      for (int i = 1; i <= 9; i++) {
        expect(service.hasRegisterValue(i), isFalse);
        expect(service.recallFromRegister(i), '0');
      }
    });

    test('Независимость регистров', () {
      service.storeToRegister(1, '10.0', '');
      service.storeToRegister(2, '20.0', '');
      service.storeToRegister(3, '30.0', '');
      
      expect(service.recallFromRegister(1), '10.0');
      expect(service.recallFromRegister(2), '20.0');
      expect(service.recallFromRegister(3), '30.0');
      
      // Изменение одного регистра не влияет на другие
      service.storeToRegister(2, '25.0', '');
      expect(service.recallFromRegister(1), '10.0');
      expect(service.recallFromRegister(2), '25.0');
      expect(service.recallFromRegister(3), '30.0');
    });

    test('Отрицательные значения', () {
      service.storeToRegister(7, '-42.5', '');
      expect(service.recallFromRegister(7), '-42.5');
    });

    test('Дробные значения', () {
      service.storeToRegister(4, '3.14159', '');
      expect(service.recallFromRegister(4), '3.14159');
    });

    test('Нулевые значения', () {
      service.storeToRegister(8, '100.0', '');
      service.storeToRegister(8, '0.0', '');
      expect(service.recallFromRegister(8), '0.0');
    });

    test('Совместимость с основной памятью', () {
      // Основная память
      service.addToMemory(100.0);
      expect(service.accumulativeMemory, 100.0);
      
      // Регистры независимы
      service.storeToRegister(1, '50.0', '');
      expect(service.accumulativeMemory, 100.0);
      expect(service.recallFromRegister(1), '50.0');
      
      // Очистка основной памяти не влияет на регистры
      service.clearMemory();
      expect(service.accumulativeMemory, 0.0);
      expect(service.recallFromRegister(1), '50.0');
    });

    test('Единицы измерения в регистрах', () {
      service.storeToRegister(1, '42.5', 'inch');
      expect(service.getRegisterValue(1), '42.5');
      expect(service.getRegisterUnit(1), 'inch');
    });

    test('Некорректный номер регистра', () {
      expect(
        () => service.storeToRegister(0, '10.0', ''),
        throwsException,
      );
      expect(
        () => service.storeToRegister(10, '10.0', ''),
        throwsException,
      );
    });
  });
}

