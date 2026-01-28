// ignore_for_file: avoid-non-null-assertion, prefer-correct-callback-field-name
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:theme_tailor_annotation/theme_tailor_annotation.dart';

part 'app_text_scheme.tailor.dart';

/// App text style scheme.
@TailorMixin(themeGetter: ThemeGetter.onBuildContext)
class AppTextScheme extends ThemeExtension<AppTextScheme> with _$AppTextSchemeTailorMixin {
  @override
  final TextStyle t40Bold;

  @override
  final TextStyle tSemibold40;

  @override
  final TextStyle t40;

  @override
  final TextStyle t32Bold;

  @override
  final TextStyle tSemibold32;

  @override
  final TextStyle t32;

  @override
  final TextStyle t28Bold;

  @override
  final TextStyle t28;

  @override
  final TextStyle t24Bold;

  @override
  final TextStyle t24;

  @override
  final TextStyle t20Bold;

  @override
  final TextStyle t20;

  @override
  final TextStyle t18Bold;

  @override
  final TextStyle t18;

  @override
  final TextStyle t16Bold;

  @override
  final TextStyle t16Medium;

  @override
  final TextStyle t16;

  @override
  final TextStyle t16SemiBold;

  @override
  final TextStyle t14;

  @override
  final TextStyle t14Medium;

  @override
  final TextStyle t14SemiBold;

  @override
  final TextStyle t12Bold;

  @override
  final TextStyle t12Medium;

  @override
  final TextStyle t12;

  @override
  final TextStyle t11Medium;

  @override
  final TextStyle t11;

  @override
  final TextStyle t10;

  /// @nodoc.
  const AppTextScheme({
    required this.t40Bold,
    required this.tSemibold40,
    required this.t40,
    required this.t32Bold,
    required this.tSemibold32,
    required this.t32,
    required this.t28Bold,
    required this.t28,
    required this.t24Bold,
    required this.t24,
    required this.t20Bold,
    required this.t20,
    required this.t18Bold,
    required this.t18,
    required this.t16Bold,
    required this.t16Medium,
    required this.t16,
    required this.t16SemiBold,
    required this.t14,
    required this.t14Medium,
    required this.t14SemiBold,
    required this.t12Bold,
    required this.t12Medium,
    required this.t12,
    required this.t11Medium,
    required this.t11,
    required this.t10,
  });

  /// Base app text theme.
  AppTextScheme.base()
    : t40Bold = AppTextStyle.t40Bold.value,
      tSemibold40 = AppTextStyle.t40SemiBold.value,
      t40 = AppTextStyle.t40.value,
      t32Bold = AppTextStyle.t32Bold.value,
      tSemibold32 = AppTextStyle.t32SemiBold.value,
      t32 = AppTextStyle.t32.value,
      t28Bold = AppTextStyle.t28Bold.value,
      t28 = AppTextStyle.t28.value,
      t24Bold = AppTextStyle.t24Bold.value,
      t24 = AppTextStyle.t24.value,
      t20Bold = AppTextStyle.t20Bold.value,
      t20 = AppTextStyle.t20.value,
      t18Bold = AppTextStyle.t18Bold.value,
      t18 = AppTextStyle.t18.value,
      t16Bold = AppTextStyle.t16Bold.value,
      t16Medium = AppTextStyle.t16Medium.value,
      t16 = AppTextStyle.t16.value,
      t16SemiBold = AppTextStyle.t16SemiBold.value,
      t14 = AppTextStyle.t14.value,
      t14Medium = AppTextStyle.t14Medium.value,
      t14SemiBold = AppTextStyle.t14SemiBold.value,
      t12Medium = AppTextStyle.t12Medium.value,
      t12Bold = AppTextStyle.t12Bold.value,
      t12 = AppTextStyle.t12.value,
      t11Medium = AppTextStyle.t11Medium.value,
      t11 = AppTextStyle.t11.value,
      t10 = AppTextStyle.t10.value;

  /// Get [AppTextScheme] from [BuildContext].
  static AppTextScheme of(BuildContext context) => Theme.of(context).extension<AppTextScheme>()!;
}
