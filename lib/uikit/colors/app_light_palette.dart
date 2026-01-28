// ignore_for_file: public_member_api_docs

import 'dart:ui';

/// App light colors.
enum AppLightPalette {
  white(Color(0xFFFFFFFF)),
  black(Color(0xFF080808)),
  blueUltraLight(Color(0xFFf1f8ff)),
  blueLight(Color(0xFF7DA7D2)),
  blue(Color(0xFF1D8DFC)),
  blueDark(Color(0xFF082B4E)),
  red(Color(0xFFCC5454)),
  orange(Color(0xFFFD7A1D)),
  gray(Color(0xFFC6C6C6)),
  grayDark(Color(0x66000000)),
  grayLight(Color(0xFFE8F4FF)),
  green(Color(0xFF36B966));

  /// Color value.
  final Color value;

  const AppLightPalette(this.value);
}
