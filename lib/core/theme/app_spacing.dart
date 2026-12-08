import 'package:flutter/animation.dart';

/// Spacing scale (strict 4px grid) from the design system.
abstract final class Gaps {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double section = 24;
  static const double pageMargin = 16;
}

/// Corner radii from the design system.
abstract final class Radii {
  static const double sm = 6;
  static const double base = 10;
  static const double md = 12; // inputs, list tiles
  static const double lg = 16; // cards
  static const double xl = 24; // dialogs, sheets
  static const double full = 9999; // pills
}

/// Motion tokens: press 120ms, enter 240ms, exit 160ms.
abstract final class Motion {
  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration surfaceEnter = Duration(milliseconds: 240);
  static const Duration surfaceExit = Duration(milliseconds: 160);

  static const Curve stateCurve = Curves.easeOut;
  static const Curve enterCurve = Cubic(0.2, 0, 0, 1);
  static const Curve exitCurve = Cubic(0.3, 0, 1, 1);
}

const double kNavBarHeight = 68;
const double kBottomScrollClearance = 88;
