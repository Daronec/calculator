// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Note _$NoteFromJson(Map<String, dynamic> json) => Note(
      id: json['id'] as String,
      type: const NoteTypeConverter().fromJson(json['type'] as String),
      title: json['title'] as String,
      content: json['content'] as String,
      contextKey: json['contextKey'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      color: json['color'] as String?,
      status: json['status'] == null
          ? NoteStatus.saved
          : const NoteStatusConverter().fromJson(json['status'] as String),
    );

Map<String, dynamic> _$NoteToJson(Note instance) => <String, dynamic>{
      'id': instance.id,
      'type': const NoteTypeConverter().toJson(instance.type),
      'title': instance.title,
      'content': instance.content,
      'contextKey': instance.contextKey,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'color': instance.color,
      'status': const NoteStatusConverter().toJson(instance.status),
    };
