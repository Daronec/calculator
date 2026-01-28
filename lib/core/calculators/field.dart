import '../units/quantity.dart';
import '../units/unit.dart';
import '../units/unit_value.dart';
import 'field_id.dart';

/// {@template field_validator.class}
/// Валидатор поля.
/// 
/// Принимает значение и возвращает сообщение об ошибке или null.
/// Все валидаторы работают в базовых единицах.
/// {@endtemplate}
typedef FieldValidator = String? Function(UnitValue value);

/// {@template field.class}
/// Поле ввода калькулятора.
/// 
/// Описывает одно поле ввода с его метаданными:
/// - идентификатор
/// - метка для отображения
/// - физическая величина
/// - единица измерения по умолчанию
/// - список разрешенных единиц (опционально)
/// - обязательность поля
/// - валидаторы
/// {@endtemplate}
class Field {
  /// Уникальный идентификатор поля
  final FieldId id;

  /// Метка для отображения в UI
  final String label;

  /// Физическая величина поля
  final Quantity quantity;

  /// Единица измерения по умолчанию
  final Unit defaultUnit;

  /// Список разрешенных единиц измерения
  /// 
  /// Если null, используются все единицы для данной величины.
  final List<Unit>? allowedUnits;

  /// Обязательность поля
  final bool required;

  /// Список валидаторов
  final List<FieldValidator> validators;

  /// {@macro field.class}
  const Field({
    required this.id,
    required this.label,
    required this.quantity,
    required this.defaultUnit,
    this.allowedUnits,
    this.required = true,
    this.validators = const [],
  });
}

