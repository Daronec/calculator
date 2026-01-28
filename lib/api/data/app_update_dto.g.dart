// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_update_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppUpdateDto _$AppUpdateDtoFromJson(Map<String, dynamic> json) => AppUpdateDto(
      minVersion: DtoUtils.readString(json, 'minVersion') as String?,
      actualVersion: DtoUtils.readString(json, 'actualVersion') as String?,
      appLink: DtoUtils.readString(json, 'appLink') as String?,
    );

Map<String, dynamic> _$AppUpdateDtoToJson(AppUpdateDto instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('minVersion', instance.minVersion);
  writeNotNull('actualVersion', instance.actualVersion);
  writeNotNull('appLink', instance.appLink);
  return val;
}
