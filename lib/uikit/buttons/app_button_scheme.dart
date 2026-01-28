import 'package:flutter/material.dart';
import 'package:calc/uikit/buttons/app_button_configurations.dart';
import 'package:calc/uikit/buttons/app_button_style.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/text/app_text_scheme.dart';
import 'package:theme_tailor_annotation/theme_tailor_annotation.dart';

part 'app_button_scheme.tailor.dart';

/// App button styles.
///
/// This extension is in sync with base [ThemeData] and [AppButtonScheme].
///
/// Use case:
///
/// ```dart
/// final buttonScheme = AppButtonScheme.of(context);
///
/// return
/// ```
@immutable
@TailorMixin(themeGetter: ThemeGetter.onBuildContext)
class AppButtonScheme extends ThemeExtension<AppButtonScheme>
    with _$AppButtonSchemeTailorMixin {
  @override
  final ButtonStyle primaryLarge;

  @override
  final ButtonStyle primaryMedium;

  @override
  final ButtonStyle primarySmall;

  @override
  final ButtonStyle transparentLarge;

  @override
  final ButtonStyle transparentMedium;

  @override
  final ButtonStyle transparentSmall;

  @override
  final ButtonStyle orangeLarge;

  @override
  final ButtonStyle orangeMedium;

  @override
  final ButtonStyle orangeSmall;

  @override
  final ButtonStyle iconSmall;

  @override
  final ButtonStyle primaryIcon;

  @override
  final ButtonStyle iconMedium;

  @override
  final ButtonStyle iconLarge;

  @override
  final ButtonStyle highlightedIconSmall;

  @override
  final ButtonStyle highlightedIconMedium;

  @override
  final ButtonStyle highlightedIconLarge;

  /// @nodoc.
  const AppButtonScheme({
    required this.primaryLarge,
    required this.primaryMedium,
    required this.primarySmall,
    required this.transparentLarge,
    required this.transparentMedium,
    required this.transparentSmall,
    required this.orangeLarge,
    required this.orangeMedium,
    required this.orangeSmall,
    required this.primaryIcon,
    required this.iconSmall,
    required this.iconMedium,
    required this.iconLarge,
    required this.highlightedIconSmall,
    required this.highlightedIconMedium,
    required this.highlightedIconLarge,
  });

  /// @nodoc.
  factory AppButtonScheme.base({
    required AppColorScheme colorScheme,
    required AppTextScheme textScheme,
  }) {
    return AppButtonScheme(
      primaryLarge: AppButtonStyle.primary(
        colorScheme: colorScheme,
        textScheme: textScheme,
        size: AppButtonSize.large,
      ),
      primaryMedium: AppButtonStyle.primary(
        colorScheme: colorScheme,
        textScheme: textScheme,
        size: AppButtonSize.medium,
      ),
      primarySmall: AppButtonStyle.primary(
        colorScheme: colorScheme,
        textScheme: textScheme,
        size: AppButtonSize.small,
      ),
      transparentLarge: AppButtonStyle.transparent(
        colorScheme: colorScheme,
        textScheme: textScheme,
        size: AppButtonSize.large,
      ),
      transparentMedium: AppButtonStyle.transparent(
        colorScheme: colorScheme,
        textScheme: textScheme,
        size: AppButtonSize.medium,
      ),
      transparentSmall: AppButtonStyle.transparent(
        colorScheme: colorScheme,
        textScheme: textScheme,
        size: AppButtonSize.small,
      ),
      orangeLarge: AppButtonStyle.orange(
        colorScheme: colorScheme,
        textScheme: textScheme,
        size: AppButtonSize.large,
      ),
      orangeMedium: AppButtonStyle.orange(
        colorScheme: colorScheme,
        textScheme: textScheme,
        size: AppButtonSize.medium,
      ),
      orangeSmall: AppButtonStyle.orange(
        colorScheme: colorScheme,
        textScheme: textScheme,
        size: AppButtonSize.small,
      ),
      primaryIcon: AppButtonStyle.primaryIcon(colorScheme: colorScheme),
      iconSmall: AppButtonStyle.icon(
        colorScheme: colorScheme,
        size: AppButtonSize.small,
      ),
      iconMedium: AppButtonStyle.icon(
        colorScheme: colorScheme,
        size: AppButtonSize.medium,
      ),
      iconLarge: AppButtonStyle.icon(
        colorScheme: colorScheme,
        size: AppButtonSize.large,
      ),
      highlightedIconSmall: AppButtonStyle.highlitedIcon(
        colorScheme: colorScheme,
        size: AppButtonSize.small,
      ),
      highlightedIconMedium: AppButtonStyle.highlitedIcon(
        colorScheme: colorScheme,
        size: AppButtonSize.medium,
      ),
      highlightedIconLarge: AppButtonStyle.highlitedIcon(
        colorScheme: colorScheme,
        size: AppButtonSize.large,
      ),
    );
  }

  /// @nodoc.
  static AppButtonScheme of(BuildContext context) => context.appButtonScheme;

  @override
  AppButtonScheme lerp(
    covariant ThemeExtension<AppButtonScheme>? other,
    double t,
  ) {
    if (other is! AppButtonScheme) return this;

    return AppButtonScheme(
      primaryLarge:
          ButtonStyle.lerp(primaryLarge, other.primaryLarge, t) ?? primaryLarge,
      primaryMedium:
          ButtonStyle.lerp(primaryMedium, other.primaryMedium, t) ??
          primaryMedium,
      primarySmall:
          ButtonStyle.lerp(primarySmall, other.primarySmall, t) ?? primarySmall,
      transparentLarge:
          ButtonStyle.lerp(transparentLarge, other.transparentLarge, t) ??
          transparentLarge,
      transparentMedium:
          ButtonStyle.lerp(transparentMedium, other.transparentMedium, t) ??
          transparentMedium,
      transparentSmall:
          ButtonStyle.lerp(transparentSmall, other.transparentSmall, t) ??
          transparentSmall,
      orangeLarge:
          ButtonStyle.lerp(orangeLarge, other.orangeLarge, t) ?? orangeLarge,
      orangeMedium:
          ButtonStyle.lerp(orangeMedium, other.orangeMedium, t) ?? orangeMedium,
      orangeSmall:
          ButtonStyle.lerp(orangeSmall, other.orangeSmall, t) ?? orangeSmall,
      primaryIcon:
          ButtonStyle.lerp(primaryIcon, other.primaryIcon, t) ?? primaryIcon,
      iconSmall: ButtonStyle.lerp(iconSmall, other.iconSmall, t) ?? iconSmall,
      iconMedium:
          ButtonStyle.lerp(iconMedium, other.iconMedium, t) ?? iconMedium,
      iconLarge: ButtonStyle.lerp(iconLarge, other.iconLarge, t) ?? iconLarge,
      highlightedIconSmall:
          ButtonStyle.lerp(
            highlightedIconSmall,
            other.highlightedIconSmall,
            t,
          ) ??
          highlightedIconSmall,
      highlightedIconMedium:
          ButtonStyle.lerp(
            highlightedIconMedium,
            other.highlightedIconMedium,
            t,
          ) ??
          highlightedIconMedium,
      highlightedIconLarge:
          ButtonStyle.lerp(
            highlightedIconLarge,
            other.highlightedIconLarge,
            t,
          ) ??
          highlightedIconLarge,
    );
  }
}
