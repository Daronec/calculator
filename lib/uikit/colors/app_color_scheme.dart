import 'package:calc/uikit/colors/app_light_palette.dart';
import 'package:flutter/material.dart';
import 'package:theme_tailor_annotation/theme_tailor_annotation.dart';

part 'app_color_scheme.tailor.dart';

/// App brand color scheme.
///
/// This extension is in sync with base [ThemeData] and [ColorScheme].
///
/// Use case:
///
/// ```dart
/// final colorScheme = AppColorScheme.of(context);
///
/// return Container(color: colorScheme.primary);
/// ```
@immutable
@TailorMixin(themeGetter: ThemeGetter.onBuildContext)
class AppColorScheme extends ThemeExtension<AppColorScheme>
    with _$AppColorSchemeTailorMixin {
  @override
  final Color white;

  @override
  final Color black;

  @override
  final Color red;

  @override
  final Color orange;

  @override
  final Color grayLight;

  @override
  final Color gray;

  @override
  final Color grayDark;

  @override
  final Color blueUltraLight;

  @override
  final Color blueLight;

  @override
  final Color blue;

  @override
  final Color blueDark;

  @override
  final Color green;

  /// @nodoc.
  const AppColorScheme({
    required this.white,
    required this.black,
    required this.red,
    required this.orange,
    required this.grayDark,
    required this.gray,
    required this.grayLight,
    required this.blueUltraLight,
    required this.blueLight,
    required this.blue,
    required this.blueDark,
    required this.green,
  });

  /// Base light theme version.
  AppColorScheme.light()
    : white = AppLightPalette.white.value,
      black = AppLightPalette.black.value,
      grayDark = AppLightPalette.grayDark.value,
      gray = AppLightPalette.gray.value,
      grayLight = AppLightPalette.grayLight.value,
      blueUltraLight = AppLightPalette.blueUltraLight.value,
      blueLight = AppLightPalette.blueLight.value,
      blue = AppLightPalette.blue.value,
      blueDark = AppLightPalette.blueDark.value,
      green = AppLightPalette.green.value,
      orange = AppLightPalette.orange.value,
      red = AppLightPalette.red.value;

  /// Get [AppColorScheme] from [BuildContext].
  static AppColorScheme of(BuildContext context) =>
      // ignore: avoid-non-null-assertion
      Theme.of(context).extension<AppColorScheme>()!;
}
