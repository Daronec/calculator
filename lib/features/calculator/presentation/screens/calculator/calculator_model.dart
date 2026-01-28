import 'package:calc/features/app/domain/services/measurement_settings_service.dart';
import 'package:calc/features/calculator/domain/repositories/i_calculator_repository.dart';
import 'package:calc/persistence/storage/measurement_settings_storage.dart';
import 'package:elementary/elementary.dart';

/// {@template Calculator_model.class}
/// [ElementaryModel] для [CalculatorScreen].
/// {@endtemplate}
final class CalculatorModel extends ElementaryModel {
  // ignore: unused_field
  final ICalculatorRepository _repository;

  /// Сервис настроек единиц измерения
  final MeasurementSettingsService measurementSettingsService;

  /// {@macro Calculator_model.class}
  CalculatorModel({
    required ICalculatorRepository repository,
    super.errorHandler,
    MeasurementSettingsService? measurementSettingsService,
  })  : _repository = repository,
        measurementSettingsService = measurementSettingsService ??
            MeasurementSettingsService(MeasurementSettingsStorage());
}
