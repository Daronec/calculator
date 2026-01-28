import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_message_type.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/features/app/domain/entities/measurement_system.dart';
import 'package:calc/features/app/presentation/screens/measurement_settings/measurement_settings_model.dart';
import 'package:calc/features/app/presentation/screens/measurement_settings/measurement_settings_screen.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

/// DI factory for [MeasurementSettingsWM].
MeasurementSettingsWM defaultMeasurementSettingsWMFactory(BuildContext context) {
  final snackController = SnackQueueProvider.of(context);
  return MeasurementSettingsWM(
    MeasurementSettingsModel(),
    snackController: snackController,
  );
}

/// Interface for [MeasurementSettingsWM].
abstract interface class IMeasurementSettingsWM implements IBaseWidgetModel {
  /// Выбранная система единиц измерения
  ValueNotifier<MeasurementSystem> get selectedSystem;

  /// Выбрать систему единиц измерения
  void selectMeasurementSystem(MeasurementSystem system);

  /// Загрузить настройки
  void loadSettings();

  /// Вернуться назад
  void goBack();
}

/// {@template measurement_settings_wm.class}
/// [WidgetModel] for [MeasurementSettingsScreen].
/// {@endtemplate}
final class MeasurementSettingsWM extends BaseWidgetModel<MeasurementSettingsScreen, MeasurementSettingsModel> implements IMeasurementSettingsWM {

  @override
  late final ValueNotifier<MeasurementSystem> selectedSystem = ValueNotifier<MeasurementSystem>(MeasurementSystem.metric);

  /// {@macro measurement_settings_wm.class}
  MeasurementSettingsWM(
    super._model, {
    required super.snackController,
  });

  @override
  void initWidgetModel() {
    super.initWidgetModel();
    loadSettings();
  }

  @override
  void loadSettings() async {
    try {
      final system = await model.measurementSettingsService.getCurrentMeasurementSystem();
      selectedSystem.value = system;
      debugPrint('MeasurementSettingsWM: загружена система единиц: ${system.name}');
    } catch (e) {
      debugPrint('MeasurementSettingsWM: ошибка загрузки настроек: $e');
      snackController.addSnack(
        'Ошибка загрузки настроек: ${e.toString()}',
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  void selectMeasurementSystem(MeasurementSystem system) async {
    try {
      await model.measurementSettingsService.setMeasurementSystem(system);
      selectedSystem.value = system;
      debugPrint('MeasurementSettingsWM: выбрана система единиц: ${system.name}');
      
      snackController.addSnack(
        'Система единиц изменена на ${system.name}',
        messageType: SnackMessageType.success,
      );
    } catch (e) {
      debugPrint('MeasurementSettingsWM: ошибка сохранения настроек: $e');
      snackController.addSnack(
        'Ошибка сохранения настроек: ${e.toString()}',
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  void goBack() {
    debugPrint('MeasurementSettingsWM: возвращаемся назад');
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    selectedSystem.dispose();
    super.dispose();
  }
}
