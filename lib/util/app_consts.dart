import 'package:calc/features/calculator/domain/entities/calc_button_config.dart';
import 'package:calc/features/calculator/domain/entities/properties_button_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Application constants.
abstract class AppConsts {
  /// App default request timeout.
  static const timeout = Duration(seconds: 30);

  /// Domain.
  static const domain = 'api.xxx.ru';

  /// Number of pages on the main page.
  static const countCalculatorButton = 5;

  /// Duration of splash screen.
  static const kSplashScreenDuration = Duration(milliseconds: 1500);

  /// Support mail.
  static const supportLink = 'https://xxx.ru/support';

  /// Default in-app minimum version.
  static const kDefaultMinimumVersion = '1.0.0';

  /// Default in-app current version.
  static const kDefaultActualVersion = '1.0.0';

  /// Google Play store link.
  static const androidStoreLink =
      'https://play.google.com/store/apps/details?id=com.xxx.xx.app&hl=ru';

  /// App Store link.
  static const iosStoreLink = 'https://apps.apple.com/us/app/xxx/id';

  /// Returns store link based on which platform user is.
  ///
  /// Android and iOS returns [androidStoreLink] and [iosStoreLink] respectively,
  /// any other returns `null`.
  static String? get storeLink => switch (defaultTargetPlatform) {
    TargetPlatform.android => androidStoreLink,
    TargetPlatform.iOS => iosStoreLink,
    TargetPlatform.linux ||
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.fuchsia => null,
  };

  /// Default in-app onboarding version.
  static const kDefaultOnboardingVersion = '1.0.0';

  /// Правый отступ для текста калькулятора.
  static const kCalculationMainTextRightPadding = 34.0;

  /// Кнопки калькулятора.
  ///
  /// Используется [CalcButtonsTable] как единственный источник правды.
  /// Все кнопки определены в [CalcButtonsTable.all] с явными типами.
  ///
  /// **ВАЖНО:** Не редактируйте этот Map напрямую!
  /// Все изменения вносятся в [CalcButtonsTable.all].
  static final Map<int, PropertiesButtonEntity> propCalcButton =
      CalcButtonsTable.toMap();
}
