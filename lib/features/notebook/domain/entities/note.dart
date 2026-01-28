import 'package:json_annotation/json_annotation.dart';
import 'note_status.dart';
import 'note_status_converter.dart';
import 'note_type.dart';
import 'note_type_converter.dart';

part 'note.g.dart';

/// {@template note.class}
/// Заметка в блокноте.
/// 
/// Это осмысленный объект, который:
/// - знает что она такое (type)
/// - знает к чему относится (contextKey)
/// - живёт дольше, чем текущая сессия
/// {@endtemplate}
@JsonSerializable()
final class Note {
  /// Уникальный идентификатор заметки.
  final String id;

  /// Тип заметки (todo, question, constraint, decision, ux).
  /// 
  /// Определяет семантику заметки и её роль в рабочем процессе.
  @NoteTypeConverter()
  final NoteType type;

  /// Заголовок заметки.
  final String title;

  /// Содержимое заметки.
  final String content;

  /// К чему относится заметка.
  /// 
  /// Примеры: 'pipe', 'material', 'pressure_calc', 'context_zone', 'hydraulics'.
  /// Используется для контекстной фильтрации заметок.
  final String? contextKey;

  /// Время создания заметки.
  final DateTime createdAt;

  /// Время последнего изменения заметки.
  final DateTime updatedAt;

  /// Цвет заметки (hex код).
  /// 
  /// Опционально для обратной совместимости.
  /// Если не указан, используется цвет по умолчанию для типа заметки.
  final String? color;

  /// Статус заметки (draft или saved).
  /// 
  /// Draft - автоматически сохранённая версия.
  /// Saved - окончательно сохранённая версия.
  @NoteStatusConverter()
  final NoteStatus status;

  /// {@macro note.class}
  const Note({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    this.contextKey,
    required this.createdAt,
    required this.updatedAt,
    this.color,
    this.status = NoteStatus.saved,
  });

  /// Создает [Note] из JSON.
  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);

  /// Преобразует [Note] в JSON.
  Map<String, dynamic> toJson() => _$NoteToJson(this);

  /// Создает новую заметку с уникальным ID и текущим временем.
  factory Note.create({
    required NoteType type,
    required String title,
    required String content,
    String? contextKey,
    String? color,
    NoteStatus status = NoteStatus.draft,
  }) {
    final now = DateTime.now();
    return Note(
      id: now.millisecondsSinceEpoch.toString(),
      type: type,
      title: title,
      content: content,
      contextKey: contextKey,
      createdAt: now,
      updatedAt: now,
      color: color,
      status: status,
    );
  }

  /// Создает копию заметки с обновленными полями.
  Note copyWith({
    NoteType? type,
    String? title,
    String? content,
    String? contextKey,
    DateTime? updatedAt,
    String? color,
    NoteStatus? status,
  }) {
    return Note(
      id: id,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      contextKey: contextKey ?? this.contextKey,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      color: color ?? this.color,
      status: status ?? this.status,
    );
  }
}
