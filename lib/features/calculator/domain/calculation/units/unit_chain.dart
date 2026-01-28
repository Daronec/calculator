import 'package:calc/core/units/unit.dart';
import 'package:calc/features/calculator/domain/calculation/units/unit_operation.dart';

/// {@template unit_chain.class}
/// Цепочка операций преобразования единиц измерения.
///
/// Позволяет применять последовательность конверсий к значению.
/// Chain - одноразовый, применяется к текущему значению и затем сбрасывается.
/// {@endtemplate}
class UnitChain {
  /// Список операций конверсии
  final List<UnitOperation> _ops = [];

  /// Добавить операцию конверсии в цепочку
  void add(Unit from, Unit to) {
    _ops.add(UnitOperation(from: from, to: to));
  }

  /// Применить всю цепочку конверсий к значению.
  ///
  /// [baseValue] - значение в базовых единицах (например, метры для длины).
  /// Возвращает значение после применения всех конверсий в базовых единицах.
  ///
  /// Устаревший метод - используйте [applyFrom] для правильной работы с единицами.
  @Deprecated('Используйте applyFrom для правильной работы с единицами')
  double apply(double baseValue) {
    return baseValue; // Просто возвращаем базовое значение
  }

  /// Применить цепочку, начиная с указанной единицы.
  ///
  /// [value] - значение в единицах [startUnit].
  /// [startUnit] - единица измерения начального значения.
  /// Возвращает значение после применения всех конверсий в базовых единицах.
  ///
  /// Пример: если startUnit = meter, value = 2.0, и цепочка m → ft → in → mm,
  /// то результат будет 2.0 (метры в базовых единицах), так как все конверсии
  /// применяются последовательно, но финальное значение всегда в базовых единицах.
  double applyFrom(double value, Unit startUnit) {
    if (_ops.isEmpty) {
      // Если цепочка пуста, просто конвертируем в базовые единицы
      return startUnit.convertToBase(value);
    }

    // Конвертируем начальное значение в базовые единицы
    double v = startUnit.convertToBase(value);

    // Применяем все операции последовательно
    // Каждая операция конвертирует из from в to, но мы всегда работаем в базовых единицах
    for (final op in _ops) {
      // Конвертируем текущее значение (в базовых единицах) в единицы from
      final valueInFrom = op.from.convertFromBase(v);
      // Применяем операцию конверсии (from → to)
      final valueInTo = op.apply(valueInFrom);
      // Конвертируем результат обратно в базовые единицы для следующей операции
      v = op.to.convertToBase(valueInTo);
    }

    // Возвращаем финальное значение в базовых единицах
    return v;
  }

  /// Очистить цепочку
  void clear() => _ops.clear();

  /// Проверить, пуста ли цепочка
  bool get isEmpty => _ops.isEmpty;

  /// Получить список операций (для отладки и tape)
  List<UnitOperation> get operations => List.unmodifiable(_ops);

  @override
  String toString() {
    if (_ops.isEmpty) return 'empty';
    return _ops.map((op) => op.toString()).join(' → ');
  }
}

