import 'package:calc/features/app/domain/entities/measurement_system.dart';
import 'package:calc/persistence/storage/measurement_settings_storage.dart';

/// {@template measurement_settings_service.class}
/// Сервис для работы с настройками единиц измерения.
/// {@endtemplate}
class MeasurementSettingsService {
  final MeasurementSettingsStorage _storage;

  /// {@macro measurement_settings_service.class}
  MeasurementSettingsService(this._storage);

  /// Получить текущую систему единиц измерения
  Future<MeasurementSystem> getCurrentMeasurementSystem() async {
    final systemString = await _storage.getMeasurementSystem();
    return MeasurementSystem.values.firstWhere(
      (system) => system.name == systemString,
      orElse: () => MeasurementSystem.metric, // По умолчанию метрическая система
    );
  }

  /// Установить систему единиц измерения
  Future<void> setMeasurementSystem(MeasurementSystem system) async {
    await _storage.setMeasurementSystem(system.name);
  }

  /// Получить все доступные системы единиц измерения
  List<MeasurementSystem> getAvailableMeasurementSystems() {
    return MeasurementSystem.values;
  }
}