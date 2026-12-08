import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Card with a 1px hairline outline (design: tonal layering, no heavy shadows).
class HafizCard extends StatelessWidget {
  const HafizCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(Gaps.lg),
    this.color,
    this.borderColor,
  }) : _hero = false;

  /// Filled hero card (e.g. monthly total summary). Children should use
  /// `colors.onPrimaryContainer` for text and icons.
  const HafizCard.hero({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(Gaps.xl),
  })  : color = null,
        borderColor = Colors.transparent,
        _hero = true;

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final bool _hero;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final background =
        color ?? (_hero ? cs.primaryContainer : cs.surfaceContainerLowest);
    final content = Padding(padding: padding, child: child);

    return Material(
      color: background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
        side: BorderSide(color: borderColor ?? cs.outlineVariant),
      ),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
