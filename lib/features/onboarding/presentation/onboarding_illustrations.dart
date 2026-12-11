import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/widgets.dart';

// The text in these illustrations is SAMPLE CONTENT that mimics app screens
// (like a screenshot). It is intentionally not localized and is hidden from
// screen readers; the real, localized copy sits next to each illustration.

class SubscriptionsIllustration extends StatelessWidget {
  const SubscriptionsIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return ExcludeSemantics(
      child: HafizCard(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ACTIVE PLANS',
                  style: context.text.labelSmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                const StatusChip(label: '7 Tracked', tone: ChipTone.success),
              ],
            ),
            const SizedBox(height: Gaps.md),
            const _MockRow('N', 'Netflix Premium', 'Monthly • Dec 14', r'$22.99'),
            const Divider(),
            const _MockRow('S', 'Spotify Duo', 'Monthly • Dec 18', r'$14.99'),
            const Divider(),
            const _MockRow('i', 'iCloud+ 2TB', 'Yearly • Jan 04', r'$99.99'),
          ],
        ),
      ),
    );
  }
}

class _MockRow extends StatelessWidget {
  const _MockRow(this.initial, this.name, this.detail, this.amount);

  final String initial;
  final String name;
  final String detail;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gaps.sm),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: cs.secondaryContainer,
            child: Text(
              initial,
              style: context.text.labelLarge
                  ?.copyWith(color: cs.onSecondaryContainer),
            ),
          ),
          const SizedBox(width: Gaps.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.text.titleSmall),
                Text(
                  detail,
                  style: context.text.bodySmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Text(amount, style: context.text.titleSmall?.tabular),
        ],
      ),
    );
  }
}

class RenewalIllustration extends StatelessWidget {
  const RenewalIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final extra = context.hafiz;
    return ExcludeSemantics(
      child: Column(
        children: [
          HafizCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: extra.warningContainer,
                  child: Icon(
                    Icons.notifications_active,
                    color: extra.onWarningContainer,
                  ),
                ),
                const SizedBox(width: Gaps.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Renewal in 3 Days', style: context.text.titleSmall),
                      Text(
                        'Adobe Creative Cloud renews soon',
                        style: context.text.bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gaps.md),
          HafizCard(
            child: Row(
              children: [
                Icon(Icons.event_available, color: cs.primary),
                const SizedBox(width: Gaps.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Custom Lead Time', style: context.text.titleSmall),
                      Text(
                        '1, 3, or 7 days before renewal',
                        style: context.text.bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const StatusChip(label: 'On', tone: ChipTone.success),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BudgetIllustration extends StatelessWidget {
  const BudgetIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return ExcludeSemantics(
      child: HafizCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MONTHLY BUDGET',
              style:
                  context.text.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: Gaps.xs),
            Text(r'$142.85 / $250.00', style: context.text.headlineMedium?.tabular),
            const SizedBox(height: Gaps.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.full),
              child: LinearProgressIndicator(
                value: 0.57,
                minHeight: 10,
                backgroundColor: cs.surfaceContainerHigh,
              ),
            ),
            const SizedBox(height: Gaps.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('57% Used', style: context.text.labelMedium),
                Text(
                  r'$107.15 remaining',
                  style: context.text.bodySmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: Gaps.md),
            const StatusChip(label: 'Under Control', tone: ChipTone.success),
          ],
        ),
      ),
    );
  }
}
