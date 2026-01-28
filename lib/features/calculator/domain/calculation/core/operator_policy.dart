import 'package:calc/features/calculator/domain/calculation/core/calc_operator.dart';
import 'package:calc/features/calculator/domain/calculation/units/physical_quantity_kind.dart';

/// {@template operator_policy.class}
/// Политика допустимых операций для физических величин.
///
/// Определяет, какие операции разрешены для различных типов
/// физических величин, чтобы предотвратить физически неверные вычисления.
/// {@endtemplate}
class OperatorPolicy {
  /// Проверить, разрешена ли операция для данного типа физической величины.
  ///
  /// [op] - оператор для проверки.
  /// [kind] - тип физической величины.
  ///
  /// Возвращает true, если операция разрешена, иначе false.
  ///
  /// Правила:
  /// - **Абсолютные температуры** (temperature):
  ///   - ❌ Сложение: `T1 + T2` - физически неверно
  ///   - ✅ Вычитание: `T1 - T2 = ΔT` - разрешено
  ///   - ❌ Умножение: `T × 2` - физически неверно
  ///   - ❌ Деление: `T ÷ 2` - физически неверно
  ///
  /// - **Разности температур** (temperatureDelta):
  ///   - ✅ Все операции разрешены (ΔT - обычная величина)
  ///
  /// - **Скалярные величины** (scalar):
  ///   - ✅ Все операции разрешены
  static bool isOperatorAllowed(
    CalcOperator op,
    PhysicalQuantityKind kind,
  ) {
    if (kind == PhysicalQuantityKind.temperature) {
      // Абсолютные температуры
      switch (op) {
        case CalcOperator.add:
          return false; // T1 + T2 - физически неверно
        case CalcOperator.subtract:
          return true; // T1 - T2 = ΔT - разрешено
        case CalcOperator.multiply:
          return false; // T × 2 - физически неверно
        case CalcOperator.divide:
          return false; // T ÷ 2 - физически неверно
      }
    }

    if (kind == PhysicalQuantityKind.temperatureDelta) {
      // Разности температур - обычная величина, все операции разрешены
      return true;
    }

    // Скалярные величины - все операции разрешены
    return true;
  }

  /// Получить сообщение об ошибке для недопустимой операции.
  ///
  /// [op] - оператор.
  /// [kind] - тип физической величины.
  ///
  /// Возвращает сообщение на русском языке.
  static String? getErrorMessage(
    CalcOperator op,
    PhysicalQuantityKind kind,
  ) {
    if (!isOperatorAllowed(op, kind)) {
      if (kind == PhysicalQuantityKind.temperature) {
        switch (op) {
          case CalcOperator.add:
            return 'Сложение абсолютных температур недопустимо. '
                'Используйте разность температур (ΔT) для вычислений.';
          case CalcOperator.multiply:
            return 'Умножение абсолютных температур недопустимо.';
          case CalcOperator.divide:
            return 'Деление абсолютных температур недопустимо.';
          case CalcOperator.subtract:
            return null; // Вычитание разрешено
        }
      }
    }
    return null;
  }
}

