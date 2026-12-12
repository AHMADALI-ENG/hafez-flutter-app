import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/iso_date.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../subscription_labels.dart';

/// One row in the subscriptions list (and in "Upcoming renewals").
class SubscriptionTile extends StatelessWidget {
  const SubscriptionTile({
    super.key,
    required this.subscription,
    required this.onTap,
  });

  final Subscription subscription;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;
    final s = subscription;

    final cycle = cycleLabel(l10n, s.billingCycle);
    final subtitle = s.status == SubscriptionStatus.active
        ? '$cycle • ${l10n.renewsOn(formatDate(context, parseIsoDate(s.nextRenewalDate)))}'
        : cycle;
    final initial = s.serviceName.trim().isEmpty
        ? '?'
        : String.fromCharCode(s.serviceName.trim().runes.first).toUpperCase();

    return HafizCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: Gaps.lg,
        vertical: Gaps.md,
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 20,
              backgroundColor: cs.secondaryContainer,
              child: Text(
                initial,
                style: context.text.titleMedium
                    ?.copyWith(color: cs.onSecondaryContainer),
              ),
            ),
          ),
          const SizedBox(width: Gaps.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.serviceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gaps.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Money.format(s.amountMinor, s.currencyCode),
                style: context.text.titleSmall?.tabular,
              ),
              if (s.status != SubscriptionStatus.active) ...[
                const SizedBox(height: Gaps.xs),
                StatusChip(
                  label: statusLabel(l10n, s.status),
                  tone: statusTone(s.status),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
