import 'package:flutter_test/flutter_test.dart';
import 'dart:math' as math;

void main() {
  group('Calculator Math Operations Tests', () {
    
    group('Базовые арифметические операции', () {
      test('Сложение: 2 + 3 = 5', () {
        // Arrange
        final a = 2.0;
        final b = 3.0;
        
        // Act
        final result = a + b;
        
        // Assert
        expect(result, 5.0);
      });

      test('Вычитание: 10 - 4 = 6', () {
        // Arrange
        final a = 10.0;
        final b = 4.0;
        
        // Act
        final result = a - b;
        
        // Assert
        expect(result, 6.0);
      });

      test('Умножение: 3 × 4 = 12', () {
        // Arrange
        final a = 3.0;
        final b = 4.0;
        
        // Act
        final result = a * b;
        
        // Assert
        expect(result, 12.0);
      });

      test('Деление: 15 ÷ 3 = 5', () {
        // Arrange
        final a = 15.0;
        final b = 3.0;
        
        // Act
        final result = a / b;
        
        // Assert
        expect(result, 5.0);
      });

      test('Деление с дробным результатом: 7 ÷ 2 = 3.5', () {
        // Arrange
        final a = 7.0;
        final b = 2.0;
        
        // Act
        final result = a / b;
        
        // Assert
        expect(result, 3.5);
      });
    });

    group('Сложные математические выражения', () {
      test('Выражение со скобками: (2 + 3) × 4 = 20', () {
        // Arrange
        final a = 2.0;
        final b = 3.0;
        final c = 4.0;
        
        // Act
        final result = (a + b) * c;
        
        // Assert
        expect(result, 20.0);
      });

      test('Множественные операции: 2 + 3 × 4 = 14', () {
        // Arrange
        final a = 2.0;
        final b = 3.0;
        final c = 4.0;
        
        // Act
        final result = a + b * c;
        
        // Assert
        expect(result, 14.0);
      });

      test('Вложенные скобки: ((2 + 3) × 4) ÷ 2 = 10', () {
        // Arrange
        final a = 2.0;
        final b = 3.0;
        final c = 4.0;
        final d = 2.0;
        
        // Act
        final result = ((a + b) * c) / d;
        
        // Assert
        expect(result, 10.0);
      });
    });

    group('Математические функции', () {
      test('Квадратный корень: √(16) = 4', () {
        // Arrange
        final value = 16.0;
        
        // Act
        final result = math.sqrt(value);
        
        // Assert
        expect(result, 4.0);
      });

      test('Степень: 2^3 = 8', () {
        // Arrange
        final base = 2.0;
        final exponent = 3.0;
        
        // Act
        final result = math.pow(base, exponent).toDouble();
        
        // Assert
        expect(result, 8.0);
      });

      test('Синус: sin(0) = 0', () {
        // Arrange
        final angle = 0.0;
        
        // Act
        final result = math.sin(angle);
        
        // Assert
        expect(result, 0.0);
      });

      test('Косинус: cos(0) = 1', () {
        // Arrange
        final angle = 0.0;
        
        // Act
        final result = math.cos(angle);
        
        // Assert
        expect(result, 1.0);
      });

      test('Тангенс: tan(0) = 0', () {
        // Arrange
        final angle = 0.0;
        
        // Act
        final result = math.tan(angle);
        
        // Assert
        expect(result, 0.0);
      });

      test('Натуральный логарифм: ln(e) = 1', () {
        // Arrange
        final value = math.e;
        
        // Act
        final result = math.log(value);
        
        // Assert
        expect(result, closeTo(1.0, 0.0001));
      });

      test('Экспонента: e^1 = e', () {
        // Arrange
        final exponent = 1.0;
        
        // Act
        final result = math.exp(exponent);
        
        // Assert
        expect(result, closeTo(math.e, 0.0001));
      });
    });

    group('Константы', () {
      test('Число π: π ≈ 3.14159', () {
        // Act
        final pi = math.pi;
        
        // Assert
        expect(pi, closeTo(3.141592653589793, 0.0001));
      });

      test('Число e: e ≈ 2.71828', () {
        // Act
        final e = math.e;
        
        // Assert
        expect(e, closeTo(2.718281828459045, 0.0001));
      });

      test('Выражение с π: π × 2 ≈ 6.28318', () {
        // Act
        final result = math.pi * 2;
        
        // Assert
        expect(result, closeTo(6.283185307179586, 0.0001));
      });
    });

    group('Граничные случаи', () {
      test('Деление на ноль должно возвращать Infinity', () {
        // Arrange
        final a = 5.0;
        final b = 0.0;
        
        // Act
        final result = a / b;
        
        // Assert
        expect(result, double.infinity);
      });

      test('Отрицательные числа: -5 + 3 = -2', () {
        // Arrange
        final a = -5.0;
        final b = 3.0;
        
        // Act
        final result = a + b;
        
        // Assert
        expect(result, -2.0);
      });

      test('Десятичные числа: 3.14 + 2.86 = 6', () {
        // Arrange
        final a = 3.14;
        final b = 2.86;
        
        // Act
        final result = a + b;
        
        // Assert
        expect(result, closeTo(6.0, 0.0001));
      });

      test('Очень большие числа', () {
        // Arrange
        final a = 1e10;
        final b = 1e10;
        
        // Act
        final result = a + b;
        
        // Assert
        expect(result, 2e10);
      });

      test('Очень маленькие числа', () {
        // Arrange
        final a = 1e-10;
        final b = 1e-10;
        
        // Act
        final result = a + b;
        
        // Assert
        expect(result, 2e-10);
      });
    });

    group('Тригонометрические функции (в радианах)', () {
      test('sin(π/2) = 1', () {
        // Arrange
        final angle = math.pi / 2;
        
        // Act
        final result = math.sin(angle);
        
        // Assert
        expect(result, closeTo(1.0, 0.0001));
      });

      test('cos(π) = -1', () {
        // Arrange
        final angle = math.pi;
        
        // Act
        final result = math.cos(angle);
        
        // Assert
        expect(result, closeTo(-1.0, 0.0001));
      });

      test('tan(π/4) = 1', () {
        // Arrange
        final angle = math.pi / 4;
        
        // Act
        final result = math.tan(angle);
        
        // Assert
        expect(result, closeTo(1.0, 0.0001));
      });
    });

    group('Обратные тригонометрические функции', () {
      test('arcsin(1) = π/2', () {
        // Arrange
        final value = 1.0;
        
        // Act
        final result = math.asin(value);
        
        // Assert
        expect(result, closeTo(math.pi / 2, 0.0001));
      });

      test('arccos(0) = π/2', () {
        // Arrange
        final value = 0.0;
        
        // Act
        final result = math.acos(value);
        
        // Assert
        expect(result, closeTo(math.pi / 2, 0.0001));
      });

      test('arctan(1) = π/4', () {
        // Arrange
        final value = 1.0;
        
        // Act
        final result = math.atan(value);
        
        // Assert
        expect(result, closeTo(math.pi / 4, 0.0001));
      });
    });
  });
}
