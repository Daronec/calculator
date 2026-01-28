// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element, unnecessary_cast

part of 'app_color_scheme.dart';

// **************************************************************************
// TailorAnnotationsGenerator
// **************************************************************************

mixin _$AppColorSchemeTailorMixin on ThemeExtension<AppColorScheme> {
  Color get white;
  Color get black;
  Color get red;
  Color get orange;
  Color get grayLight;
  Color get gray;
  Color get grayDark;
  Color get blueUltraLight;
  Color get blueLight;
  Color get blue;
  Color get blueDark;
  Color get green;

  @override
  AppColorScheme copyWith({
    Color? white,
    Color? black,
    Color? red,
    Color? orange,
    Color? grayLight,
    Color? gray,
    Color? grayDark,
    Color? blueUltraLight,
    Color? blueLight,
    Color? blue,
    Color? blueDark,
    Color? green,
  }) {
    return AppColorScheme(
      white: white ?? this.white,
      black: black ?? this.black,
      red: red ?? this.red,
      orange: orange ?? this.orange,
      grayLight: grayLight ?? this.grayLight,
      gray: gray ?? this.gray,
      grayDark: grayDark ?? this.grayDark,
      blueUltraLight: blueUltraLight ?? this.blueUltraLight,
      blueLight: blueLight ?? this.blueLight,
      blue: blue ?? this.blue,
      blueDark: blueDark ?? this.blueDark,
      green: green ?? this.green,
    );
  }

  @override
  AppColorScheme lerp(
      covariant ThemeExtension<AppColorScheme>? other, double t) {
    if (other is! AppColorScheme) return this as AppColorScheme;
    return AppColorScheme(
      white: Color.lerp(white, other.white, t)!,
      black: Color.lerp(black, other.black, t)!,
      red: Color.lerp(red, other.red, t)!,
      orange: Color.lerp(orange, other.orange, t)!,
      grayLight: Color.lerp(grayLight, other.grayLight, t)!,
      gray: Color.lerp(gray, other.gray, t)!,
      grayDark: Color.lerp(grayDark, other.grayDark, t)!,
      blueUltraLight: Color.lerp(blueUltraLight, other.blueUltraLight, t)!,
      blueLight: Color.lerp(blueLight, other.blueLight, t)!,
      blue: Color.lerp(blue, other.blue, t)!,
      blueDark: Color.lerp(blueDark, other.blueDark, t)!,
      green: Color.lerp(green, other.green, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AppColorScheme &&
            const DeepCollectionEquality().equals(white, other.white) &&
            const DeepCollectionEquality().equals(black, other.black) &&
            const DeepCollectionEquality().equals(red, other.red) &&
            const DeepCollectionEquality().equals(orange, other.orange) &&
            const DeepCollectionEquality().equals(grayLight, other.grayLight) &&
            const DeepCollectionEquality().equals(gray, other.gray) &&
            const DeepCollectionEquality().equals(grayDark, other.grayDark) &&
            const DeepCollectionEquality()
                .equals(blueUltraLight, other.blueUltraLight) &&
            const DeepCollectionEquality().equals(blueLight, other.blueLight) &&
            const DeepCollectionEquality().equals(blue, other.blue) &&
            const DeepCollectionEquality().equals(blueDark, other.blueDark) &&
            const DeepCollectionEquality().equals(green, other.green));
  }

  @override
  int get hashCode {
    return Object.hash(
      runtimeType.hashCode,
      const DeepCollectionEquality().hash(white),
      const DeepCollectionEquality().hash(black),
      const DeepCollectionEquality().hash(red),
      const DeepCollectionEquality().hash(orange),
      const DeepCollectionEquality().hash(grayLight),
      const DeepCollectionEquality().hash(gray),
      const DeepCollectionEquality().hash(grayDark),
      const DeepCollectionEquality().hash(blueUltraLight),
      const DeepCollectionEquality().hash(blueLight),
      const DeepCollectionEquality().hash(blue),
      const DeepCollectionEquality().hash(blueDark),
      const DeepCollectionEquality().hash(green),
    );
  }
}

extension AppColorSchemeBuildContext on BuildContext {
  AppColorScheme get appColorScheme =>
      Theme.of(this).extension<AppColorScheme>()!;
}
