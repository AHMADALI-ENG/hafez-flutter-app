import 'package:flutter/material.dart';

/// Font family names as declared in pubspec.yaml (bundled, no runtime download).
abstract final class HafizFonts {
  static const String heading = 'RedHatDisplay';
  static const String body = 'InstrumentSans';
  static const String mono = 'SourceCodePro';
}

TextStyle _style(
  String family,
  double size,
  FontWeight weight,
  double lineHeight,
  double letterSpacing,
) {
  return TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    height: lineHeight / size,
    letterSpacing: letterSpacing,
  );
}

/// Type scale from the design system, mapped onto Material's slots.
abstract final class HafizTypography {
  static const String _h = HafizFonts.heading;
  static const String _b = HafizFonts.body;

  static final TextTheme textTheme = TextTheme(
    displayLarge: _style(_h, 32, FontWeight.w700, 38, -0.4), // display-lg-mobile
    displayMedium: _style(_h, 40, FontWeight.w700, 46, -0.5), // display-lg
    displaySmall: _style(_h, 28, FontWeight.w700, 34, -0.3),
    headlineLarge: _style(_h, 28, FontWeight.w700, 34, -0.3),
    headlineMedium: _style(_h, 22, FontWeight.w700, 28, -0.2),
    headlineSmall: _style(_h, 18, FontWeight.w600, 24, -0.1),
    titleLarge: _style(_b, 16, FontWeight.w600, 22, 0),
    titleMedium: _style(_b, 15, FontWeight.w600, 20, 0),
    titleSmall: _style(_b, 14, FontWeight.w600, 20, 0.1),
    bodyLarge: _style(_b, 15, FontWeight.w400, 22, 0),
    bodyMedium: _style(_b, 14, FontWeight.w400, 20, 0),
    bodySmall: _style(_b, 12, FontWeight.w400, 16, 0.1),
    labelLarge: _style(_b, 14, FontWeight.w600, 20, 0.1),
    labelMedium: _style(_b, 12, FontWeight.w600, 16, 0.2),
    labelSmall: _style(_b, 11, FontWeight.w600, 14, 0.3),
  );

  /// Currency codes, reference IDs (design token `mono-sm`).
  static final TextStyle monoSmall =
      _style(HafizFonts.mono, 12, FontWeight.w500, 16, 0);
}

extension HafizTextStyleX on TextStyle {
  /// Equal-width digits so amounts line up vertically.
  TextStyle get tabular =>
      copyWith(fontFeatures: const <FontFeature>[FontFeature.tabularFigures()]);
}
