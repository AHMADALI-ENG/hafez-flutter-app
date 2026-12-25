import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/tab_history.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/subscription_filter.dart';
import 'subscription_providers.dart';
import 'widgets/subscription_tile.dart';

/// The Subs tab: search, status filters and the list.
class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(subscriptionSearchProvider);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _add() => unawaited(context.push<void>(AppRoutes.addSubscription));

  String _filterLabel(AppLocalizations l10n, SubscriptionFilter f) =>
      switch (f) {
        SubscriptionFilter.all => l10n.filterAll,
        SubscriptionFilter.active => l10n.statusActive,
        SubscriptionFilter.paused => l10n.statusPaused,
        SubscriptionFilter.cancelled => l10n.statusCancelled,
        SubscriptionFilter.expired => l10n.statusExpired,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = ref.watch(visibleSubscriptionsProvider);
    final hasAny =
        (ref.watch(subscriptionsProvider).valueOrNull ?? const []).isNotEmpty;
    final selected = ref.watch(subscriptionFilterProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: l10n.titleSubscriptions,
              leading: const TabBackButton(),
              actions: [
                IconButton.filled(
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                  tooltip: l10n.addSubscription,
                ),
              ],
            ),
            if (hasAny) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Gaps.pageMargin,
                ),
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => ref
                      .read(subscriptionSearchProvider.notifier)
                      .set(value),
                  decoration: hafizInputDecoration(
                    context,
                    hintText: l10n.searchSubscriptions,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: Gaps.pageMargin,
                  vertical: Gaps.md,
                ),
                child: Row(
                  children: [
                    for (final filter in SubscriptionFilter.values) ...[
                      ChoiceChip(
                        label: Text(_filterLabel(l10n, filter)),
                        selected: selected == filter,
                        onSelected: (_) => ref
                            .read(subscriptionFilterProvider.notifier)
                            .select(filter),
                      ),
                      const SizedBox(width: Gaps.sm),
                    ],
                  ],
                ),
              ),
            ],
            Expanded(
              child: visible.when(
                loading: () => const LoadingView(),
                error: (_, __) => ErrorStateView(
                  onRetry: () => ref.invalidate(subscriptionsProvider),
                ),
                data: (list) {
                  if (!hasAny) {
                    return EmptyStateView(
                      icon: Icons.subscriptions_outlined,
                      title: l10n.noSubscriptionsTitle,
                      message: l10n.noSubscriptionsMessage,
                      actionLabel: l10n.addSubscription,
                      onAction: _add,
                    );
                  }
                  if (list.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.search_off,
                      title: l10n.noResultsTitle,
                      message: l10n.noResultsMessage,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      Gaps.pageMargin,
                      Gaps.xs,
                      Gaps.pageMargin,
                      Gaps.lg,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: Gaps.sm),
                    itemBuilder: (context, index) {
                      final sub = list[index];
                      return SubscriptionTile(
                        subscription: sub,
                        onTap: () => unawaited(
                          context.push<void>(
                            AppRoutes.subscriptionDetails(sub.id),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
