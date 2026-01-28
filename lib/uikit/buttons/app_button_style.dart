// ignore_for_file: avoid-long-records, move-records-to-typedefs

import 'package:calc/uikit/buttons/app_button_configurations.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/text/app_text_scheme.dart';
import 'package:flutter/material.dart';

/// {@template app_button_style}
/// Стиль кнопки.
/// {@endtemplate}
class AppButtonStyle extends ButtonStyle {
  /// Цвет кнопки в обычном состоянии.
  final Color buttonColor;

  /// Цвет кнопки при наведении.
  final Color buttonHoverColor;

  /// Цвет кнопки при нажатии.
  final Color buttonPressedColor;

  /// Цвет кнопки в отключенном состоянии.
  final Color buttonDisabledColor;

  /// Цвет кнопки при фокусе.
  final Color buttonFocusColor;

  /// Цвет текста в обычном состоянии.
  final Color textColor;

  /// Цвет текста в отключенном состоянии.
  final Color textDisabledColor;

  /// Цвет текста при фокусе.
  final Color textFocusColor;

  @override
  WidgetStateColor get backgroundColor => WidgetStateColor.resolveWith((state) {
    if (state.contains(WidgetState.disabled)) {
      return buttonDisabledColor;
    }

    return buttonColor;
  });

  @override
  WidgetStateColor get overlayColor => WidgetStateColor.resolveWith((state) {
    if (state.contains(WidgetState.pressed)) {
      return buttonPressedColor;
    } else if (state.contains(WidgetState.focused)) {
      return buttonFocusColor;
    } else if (state.contains(WidgetState.hovered)) {
      return buttonHoverColor;
    }

    return Colors.transparent;
  });

  @override
  WidgetStateColor get foregroundColor => WidgetStateColor.resolveWith((state) {
    if (state.contains(WidgetState.disabled)) {
      return textDisabledColor;
    } else if (state.contains(WidgetState.hovered)) {
      return textColor;
    } else if (state.contains(WidgetState.focused)) {
      return textFocusColor;
    }

    return textColor;
  });

  @override
  WidgetStateColor get iconColor => foregroundColor;

  /// {@macro app_button_style}
  AppButtonStyle({
    required this.buttonColor,
    required this.buttonHoverColor,
    required this.buttonPressedColor,
    required this.buttonDisabledColor,
    required this.buttonFocusColor,
    required this.textColor,
    required this.textDisabledColor,
    required this.textFocusColor,
    required super.minimumSize,
    TextStyle? textStyle,
    EdgeInsetsGeometry? padding,
    super.fixedSize,
    WidgetStateProperty<OutlinedBorder?>? shape,
    super.iconSize,
  }) : super(
         animationDuration: kThemeChangeDuration,
         enableFeedback: true,
         alignment: Alignment.center,
         splashFactory: NoSplash.splashFactory,
         elevation: WidgetStateProperty.all(0),
         shadowColor: WidgetStateProperty.all(Colors.transparent),
         textStyle: WidgetStateProperty.all(textStyle),
         padding: WidgetStateProperty.all(padding),
         shape: shape ?? WidgetStateProperty.all(const RoundedRectangleBorder(borderRadius: AppSizes.borderRadius16)),
       );

  /// Создать стиль для первичной кнопки.
  factory AppButtonStyle.primary({
    required AppColorScheme colorScheme,
    required AppTextScheme textScheme,
    required AppButtonSize size,
  }) {
    final (:padding, :textStyle, :buttonSize, :circularRadius) = _configureSize(textScheme: textScheme, size: size);

    return AppButtonStyle(
      buttonColor: colorScheme.blue,
      buttonHoverColor: colorScheme.blue,
      buttonPressedColor: colorScheme.blue,
      buttonDisabledColor: colorScheme.gray,
      buttonFocusColor: colorScheme.blue,
      textColor: colorScheme.white,
      textDisabledColor: colorScheme.black,
      textFocusColor: colorScheme.white,
      minimumSize: WidgetStateProperty.all(buttonSize),
      textStyle: textStyle,
      padding: padding,
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(circularRadius))),
      ),
    );
  }

  /// Создать стиль для первичной кнопки.
  factory AppButtonStyle.icon({required AppColorScheme colorScheme, required AppButtonSize size}) {
    final (:buttonSize, :iconSize, :circularRadius) = _configureIconSize(size: size);

    return AppButtonStyle(
      buttonColor: Colors.transparent,
      buttonHoverColor: colorScheme.gray,
      buttonPressedColor: colorScheme.gray,
      buttonDisabledColor: Colors.transparent,
      buttonFocusColor: colorScheme.gray,
      textColor: colorScheme.black,
      textDisabledColor: colorScheme.black,
      textFocusColor: colorScheme.black,
      minimumSize: WidgetStateProperty.all(buttonSize),
      padding: const EdgeInsets.all(AppSizes.double8),
      fixedSize: WidgetStateProperty.all(buttonSize),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(circularRadius))),
      ),
      iconSize: WidgetStateProperty.all(iconSize),
    );
  }

  /// Создать стиль для первичной кнопки.
  factory AppButtonStyle.primaryIcon({required AppColorScheme colorScheme}) {
    final (:buttonSize, :iconSize, :circularRadius) = _configureIconSize(size: AppButtonSize.large);

    return AppButtonStyle(
      buttonColor: colorScheme.blue,
      buttonHoverColor: colorScheme.blue,
      buttonPressedColor: colorScheme.blue,
      buttonDisabledColor: Colors.transparent,
      buttonFocusColor: colorScheme.blue,
      textColor: colorScheme.white,
      textDisabledColor: colorScheme.gray,
      textFocusColor: colorScheme.white,
      minimumSize: WidgetStateProperty.all(buttonSize),
      padding: EdgeInsets.zero,
      fixedSize: WidgetStateProperty.all(buttonSize),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(circularRadius))),
      ),
      iconSize: WidgetStateProperty.all(iconSize),
    );
  }

  /// Создать стиль для первичной кнопки.
  factory AppButtonStyle.highlitedIcon({required AppColorScheme colorScheme, required AppButtonSize size}) {
    final (:buttonSize, :iconSize, :circularRadius) = _configureIconSize(size: size);

    return AppButtonStyle(
      buttonColor: colorScheme.gray,
      buttonHoverColor: colorScheme.gray,
      buttonPressedColor: colorScheme.gray,
      buttonDisabledColor: Colors.transparent,
      buttonFocusColor: colorScheme.gray,
      textColor: colorScheme.black,
      textDisabledColor: colorScheme.black,
      textFocusColor: colorScheme.black,
      minimumSize: WidgetStateProperty.all(buttonSize),
      padding: EdgeInsets.zero,
      fixedSize: WidgetStateProperty.all(buttonSize),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(circularRadius))),
      ),
      iconSize: WidgetStateProperty.all(iconSize),
    );
  }

  /// Создать стиль для черной кнопки.
  factory AppButtonStyle.orange({
    required AppColorScheme colorScheme,
    required AppTextScheme textScheme,
    required AppButtonSize size,
  }) {
    final (:padding, :textStyle, :buttonSize, :circularRadius) = _configureSize(textScheme: textScheme, size: size);

    return AppButtonStyle(
      buttonColor: colorScheme.orange,
      buttonHoverColor: colorScheme.orange,
      buttonPressedColor: colorScheme.orange,
      buttonDisabledColor: colorScheme.gray,
      buttonFocusColor: colorScheme.orange,
      textColor: colorScheme.white,
      textDisabledColor: colorScheme.orange,
      textFocusColor: colorScheme.white,
      minimumSize: WidgetStateProperty.all(buttonSize),
      textStyle: textStyle,
      padding: padding,
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(circularRadius))),
      ),
    );
  }

  /// Create a style for the white button.
  factory AppButtonStyle.white({required AppColorScheme colorScheme, required AppTextScheme textScheme}) {
    return AppButtonStyle(
      buttonColor: colorScheme.white,
      buttonHoverColor: colorScheme.white,
      buttonPressedColor: colorScheme.white,
      buttonDisabledColor: colorScheme.gray,
      buttonFocusColor: colorScheme.white,
      textColor: colorScheme.black,
      textDisabledColor: colorScheme.black,
      textFocusColor: colorScheme.black,
      minimumSize: WidgetStateProperty.all(const Size(double.infinity, AppSizes.double32)),
      textStyle: textScheme.t16.copyWith(height: 1.1),
      padding: const EdgeInsets.symmetric(vertical: AppSizes.double2, horizontal: AppSizes.double16),
    );
  }

  /// Создать стиль для прозрачной кнопки.
  factory AppButtonStyle.transparent({
    required AppColorScheme colorScheme,
    required AppTextScheme textScheme,
    required AppButtonSize size,
  }) {
    final (:padding, :textStyle, :buttonSize, :circularRadius) = _configureSize(textScheme: textScheme, size: size);

    return AppButtonStyle(
      buttonColor: Colors.transparent,
      buttonHoverColor: Colors.transparent,
      buttonPressedColor: colorScheme.blue,
      buttonDisabledColor: Colors.transparent,
      buttonFocusColor: Colors.transparent,
      textColor: colorScheme.blue,
      textDisabledColor: colorScheme.black,
      textFocusColor: colorScheme.blue,
      minimumSize: WidgetStateProperty.all(buttonSize),
      textStyle: textStyle,
      padding: padding,
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(circularRadius))),
      ),
    );
  }

  static ({EdgeInsetsGeometry padding, TextStyle textStyle, Size buttonSize, double circularRadius}) _configureSize({
    required AppTextScheme textScheme,
    required AppButtonSize size,
  }) {
    return (
      padding: switch (size) {
        AppButtonSize.small => const EdgeInsets.symmetric(vertical: AppSizes.double4, horizontal: AppSizes.double16),
        AppButtonSize.medium ||
        AppButtonSize.large => const EdgeInsets.symmetric(vertical: AppSizes.double16, horizontal: AppSizes.double32),
      },
      textStyle: switch (size) {
        AppButtonSize.large => textScheme.t20Bold,
        AppButtonSize.medium => textScheme.t20,
        AppButtonSize.small => textScheme.t16,
      }.copyWith(height: 1),
      buttonSize: switch (size) {
        AppButtonSize.small => const Size(0, AppSizes.double40),
        AppButtonSize.medium => const Size(0, AppSizes.double48),
        AppButtonSize.large => const Size(0, AppSizes.double64),
      },
      circularRadius: switch (size) {
        AppButtonSize.small => AppSizes.double10,
        AppButtonSize.medium => AppSizes.double16,
        AppButtonSize.large => AppSizes.double16,
      },
    );
  }

  static ({Size buttonSize, double iconSize, double circularRadius}) _configureIconSize({required AppButtonSize size}) {
    return (
      buttonSize: switch (size) {
        AppButtonSize.small => const Size.square(AppSizes.double32),
        AppButtonSize.medium || AppButtonSize.large => const Size.square(AppSizes.double40),
      },
      iconSize: switch (size) {
        AppButtonSize.small => AppSizes.double16,
        AppButtonSize.medium || AppButtonSize.large => AppSizes.double40,
      },
      circularRadius: switch (size) {
        AppButtonSize.small => AppSizes.double16,
        AppButtonSize.medium || AppButtonSize.large => AppSizes.double24,
      },
    );
  }
}
