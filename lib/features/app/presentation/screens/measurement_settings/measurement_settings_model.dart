import 'package:calc/features/app/domain/services/measurement_settings_service.dart';
import 'package:calc/persistence/storage/measurement_settings_storage.dart';
import 'package:elementary/elementary.dart';

/// {@template measurement_settings_model.class}
/// [ElementaryModel] for [MeasurementSettingsScreen].
/// {@endtemplate}
final class MeasurementSettingsModel extends ElementaryModel {
  /// Сервис для управления настройками единиц измерения
  final MeasurementSettingsService measurementSettingsService;

  /// {@macro measurement_settings_model.class}
  MeasurementSettingsModel({
    super.errorHandler,
  }) : measurementSettingsService = MeasurementSettingsService(MeasurementSettingsStorage());
}
