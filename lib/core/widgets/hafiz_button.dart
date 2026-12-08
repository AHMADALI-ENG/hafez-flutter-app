import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

enum HafizButtonVariant { primary, tonal, outline, destructive, text }

/// Pill-shaped button used across the app (design: `rounded-full`, 48dp tall).
/// While [isLoading] the button keeps its look but ignores taps, which also
/// prevents double submissions.
class HafizButton extends StatelessWidget {
  const HafizButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = HafizButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final HafizButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  Color _foreground(ColorScheme cs) => switch (variant) {
        HafizButtonVariant.primary => cs.onPrimary,
        HafizButtonVariant.tonal => cs.onSecondaryContainer,
        HafizButtonVariant.destructive => cs.onError,
        HafizButtonVariant.outline || HafizButtonVariant.text => cs.primary,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelLarge;
    final VoidCallback? effective = isLoading ? () {} : onPressed;

    final Widget content = isLoading
        ? Semantics(
            label: label,
            child: SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _foreground(cs),
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: Gaps.sm),
              ],
              Flexible(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          );

    const shape = StadiumBorder();
    const padding = EdgeInsets.symmetric(horizontal: 24, vertical: 12);
    const minimumSize = Size(0, 48);

    final Widget button = switch (variant) {
      HafizButtonVariant.primary => FilledButton(
          onPressed: effective,
          style: FilledButton.styleFrom(
            shape: shape,
            padding: padding,
            minimumSize: minimumSize,
            textStyle: labelStyle,
          ),
          child: content,
        ),
      HafizButtonVariant.tonal => FilledButton.tonal(
          onPressed: effective,
          style: FilledButton.styleFrom(
            shape: shape,
            padding: padding,
            minimumSize: minimumSize,
            textStyle: labelStyle,
          ),
          child: content,
        ),
      HafizButtonVariant.destructive => FilledButton(
          onPressed: effective,
          style: FilledButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
            shape: shape,
            padding: padding,
            minimumSize: minimumSize,
            textStyle: labelStyle,
          ),
          child: content,
        ),
      HafizButtonVariant.outline => OutlinedButton(
          onPressed: effective,
          style: OutlinedButton.styleFrom(
            foregroundColor: cs.primary,
            side: BorderSide(color: cs.outline),
            shape: shape,
            padding: padding,
            minimumSize: minimumSize,
            textStyle: labelStyle,
          ),
          child: content,
        ),
      HafizButtonVariant.text => TextButton(
          onPressed: effective,
          style: TextButton.styleFrom(
            foregroundColor: cs.primary,
            shape: shape,
            padding: padding,
            minimumSize: minimumSize,
            textStyle: labelStyle,
          ),
          child: content,
        ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
