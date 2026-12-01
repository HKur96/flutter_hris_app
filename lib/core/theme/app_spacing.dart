import 'package:flutter/material.dart';

/// Skala Spacing berbasis grid 4pt resmi KaryaHR Mobile.
class AppSpacing {
  AppSpacing._();

  // Spacing
  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutterMd = 12.0;
  static const double gutterLg = 16.0;
  static const double gutterXl = 24.0;
  static const double section = 32.0;
  static const double pageMargin = 48.0;

  // Aliases untuk backward-compatibility komponen
  static const double space4 = gutterXs;
  static const double space8 = gutterSm;
  static const double space10 = 10.0;
  static const double space12 = gutterMd;
  static const double space16 = gutterLg;
  static const double space20 = 20.0;
  static const double space24 = gutterXl;
  static const double space32 = section;
  static const double cardPad = 24.0;

  // Border Radius
  static const double radiusDefault = 8.0;
  static const double radiusLg = 12.0;

  // EdgeInsets helper konstan
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: space16,
    vertical: space20,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(space12);
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: space12,
    vertical: space12,
  );

  static const EdgeInsets dialogPadding = EdgeInsets.all(space20);
  static const EdgeInsets badgePadding = EdgeInsets.symmetric(
    horizontal: space8,
    vertical: space4,
  );
}
