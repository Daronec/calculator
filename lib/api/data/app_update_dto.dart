import 'package:calc/api/utils/dto_utils.dart';
import 'package:json_annotation/json_annotation.dart';

part 'app_update_dto.g.dart';

/// {@template UpdateDto}
/// Update data for the app from
/// remote configuration service.
/// {@endtemplate}
@JsonSerializable(includeIfNull: false)
class AppUpdateDto {
  /// Minimum allowed version.
  ///
  /// If current version of the app is lower,
  /// then force update is conducted.
  @JsonKey(name: 'minVersion', readValue: DtoUtils.readString)
  final String? minVersion;

  /// Actual version.
  ///
  /// Represents last version published in app stores.
  ///
  /// If current version of the app is lower,
  /// then soft update popup is shown.
  @JsonKey(name: 'actualVersion', readValue: DtoUtils.readString)
  final String? actualVersion;

  /// Link leading to stores.
  @JsonKey(name: 'appLink', readValue: DtoUtils.readString)
  final String? appLink;

  /// {@macro UpdateDto}
  const AppUpdateDto({
    required this.minVersion,
    required this.actualVersion,
    required this.appLink,
  });

  /// Factory from JSON.
  factory AppUpdateDto.fromJson(Map<String, dynamic> json) =>
      _$AppUpdateDtoFromJson(json);

  /// To JSON method.
  Map<String, dynamic> toJson() => _$AppUpdateDtoToJson(this);
}
