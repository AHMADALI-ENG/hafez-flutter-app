import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/theme/app_colors.dart';
import 'package:hafiz/core/theme/app_theme.dart';
import 'package:hafiz/core/theme/app_typography.dart';

/// WCAG 2.x contrast ratio between two colors.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final modes = <String, (ColorScheme, HafizColors)>{
    'light': (HafizPalette.lightScheme, HafizColors.light),
    'dark': (HafizPalette.darkScheme, HafizColors.dark),
  };

  for (final entry in modes.entries) {
    final (cs, extra) = entry.value;

    group('${entry.key} palette contrast (WCAG AA)', () {
      final textPairs = <String, (Color, Color)>{
        'primary / onPrimary': (cs.primary, cs.onPrimary),
        'primaryContainer / onPrimaryContainer':
            (cs.primaryContainer, cs.onPrimaryContainer),
        'secondaryContainer / onSecondaryContainer':
            (cs.secondaryContainer, cs.onSecondaryContainer),
        'error / onError': (cs.error, cs.onError),
        'errorContainer / onErrorContainer':
            (cs.errorContainer, cs.onErrorContainer),
        'surface / onSurface': (cs.surface, cs.onSurface),
        'card / onSurface': (cs.surfaceContainerLowest, cs.onSurface),
        'surface / onSurfaceVariant': (cs.surface, cs.onSurfaceVariant),
        'surface / primary text': (cs.surface, cs.primary),
        'success / onSuccess': (extra.success, extra.onSuccess),
        'successContainer / onSuccessContainer':
            (extra.successContainer, extra.onSuccessContainer),
        'warning / onWarning': (extra.warning, extra.onWarning),
        'warningContainer / onWarningContainer':
            (extra.warningContainer, extra.onWarningContainer),
        'surface / warning text': (cs.surface, extra.warning),
        'surface / success text': (cs.surface, extra.success),
      };

      textPairs.forEach((name, pair) {
        test('$name >= 4.5:1', () {
          expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
        });
      });

      test('outline on surface >= 3:1 (UI components)', () {
        expect(contrast(cs.surface, cs.outline), greaterThanOrEqualTo(3.0));
      });
    });
  }

  group('theme wiring', () {
    test('light theme uses the design primary color', () {
      expect(AppTheme.light.colorScheme.primary, const Color(0xFF00432F));
    });

    test('dark theme uses the design dark primary color', () {
      expect(AppTheme.dark.colorScheme.primary, const Color(0xFF8DD5B5));
    });

    test('headings use Red Hat Display, body uses Instrument Sans', () {
      final t = AppTheme.light.textTheme;
      expect(t.headlineLarge?.fontFamily, HafizFonts.heading);
      expect(t.bodyMedium?.fontFamily, HafizFonts.body);
      expect(t.headlineLarge?.fontSize, 28);
      expect(t.bodyMedium?.fontSize, 14);
    });

    test('Hafiz semantic colors are registered on both themes', () {
      expect(AppTheme.light.extension<HafizColors>(), isNotNull);
      expect(AppTheme.dark.extension<HafizColors>(), isNotNull);
    });

    test('bundled font files exist', () {
      const files = <String>[
        'RedHatDisplay-SemiBold.ttf',
        'RedHatDisplay-Bold.ttf',
        'InstrumentSans-Regular.ttf',
        'InstrumentSans-Medium.ttf',
        'InstrumentSans-SemiBold.ttf',
        'SourceCodePro-Regular.ttf',
        'SourceCodePro-Medium.ttf',
      ];
      for (final f in files) {
        expect(File('assets/fonts/$f').existsSync(), isTrue, reason: f);
      }
    });
  });
}
