import 'package:flutter/material.dart';

/// Hafiz "Emerald Ledger" palette, taken from the design system document.
///
/// The design defines success/warning/accent only for light mode. The dark
/// variants below are derived by us; every foreground/background pair is
/// contrast-checked (WCAG AA) in test/core/theme/app_theme_test.dart.
abstract final class HafizPalette {
  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF00432F),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF0A5C43),
    onPrimaryContainer: Color(0xFFD1FAE5),
    secondary: Color(0xFF4A6457),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD7ECE0),
    onSecondaryContainer: Color(0xFF1C352B),
    tertiary: Color(0xFF622724),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF7E3D39),
    onTertiaryContainer: Color(0xFFFFEDEB),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF690005),
    surface: Color(0xFFF7FAF6),
    onSurface: Color(0xFF191C1A),
    surfaceDim: Color(0xFFD8DBD7),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF1F4F0),
    surfaceContainer: Color(0xFFEAEFEA),
    surfaceContainerHigh: Color(0xFFE3E8E3),
    surfaceContainerHighest: Color(0xFFDCE1DC),
    onSurfaceVariant: Color(0xFF3F4944),
    outline: Color(0xFF6F7973),
    outlineVariant: Color(0xFFCBD4CD),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2D312F),
    onInverseSurface: Color(0xFFEFF1ED),
    inversePrimary: Color(0xFF8DD5B5),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8DD5B5),
    onPrimary: Color(0xFF003827),
    primaryContainer: Color(0xFF0A5C43),
    onPrimaryContainer: Color(0xFFD1FAE5),
    secondary: Color(0xFFB0CDBE),
    onSecondary: Color(0xFF1C352B),
    secondaryContainer: Color(0xFF324C40),
    onSecondaryContainer: Color(0xFFD7ECE0),
    tertiary: Color(0xFFFFB3AD),
    onTertiary: Color(0xFF561E1C),
    tertiaryContainer: Color(0xFF7E3D39),
    onTertiaryContainer: Color(0xFFFFEDEB),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF101412),
    onSurface: Color(0xFFE0E3DF),
    surfaceDim: Color(0xFF101412),
    surfaceBright: Color(0xFF363A37),
    surfaceContainerLowest: Color(0xFF0B0F0D),
    surfaceContainerLow: Color(0xFF191C1A),
    surfaceContainer: Color(0xFF1D201E),
    surfaceContainerHigh: Color(0xFF272B28),
    surfaceContainerHighest: Color(0xFF323633),
    onSurfaceVariant: Color(0xFFBFC9C2),
    outline: Color(0xFF89938D),
    outlineVariant: Color(0xFF3F4944),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE0E3DF),
    onInverseSurface: Color(0xFF2D312F),
    inversePrimary: Color(0xFF206A50),
  );
}

/// Semantic colors that Material's [ColorScheme] has no slot for.
/// Read with `context.hafiz`.
@immutable
class HafizColors extends ThemeExtension<HafizColors> {
  const HafizColors({
    required this.accent,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  final Color accent;
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  static const HafizColors light = HafizColors(
    accent: Color(0xFFC2881E),
    success: Color(0xFF0D6E52),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFD1FAE5),
    onSuccessContainer: Color(0xFF064E3B),
    warning: Color(0xFFB45309),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF78350F),
  );

  // Derived for dark mode (not in the design document).
  static const HafizColors dark = HafizColors(
    accent: Color(0xFFE0A93B),
    success: Color(0xFF34D399),
    onSuccess: Color(0xFF00382A),
    successContainer: Color(0xFF0B3A2B),
    onSuccessContainer: Color(0xFFA7F3D0),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF3B2300),
    warningContainer: Color(0xFF4A2E0A),
    onWarningContainer: Color(0xFFFDE68A),
  );

  @override
  HafizColors copyWith({
    Color? accent,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return HafizColors(
      accent: accent ?? this.accent,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  HafizColors lerp(ThemeExtension<HafizColors>? other, double t) {
    if (other is! HafizColors) return this;
    return HafizColors(
      accent: Color.lerp(accent, other.accent, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
    );
  }
}
