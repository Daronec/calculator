//ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

const _fontFamily = 'SF Pro Display';

/// App text style.
enum AppTextStyle {
  t40Bold(
    TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w700,
      height: 40 / 32,
      fontFamily: _fontFamily,
    ),
  ),
  t40SemiBold(
    TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w600,
      height: 40 / 32,
      fontFamily: _fontFamily,
    ),
  ),
  t40(TextStyle(fontSize: 40, height: 1, fontFamily: _fontFamily)),
  t32Bold(
    TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 40 / 32,
      fontFamily: _fontFamily,
    ),
  ),
  t32SemiBold(
    TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w600,
      height: 40 / 32,
      fontFamily: _fontFamily,
    ),
  ),
  t32(TextStyle(fontSize: 32, height: 1, fontFamily: _fontFamily)),
  t28Bold(
    TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 32 / 28,
      fontFamily: _fontFamily,
    ),
  ),
  t28(TextStyle(fontSize: 28, height: 32 / 28, fontFamily: _fontFamily)),
  t24Bold(
    TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 32 / 24,
      fontFamily: _fontFamily,
    ),
  ),
  t24(TextStyle(fontSize: 24, height: 32 / 24, fontFamily: _fontFamily)),
  t20Bold(
    TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 28 / 20,
      fontFamily: _fontFamily,
    ),
  ),
  t20(TextStyle(fontSize: 20, height: 28 / 20, fontFamily: _fontFamily)),
  t18Bold(
    TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      height: 24 / 18,
      fontFamily: _fontFamily,
    ),
  ),
  t18(TextStyle(fontSize: 18, height: 24 / 18, fontFamily: _fontFamily)),
  t16Bold(
    TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 24 / 16,
      fontFamily: _fontFamily,
    ),
  ),
  t16Medium(
    TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 24 / 16,
      fontFamily: _fontFamily,
    ),
  ),
  t16(TextStyle(fontSize: 16, height: 24 / 16, fontFamily: _fontFamily)),
  t16SemiBold(
    TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 24 / 16,
      fontFamily: _fontFamily,
    ),
  ),
  t14(
    TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 20 / 14,
      fontFamily: _fontFamily,
    ),
  ),
  t14Medium(
    TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 20 / 14,
      fontFamily: _fontFamily,
    ),
  ),
  t14SemiBold(
    TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 20 / 14,
      fontFamily: _fontFamily,
    ),
  ),
  t12Bold(
    TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 16 / 12,
      fontFamily: _fontFamily,
    ),
  ),
  t12Medium(
    TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 16 / 12,
      fontFamily: _fontFamily,
    ),
  ),
  t12(
    TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 16 / 12,
      fontFamily: _fontFamily,
    ),
  ),
  t11Medium(
    TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      height: 12 / 11,
      fontFamily: _fontFamily,
    ),
  ),
  t11(
    TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w400,
      height: 12 / 11,
      fontFamily: _fontFamily,
    ),
  ),
  t10(
    TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w400,
      height: 12 / 10,
      fontFamily: _fontFamily,
    ),
  );

  final TextStyle value;

  const AppTextStyle(this.value);
}
