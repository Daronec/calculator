import 'package:flutter_test/flutter_test.dart';
import 'package:calc/features/calculator/domain/services/paperless_tape_service.dart';

void main() {
  group('PaperlessTapeService Tests', () {
    late PaperlessTapeService service;

    setUp(() {
      // Используем синглтон и очищаем его перед каждым тестом
      service = PaperlessTapeService.instance;
      service.clear();
    });

    test('Инициализация - пустая лента', () {
      expect(service.isEmpty, isTrue);
      expect(service.entryCount, 0);
      expect(service.isFull, isFalse);
      expect(service.getEntries(), isEmpty);
    });

    test('Добавление одной записи', () {
      service.addEntry('2 + 3 = 5');
      
      expect(service.isEmpty, isFalse);
      expect(service.entryCount, 1);
      expect(service.isFull, isFalse);
      expect(service.getEntries(), ['2 + 3 = 5']);
    });

    test('Добавление нескольких записей', () {
      service.addEntry('2 + 3 = 5');
      service.addEntry('4 * 5 = 20');
      service.addEntry('10 / 2 = 5');
      
      expect(service.entryCount, 3);
      expect(service.getEntries(), [
        '10 / 2 = 5',
        '4 * 5 = 20',
        '2 + 3 = 5',
      ]);
    });

    test('Порядок записей - новые первыми', () {
      service.addEntry('Первая');
      service.addEntry('Вторая');
      service.addEntry('Третья');
      
      final entries = service.getEntries();
      expect(entries[0], 'Третья');
      expect(entries[1], 'Вторая');
      expect(entries[2], 'Первая');
    });

    test('Ограничение размера - удаление старых записей', () {
      // Добавляем больше записей, чем maxSize (30)
      for (int i = 1; i <= 35; i++) {
        service.addEntry('Запись $i');
      }
      
      expect(service.entryCount, 30); // Максимальный размер
      expect(service.isFull, isTrue);
      
      final entries = service.getEntries();
      expect(entries.length, 30);
      expect(entries[0], 'Запись 35'); // Самая новая
      expect(entries[29], 'Запись 6'); // Самая старая из оставшихся
    });

    test('Очистка ленты', () {
      service.addEntry('Запись 1');
      service.addEntry('Запись 2');
      
      expect(service.entryCount, 2);
      
      service.clear();
      
      expect(service.isEmpty, isTrue);
      expect(service.entryCount, 0);
      expect(service.getEntries(), isEmpty);
    });

    test('Добавление пустой строки - игнорируется', () {
      service.addEntry('Запись 1');
      service.addEntry('');
      service.addEntry('Запись 2');
      
      expect(service.entryCount, 2);
      expect(service.getEntries(), ['Запись 2', 'Запись 1']);
    });

    test('Неизменяемость списка записей', () {
      service.addEntry('Запись 1');
      final entries = service.getEntries();
      
      expect(() => entries.add('Новая запись'), throwsA(anything));
    });

    test('Максимальный размер по умолчанию', () {
      // Синглтон использует maxSize = 30 по умолчанию
      expect(service.maxSize, 30);
    });

    test('Заполнение до максимума', () {
      // Заполняем до максимума (30 записей)
      for (int i = 1; i <= 30; i++) {
        service.addEntry('Запись $i');
      }
      
      expect(service.isFull, isTrue);
      expect(service.entryCount, 30);
    });
  });
}

