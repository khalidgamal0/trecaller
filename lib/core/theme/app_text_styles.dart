import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static const String _tajawal = 'Tajawal';
  static const String _cairo = 'Cairo';

  static TextStyle title({Color? color}) => TextStyle(
        fontFamily: _cairo,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle title2({Color? color}) => TextStyle(
        fontFamily: _cairo,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle headline({Color? color}) => TextStyle(
        fontFamily: _cairo,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle subheadline({Color? color, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: _tajawal,
        fontSize: 15,
        fontWeight: weight,
        color: color,
      );

  static TextStyle body({Color? color, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: _tajawal,
        fontSize: 17,
        fontWeight: weight,
        color: color,
      );

  static TextStyle footnote({Color? color, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: _tajawal,
        fontSize: 13,
        fontWeight: weight,
        color: color,
      );

  static TextStyle caption({Color? color, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: _tajawal,
        fontSize: 12,
        fontWeight: weight,
        color: color,
      );

  static TextStyle caption2({Color? color}) => TextStyle(
        fontFamily: _tajawal,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: color,
      );
}
