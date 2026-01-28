// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'constants_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConstantsDto _$ConstantsDtoFromJson(Map<String, dynamic> json) => ConstantsDto(
      supportLink: DtoUtils.readString(json, 'support_link') as String?,
    );

Map<String, dynamic> _$ConstantsDtoToJson(ConstantsDto instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('support_link', instance.supportLink);
  return val;
}
