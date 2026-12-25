import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/tab_history.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../subscriptions/domain/monthly_summary.dart';
import '../../subscriptions/domain/subscription_filter.dart';
import '../../subscriptions/presentation/subscription_providers.dart';
import '../../subscriptions/presentation/widgets/subscription_tile.dart';

/// Home tab: monthly total (converted with the manual exchange rates) and the
/// next renewals.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(monthlySummaryProvider);
    final subs = ref.watch(subscriptionsProvider);
    final list = subs.valueOrNull;

    final upcoming = list == null
        ? const <Subscription>[]
        : filterSubscriptions(list, filter: SubscriptionFilter.active)
            .take(3)
            .toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: Gaps.section),
          children: [
            ScreenHeader(
              title: l10n.titleHome,
              leading: const TabBackButton(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gaps.pageMargin),
              child: summary.when(
                loading: () => const SizedBox(
                  height: 140,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => SizedBox(
                  height: 220,
                  child: ErrorStateView(
                    onRetry: () => ref.invalidate(subscriptionsProvider),
                  ),
                ),
                data: (s) => _SummaryCard(summary: s),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gaps.pageMargin,
                Gaps.lg,
                Gaps.pageMargin,
                0,
              ),
              child: HafizCard(
                onTap: () => unawaited(context.push<void>(AppRoutes.reports)),
                child: Row(
                  children: [
                    Icon(Icons.pie_chart_outline, color: context.colors.primary),
                    const SizedBox(width: Gaps.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.titleReports,
                            style: context.text.titleMedium,
                          ),
                          Text(
                            l10n.reportsCardSubtitle,
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
            if (list != null && list.isEmpty)
              SizedBox(
                height: 340,
                child: EmptyStateView(
                  icon: Icons.subscriptions_outlined,
                  title: l10n.noSubscriptionsTitle,
                  message: l10n.noSubscriptionsMessage,
                  actionLabel: l10n.addSubscription,
                  onAction: () =>
                      unawaited(context.push<void>(AppRoutes.addSubscription)),
                ),
              ),
            if (upcoming.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Gaps.pageMargin,
                  Gaps.section,
                  Gaps.sm,
                  Gaps.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.upcomingRenewals,
                          style: context.text.headlineSmall,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref
                            .read(tabHistoryProvider.notifier)
                            .visit(from: 0, to: 1);
                        context.go(AppRoutes.subscriptions);
                      },
                      child: Text(l10n.seeAll),
                    ),
                  ],
                ),
              ),
              for (final sub in upcoming)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Gaps.pageMargin,
                    0,
                    Gaps.pageMargin,
                    Gaps.sm,
                  ),
                  child: SubscriptionTile(
                    subscription: sub,
                    onTap: () => unawaited(
                      context.push<void>(AppRoutes.subscriptionDetails(sub.id)),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final on = context.colors.onPrimaryContainer;

    return HafizCard.hero(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.monthlyTotal,
            style: context.text.labelMedium?.copyWith(color: on),
          ),
          const SizedBox(height: Gaps.xs),
          Text(
            Money.format(summary.totalMinor, summary.currency),
            style: context.text.displayLarge?.tabular.copyWith(color: on),
          ),
          const SizedBox(height: Gaps.xs),
          Text(
            l10n.activeSubscriptionsCount(summary.activeCount),
            style: context.text.bodyMedium?.copyWith(color: on),
          ),
          if (summary.excludedCount > 0) ...[
            const SizedBox(height: Gaps.sm),
            Text(
              l10n.excludedNoRate(summary.excludedCount),
              style: context.text.bodySmall?.copyWith(color: on),
            ),
          ],
        ],
      ),
    );
  }
}
