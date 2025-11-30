import 'package:flutter/material.dart';

class Dimens {
  Dimens._();

  static const double x2 = 2.0;
  static const double x4 = 4.0;
  static const double x6 = 6.0;
  static const double x8 = 8.0;
  static const double x10 = 10.0;
  static const double x12 = 12.0;
  static const double x14 = 14.0;
  static const double x16 = 16.0;
  static const double x20 = 20.0;
  static const double x24 = 24.0;
  static const double x28 = 28.0;
  static const double x32 = 32.0;
  static const double x40 = 40.0;
  static const double x48 = 48.0;
  static const double x50 = 50.0;
  static const double x56 = 56.0;
  static const double x64 = 64.0;
  static const double x80 = 80.0;
  static const double x180 = 180.0;

  // カード共通
  static const double cardHorizontalMargin = x16;
  static const double cardPadding = x20;
  static const double cardBorderRadius = x16;

  static EdgeInsets get cardMargin =>
      EdgeInsets.symmetric(horizontal: cardHorizontalMargin);
}
