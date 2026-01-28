import 'package:json_annotation/json_annotation.dart';
import 'note_status.dart';

/// {@template note_status_converter.class}
/// Конвертер для сериализации [NoteStatus] в JSON.
/// {@endtemplate}
class NoteStatusConverter implements JsonConverter<NoteStatus, String> {
  const NoteStatusConverter();

  @override
  NoteStatus fromJson(String json) {
    switch (json) {
      case 'draft':
        return NoteStatus.draft;
      case 'saved':
        return NoteStatus.saved;
      default:
        // Для обратной совместимости: если статус не указан, считаем saved
        return NoteStatus.saved;
    }
  }

  @override
  String toJson(NoteStatus object) {
    switch (object) {
      case NoteStatus.draft:
        return 'draft';
      case NoteStatus.saved:
        return 'saved';
    }
  }
}
