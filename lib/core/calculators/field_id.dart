/// {@template field_id.class}
/// Уникальный идентификатор поля ввода калькулятора.
/// 
/// Используется как ключ в Map для хранения значений полей.
/// {@endtemplate}
class FieldId {
  /// Уникальный идентификатор
  final String value;

  /// {@macro field_id.class}
  const FieldId(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FieldId &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'FieldId($value)';
}

