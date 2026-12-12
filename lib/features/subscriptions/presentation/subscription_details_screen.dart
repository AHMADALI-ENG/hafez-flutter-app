import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/iso_date.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/subscription_repository.dart';
import 'subscription_labels.dart';
import 'subscription_providers.dart';

class SubscriptionDetailsScreen extends ConsumerWidget {
  const SubscriptionDetailsScreen({super.key, required this.subscriptionId});

  final String subscriptionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(subscriptionByIdProvider(subscriptionId));
    final sub = async.valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.subscriptionDetails),
        actions: [
          if (sub != null)
            IconButton(
              onPressed: () => unawaited(
                context.push<void>(
                  AppRoutes.subscriptionForm(editId: subscriptionId),
                ),
              ),
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.editSubscription,
            ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (_, __) => ErrorStateView(
          onRetry: () => ref.invalidate(subscriptionByIdProvider(subscriptionId)),
        ),
        data: (s) => s == null
            ? EmptyStateView(
                icon: Icons.search_off,
                title: l10n.subscriptionNotFound,
                message: l10n.subscriptionNotFoundMessage,
              )
            : _DetailsBody(subscription: s),
      ),
    );
  }
}

class _DetailsBody extends ConsumerWidget {
  const _DetailsBody({required this.subscription});

  final Subscription subscription;

  Future<void> _confirmAndRun(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String message,
    required String confirmLabel,
    required Future<void> Function(SubscriptionRepository repo) action,
    bool destructive = false,
    bool leaveAfter = false,
  }) async {
    final cancelLabel = AppLocalizations.of(context).cancel;
    final confirmed = await showHafizConfirmDialog(
      context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
    );
    if (!confirmed || !context.mounted) return;
    await action(ref.read(subscriptionRepositoryProvider));
    if (leaveAfter && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;
    final s = subscription;
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    String categoryName = '';
    for (final c in categories) {
      if (c.id == s.categoryId) categoryName = c.name;
    }

    final payment = <String>[
      if (s.paymentMethodLabel != null) s.paymentMethodLabel!,
      if (s.cardLast4 != null) '•••• ${s.cardLast4}',
    ].join(' ');
    final notes = s.notes;
    final isActive = s.status == SubscriptionStatus.active;
    final isPaused = s.status == SubscriptionStatus.paused;

    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: Gaps.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  label,
                  style: context.text.bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: context.text.bodyMedium,
                ),
              ),
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(Gaps.pageMargin),
      children: [
        HafizCard.hero(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.serviceName,
                      style: context.text.headlineMedium
                          ?.copyWith(color: cs.onPrimaryContainer),
                    ),
                  ),
                  StatusChip(
                    label: statusLabel(l10n, s.status),
                    tone: statusTone(s.status),
                  ),
                ],
              ),
              const SizedBox(height: Gaps.sm),
              Text(
                Money.format(s.amountMinor, s.currencyCode),
                style: context.text.displayLarge?.tabular
                    .copyWith(color: cs.onPrimaryContainer),
              ),
              Text(
                cycleLabel(l10n, s.billingCycle),
                style: context.text.bodyMedium
                    ?.copyWith(color: cs.onPrimaryContainer),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gaps.lg),
        HafizCard(
          child: Column(
            children: [
              row(l10n.fieldCategory, categoryName),
              const Divider(),
              row(
                l10n.fieldStartDate,
                formatDate(context, parseIsoDate(s.startDate)),
              ),
              if (isActive) ...[
                const Divider(),
                row(
                  l10n.nextRenewal,
                  formatDate(context, parseIsoDate(s.nextRenewalDate)),
                ),
              ],
              const Divider(),
              row(l10n.fieldReminder, reminderLabel(l10n, s.reminderLeadDays)),
              if (payment.isNotEmpty) ...[
                const Divider(),
                row(l10n.fieldPaymentMethod, payment),
              ],
              if (notes != null) ...[
                const Divider(),
                row(l10n.fieldNotes, notes),
              ],
            ],
          ),
        ),
        const SizedBox(height: Gaps.section),
        if (isActive)
          HafizButton(
            label: l10n.pause,
            icon: Icons.pause_circle_outline,
            variant: HafizButtonVariant.tonal,
            onPressed: () => unawaited(
              _confirmAndRun(
                context,
                ref,
                title: l10n.confirmPauseTitle(s.serviceName),
                message: l10n.confirmPauseMessage,
                confirmLabel: l10n.pause,
                action: (repo) => repo.pause(s.id),
              ),
            ),
          )
        else
          HafizButton(
            label: isPaused ? l10n.resume : l10n.reactivate,
            icon: Icons.play_circle_outline,
            variant: HafizButtonVariant.tonal,
            onPressed: () => unawaited(ref
                .read(subscriptionRepositoryProvider)
                .resume(s.id)),
          ),
        if (s.status == SubscriptionStatus.active || isPaused) ...[
          const SizedBox(height: Gaps.sm),
          HafizButton(
            label: l10n.cancelSubscription,
            icon: Icons.cancel_outlined,
            variant: HafizButtonVariant.outline,
            onPressed: () => unawaited(
              _confirmAndRun(
                context,
                ref,
                title: l10n.confirmCancelTitle(s.serviceName),
                message: l10n.confirmCancelMessage,
                confirmLabel: l10n.cancelSubscription,
                destructive: true,
                action: (repo) => repo.cancel(s.id),
              ),
            ),
          ),
        ],
        const SizedBox(height: Gaps.sm),
        HafizButton(
          label: l10n.delete,
          icon: Icons.delete_outline,
          variant: HafizButtonVariant.text,
          onPressed: () => unawaited(
            _confirmAndRun(
              context,
              ref,
              title: l10n.confirmDeleteTitle(s.serviceName),
              message: l10n.confirmDeleteMessage,
              confirmLabel: l10n.delete,
              destructive: true,
              leaveAfter: true,
              action: (repo) => repo.softDelete(s.id),
            ),
          ),
        ),
      ],
    );
  }
}
