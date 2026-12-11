import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

/// Row of dots showing how many digits were entered (never the digits).
class PinDots extends StatelessWidget {
  const PinDots({
    super.key,
    required this.length,
    required this.filled,
    this.hasError = false,
  });

  final int length;
  final int filled;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final l10n = AppLocalizations.of(context);
    final accent = hasError ? cs.error : cs.primary;

    return Semantics(
      label: l10n.pinDigitsEntered(filled, length),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gaps.sm),
                child: AnimatedContainer(
                  duration: Motion.stateChange,
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < filled ? accent : Colors.transparent,
                    border: Border.all(
                      color: hasError ? cs.error : cs.outline,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Numeric keypad: 1-9, 0 and backspace. [leading] fills the bottom-left slot
/// (used for the biometric button).
class PinPad extends StatelessWidget {
  const PinPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.enabled = true,
    this.leading,
  });

  static const double keySize = 72;
  static const double gap = 16;

  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;
  final bool enabled;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget digitKey(int digit) => _PadKey(
          label: '$digit',
          semanticLabel: '$digit',
          onTap: enabled ? () => onDigit(digit) : null,
        );

    Widget row(List<Widget> keys) => Padding(
          padding: const EdgeInsets.only(bottom: gap),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < keys.length; i++) ...[
                if (i > 0) const SizedBox(width: gap + 4),
                keys[i],
              ],
            ],
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row([digitKey(1), digitKey(2), digitKey(3)]),
        row([digitKey(4), digitKey(5), digitKey(6)]),
        row([digitKey(7), digitKey(8), digitKey(9)]),
        row([
          SizedBox.square(dimension: keySize, child: leading),
          digitKey(0),
          _PadKey(
            icon: Icons.backspace_outlined,
            semanticLabel: l10n.pinDelete,
            onTap: enabled ? onBackspace : null,
            flat: true,
          ),
        ]),
      ],
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({
    this.label,
    this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.flat = false,
  });

  final String? label;
  final IconData? icon;
  final String semanticLabel;
  final VoidCallback? onTap;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final text = label;
    final glyph = icon;

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox.square(
        dimension: PinPad.keySize,
        child: Material(
          color: flat ? Colors.transparent : cs.surfaceContainerLowest,
          shape: CircleBorder(
            side: flat ? BorderSide.none : BorderSide(color: cs.outlineVariant),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Center(
              child: text != null
                  ? Text(text, style: context.text.headlineMedium)
                  : Icon(glyph, color: cs.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}

/// Complete PIN entry layout: icon, title, dots, error message, keypad.
class PinEntryView extends StatelessWidget {
  const PinEntryView({
    super.key,
    required this.title,
    required this.filled,
    required this.onDigit,
    required this.onBackspace,
    this.subtitle,
    this.errorText,
    this.enabled = true,
    this.busy = false,
    this.leading,
    this.footer,
    this.length = 6,
  });

  final String title;
  final String? subtitle;
  final int filled;
  final int length;
  final String? errorText;
  final bool enabled;
  final bool busy;
  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;
  final Widget? leading;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final sub = subtitle;
    final error = errorText;
    final foot = footer;

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Gaps.section),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.lock_outline, color: cs.primary),
                  ),
                ),
                const SizedBox(height: Gaps.lg),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.text.headlineMedium,
                  ),
                ),
                if (sub != null) ...[
                  const SizedBox(height: Gaps.sm),
                  Text(
                    sub,
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: Gaps.section + Gaps.sm),
                PinDots(
                  length: length,
                  filled: filled,
                  hasError: error != null,
                ),
                const SizedBox(height: Gaps.md),
                SizedBox(
                  height: 44,
                  child: error != null
                      ? Semantics(
                          liveRegion: true,
                          child: Text(
                            error,
                            textAlign: TextAlign.center,
                            style: context.text.labelLarge
                                ?.copyWith(color: cs.error),
                          ),
                        )
                      : (busy
                          ? const Center(
                              child: SizedBox.square(
                                dimension: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : null),
                ),
                const SizedBox(height: Gaps.md),
                PinPad(
                  onDigit: onDigit,
                  onBackspace: onBackspace,
                  enabled: enabled && !busy,
                  leading: leading,
                ),
                if (foot != null) foot,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
