import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import 'subscription_labels.dart';
import 'subscription_providers.dart';

/// Step 1 of adding: pick a ready-made service or start a custom one.
class AddSubscriptionScreen extends ConsumerStatefulWidget {
  const AddSubscriptionScreen({super.key});

  @override
  ConsumerState<AddSubscriptionScreen> createState() =>
      _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends ConsumerState<AddSubscriptionScreen> {
  String _query = '';

  // The picker is replaced (not stacked) so that saving returns straight to
  // the subscriptions list.
  void _openForm({String? templateKey}) {
    context.pushReplacement(AppRoutes.subscriptionForm(templateKey: templateKey));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;
    final templates = ref.watch(templatesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addSubscription)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(Gaps.pageMargin),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: hafizInputDecoration(
                  context,
                  hintText: l10n.searchServices,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gaps.pageMargin),
              child: HafizCard(
                onTap: _openForm,
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, color: cs.primary),
                    const SizedBox(width: Gaps.md),
                    Expanded(
                      child: Text(
                        l10n.customSubscription,
                        style: context.text.titleMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Gaps.sm),
            Expanded(
              child: templates.when(
                loading: () => const LoadingView(),
                error: (_, __) => ErrorStateView(
                  onRetry: () => ref.invalidate(templatesProvider),
                ),
                data: (all) {
                  final needle = _query.trim().toLowerCase();
                  final shown = needle.isEmpty
                      ? all
                      : all
                          .where((t) => t.name.toLowerCase().contains(needle))
                          .toList();
                  if (shown.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.search_off,
                      title: l10n.noResultsTitle,
                      message: l10n.noServiceResultsMessage,
                      actionLabel: l10n.customSubscription,
                      onAction: _openForm,
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: Gaps.lg),
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final t = shown[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: cs.secondaryContainer,
                          child: Text(
                            String.fromCharCode(t.name.runes.first)
                                .toUpperCase(),
                            style: TextStyle(color: cs.onSecondaryContainer),
                          ),
                        ),
                        title: Text(t.name),
                        subtitle: Text(cycleLabel(l10n, t.cycle)),
                        onTap: () => _openForm(templateKey: t.key),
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
