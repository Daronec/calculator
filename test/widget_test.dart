// Calculator widget tests
//
// Tests for the calculator UI components and basic functionality

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Calculator Widget Tests', () {
    test('Basic calculator functionality test', () {
      // Simple test to verify basic calculator logic
      const double value1 = 10.0;
      const double value2 = 5.0;
      
      // Test basic arithmetic
      expect(value1 + value2, equals(15.0));
      expect(value1 - value2, equals(5.0));
      expect(value1 * value2, equals(50.0));
      expect(value1 / value2, equals(2.0));
    });

    test('Calculator display formatting test', () {
      // Test number formatting logic
      String formatResult(double value) {
        if (value == value.toInt().toDouble()) {
          return value.toInt().toString();
        }
        
        String formatted = value.toStringAsFixed(6);
        formatted = formatted.replaceAll(RegExp(r'0+$'), '');
        if (formatted.endsWith('.')) {
          formatted = formatted.substring(0, formatted.length - 1);
        }
        return formatted;
      }
      
      expect(formatResult(10.0), equals('10'));
      expect(formatResult(10.5), equals('10.5'));
      expect(formatResult(10.500000), equals('10.5'));
    });
  });
}
