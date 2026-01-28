import 'package:calc/features/app/domain/services/language_settings_service.dart';
import 'package:calc/features/app/domain/services/measurement_settings_service.dart';
import 'package:calc/persistence/storage/language_settings_storage.dart';
import 'package:calc/persistence/storage/measurement_settings_storage.dart';
import 'package:elementary/elementary.dart';

/// {@template settings_model.class}
/// [ElementaryModel] for [SettingsScreen].
/// {@endtemplate}
final class SettingsModel extends ElementaryModel {
  /// Сервис для управления настройками языка
  final LanguageSettingsService languageSettingsService;

  /// Сервис для управления настройками единиц измерения
  final MeasurementSettingsService measurementSettingsService;

  /// {@macro settings_model.class}
  SettingsModel({
    super.errorHandler,
  })  : languageSettingsService = LanguageSettingsService(LanguageSettingsStorage()),
        measurementSettingsService = MeasurementSettingsService(MeasurementSettingsStorage());
}

