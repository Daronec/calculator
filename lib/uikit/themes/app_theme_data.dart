import 'package:calc/uikit/buttons/app_button_scheme.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/sizes/app_sizes_scheme.dart';
import 'package:calc/uikit/text/app_text_scheme.dart';
import 'package:flutter/material.dart';

const _borderRadius = BorderRadius.all(Radius.circular(16));

/// Class of the app themes data.
abstract class AppThemeData {
  /// Light theme configuration.
  static final lightTheme = ThemeData(
    extensions: [_lightColorScheme, _textScheme, _buttonScheme, _sizesScheme],
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: _textScheme.t16.copyWith(color: _lightColorScheme.black),
      floatingLabelStyle: _textScheme.t12.copyWith(color: _lightColorScheme.black),
      hintStyle: _textScheme.t16.copyWith(color: _lightColorScheme.black),
      errorStyle: _textScheme.t12.copyWith(color: _lightColorScheme.red),
      errorMaxLines: 2,
      iconColor: _lightColorScheme.black,
      prefixIconColor: _lightColorScheme.black,
      suffixIconColor: _lightColorScheme.black,
      filled: true,
      fillColor: _lightColorScheme.white,
      focusColor: _lightColorScheme.white,
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _lightColorScheme.red, width: 2),
        borderRadius: _borderRadius,
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _lightColorScheme.black, width: 2),
        borderRadius: _borderRadius,
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _lightColorScheme.blue, width: 2),
        borderRadius: _borderRadius,
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _lightColorScheme.gray),
        borderRadius: _borderRadius,
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _lightColorScheme.gray),
        borderRadius: _borderRadius,
      ),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: _lightColorScheme.gray),
        borderRadius: _borderRadius,
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        // Use PredictiveBackPageTransitionsBuilder to get the predictive back route transition!
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      },
    ),
    splashFactory: NoSplash.splashFactory,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: _lightColorScheme.blue,
      primaryContainer: _lightColorScheme.white,
      onPrimary: _lightColorScheme.white,
      secondary: _lightColorScheme.blue,
      onSecondary: _lightColorScheme.white,
      error: _lightColorScheme.red,
      onError: _lightColorScheme.white,
      surface: _lightColorScheme.white,
      onSurface: _lightColorScheme.black,
    ),
    brightness: Brightness.light,
    scaffoldBackgroundColor: _lightColorScheme.white,
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.all(_lightColorScheme.blueDark),
      visualDensity: VisualDensity.compact,
    ),
    appBarTheme: AppBarTheme(
      color: _lightColorScheme.white,
      elevation: AppSizes.double0,
      iconTheme: IconThemeData(color: _lightColorScheme.black),
      titleTextStyle: _textScheme.t16Medium.copyWith(color: _lightColorScheme.black),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: _lightColorScheme.white,
      selectedItemColor: _lightColorScheme.blue,
      unselectedItemColor: _lightColorScheme.black,
      selectedLabelStyle: _textScheme.t11,
      unselectedLabelStyle: _textScheme.t11,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: _lightColorScheme.white,
      contentTextStyle: TextStyle(color: _lightColorScheme.white),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: _lightColorScheme.blue),
    listTileTheme: ListTileThemeData(tileColor: _lightColorScheme.blueLight.withAlpha(25), ),
  );

  static final _lightColorScheme = AppColorScheme.light();
  static final _textScheme = AppTextScheme.base();
  static final _buttonScheme = AppButtonScheme.base(colorScheme: _lightColorScheme, textScheme: _textScheme);
  static final _sizesScheme = AppSizesScheme.base();
}
