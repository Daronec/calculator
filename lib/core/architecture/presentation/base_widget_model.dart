import 'package:calc/common/utils/snack_queue/presentation/snack_message_type.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_queue_controller.dart';
import 'package:calc/core/failures/api_failure.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/l10n/app_localizations_x.dart';

import 'package:calc/uikit/buttons/app_button_scheme.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/sizes/app_sizes_scheme.dart';
import 'package:calc/uikit/text/app_text_scheme.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

/// Typedef для кастомной обработки снеков.
typedef CustomErrorHandler = void Function()?;

/// Базовый интерфейс для всех [WidgetModel]ей.
// ignore: prefer-match-file-name
abstract interface class IBaseWidgetModel implements IWidgetModel {
  /// Локализация.
  AppLocalizations get l10n;

  /// Цветовая схема.
  AppColorScheme get colorScheme;

  /// Схема шрифтов.
  AppTextScheme get textScheme;

  /// Схема кнопок.
  AppButtonScheme get buttonScheme;

  /// Схема размеров.
  AppSizesScheme get sizesScheme;

  /// [ThemeData].
  ThemeData get themeData;
}

/// Базовый класс для всех [WidgetModel]ей.
abstract class BaseWidgetModel<W extends ElementaryWidget, M extends ElementaryModel> extends WidgetModel<W, M>
    implements IBaseWidgetModel {
  final SnackQueueController _snackController;

  /// Сервис для отображения снеков.
  @protected
  SnackQueueController get snackController => _snackController;

  @override
  AppColorScheme get colorScheme => context.appColorScheme;

  @override
  AppTextScheme get textScheme => context.appTextScheme;

  @override
  AppButtonScheme get buttonScheme => context.appButtonScheme;

  @override
  AppSizesScheme get sizesScheme => context.appSizesScheme;

  @override
  ThemeData get themeData => Theme.of(context);

  @override
  AppLocalizations get l10n => context.l10n;

  /// Создать экземпляр [BaseWidgetModel].
  BaseWidgetModel(super._model, {required SnackQueueController snackController}) : _snackController = snackController;

  @override
  void onErrorHandle(Object error) {
    switch (error) {
      case NoInternetFailure():
        _showSnack(message: 'Отсутствует интернет-соединение');
      case TimeoutFailure():
        _showSnack(message: 'превышен лимит ожидания');
      case ServerInternalFailure():
        _showSnack(message: 'Что-то пошло не так');
      case ApiFailure():
        String? snackMessage;

        _showSnack(message: snackMessage ?? 'Что-то пошло не так');
    }

    super.onErrorHandle(error);
  }

  /// Показать снек с сообщением.
  void _showSnack({required String message, SnackMessageType? messageType}) {
    _snackController.addSnack(message, messageType: messageType ?? SnackMessageType.error);
  }
}

/// Extension for [BuildContext].
extension AdaptiveExt on BuildContext {
  /// Is current device display desktop format.
  bool get isDesktop {
    final screenSize = MediaQuery.sizeOf(this);

    final appSizes = Theme.of(this).extension<AppSizesScheme>();

    return screenSize.width > (appSizes?.mobileWidth ?? AppSizes.kMobileWidth);
  }
}
