import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum ChipTone { success, warning, error, neutral }

/// Small pill used for subscription states (Active, Paused, Cancelled, Expired).
/// Always carries text, so meaning never depends on color alone.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.tone});

  final String label;
  final ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final extra = context.hafiz;

    final (Color background, Color foreground) = switch (tone) {
      ChipTone.success => (extra.successContainer, extra.onSuccessContainer),
      ChipTone.warning => (extra.warningContainer, extra.onWarningContainer),
      ChipTone.error => (cs.errorContainer, cs.onErrorContainer),
      ChipTone.neutral => (cs.surfaceContainerHigh, cs.onSurfaceVariant),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          style: context.text.labelSmall?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
