import 'package:auto_route/auto_route.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_message_type.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/features/app/presentation/screens/settings/settings_model.dart';
import 'package:calc/features/app/presentation/screens/settings/settings_screen.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// DI factory for [SettingsWM].
SettingsWM defaultSettingsWMFactory(BuildContext context) {
  final snackController = SnackQueueProvider.of(context);
  return SettingsWM(
    SettingsModel(),
    snackController: snackController,
  );
}

/// Interface for [ISettingsWM].
abstract interface class ISettingsWM implements IBaseWidgetModel {
  /// Выбранная локаль
  ValueNotifier<Locale> get selectedLocale;

  /// Выбрать локаль
  void selectLocale(Locale locale);

  /// Загрузить настройки
  void loadSettings();

  /// Получить доступные локали
  List<Locale> getAvailableLocales();

  /// Вернуться назад
  void goBack();

  /// Открыть настройки единиц измерения
  void openMeasurementSettings();
}

/// {@template settings_wm.class}
/// [WidgetModel] for [SettingsScreen].
/// {@endtemplate}
final class SettingsWM extends BaseWidgetModel<SettingsScreen, SettingsModel>
    implements ISettingsWM {
  @override
  late final ValueNotifier<Locale> selectedLocale = ValueNotifier<Locale>(const Locale('ru'));

  /// {@macro settings_wm.class}
  SettingsWM(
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
      final locale = await model.languageSettingsService.getCurrentLocale();
      selectedLocale.value = locale;
      debugPrint('SettingsWM: загружена локаль: ${locale.languageCode}');
    } catch (e) {
      debugPrint('SettingsWM: ошибка загрузки настроек: $e');
      snackController.addSnack(
        l10n.errorLoadingSettings(e.toString()),
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  void selectLocale(Locale locale) async {
    // Сохраняем router и localeNotifier до await для избежания проблем с контекстом
    final router = context.router;
    ValueNotifier<Locale?>? localeNotifier;
    try {
      localeNotifier = Provider.of<ValueNotifier<Locale?>>(context, listen: false);
    } catch (e) {
      debugPrint('SettingsWM: не удалось получить localeNotifier: $e');
    }
    
    try {
      await model.languageSettingsService.setLocale(locale);
      selectedLocale.value = locale;
      debugPrint('SettingsWM: выбрана локаль: ${locale.languageCode}');

      // Обновляем локаль через ValueNotifier для немедленного обновления App
      if (localeNotifier != null) {
        localeNotifier.value = locale;
        debugPrint('SettingsWM: обновлен localeNotifier: ${locale.languageCode}');
      }

      snackController.addSnack(
        l10n.languageChanged(locale.languageCode),
        messageType: SnackMessageType.success,
      );

      // Возвращаемся назад - локаль уже обновлена через ValueNotifier
      if (router.canPop()) {
        router.maybePop();
      }
    } catch (e) {
      debugPrint('SettingsWM: ошибка сохранения настроек: $e');
      snackController.addSnack(
        l10n.errorSavingSettings(e.toString()),
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  List<Locale> getAvailableLocales() {
    return model.languageSettingsService.getAvailableLocales();
  }

  @override
  void goBack() {
    debugPrint('SettingsWM: возвращаемся назад');
    // Возвращаем выбранную локаль для обновления App
    context.router.maybePop(selectedLocale.value);
  }

  @override
  void openMeasurementSettings() {
    debugPrint('SettingsWM: открываем настройки единиц измерения');
    context.router.push(MeasurementSettingsRoute());
  }

  @override
  void dispose() {
    selectedLocale.dispose();
    super.dispose();
  }
}

