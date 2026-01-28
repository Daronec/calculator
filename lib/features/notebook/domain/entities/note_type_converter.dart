import 'package:json_annotation/json_annotation.dart';
import 'note_type.dart';

/// Конвертер для сериализации [NoteType] в JSON.
class NoteTypeConverter implements JsonConverter<NoteType, String> {
  /// {@macro note_type_converter.class}
  const NoteTypeConverter();

  @override
  NoteType fromJson(String json) {
    return NoteType.values.firstWhere(
      (e) => e.name == json,
      orElse: () => NoteType.todo,
    );
  }

  @override
  String toJson(NoteType object) {
    return object.name;
  }
}

