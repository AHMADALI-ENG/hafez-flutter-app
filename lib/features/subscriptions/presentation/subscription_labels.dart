import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/database/tables.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/subscription_validator.dart';

String cycleLabel(AppLocalizations l10n, BillingCycle cycle) => switch (cycle) {
      BillingCycle.weekly => l10n.cycleWeekly,
      BillingCycle.monthly => l10n.cycleMonthly,
      BillingCycle.quarterly => l10n.cycleQuarterly,
      BillingCycle.yearly => l10n.cycleYearly,
    };

String statusLabel(AppLocalizations l10n, SubscriptionStatus status) =>
    switch (status) {
      SubscriptionStatus.active => l10n.statusActive,
      SubscriptionStatus.paused => l10n.statusPaused,
      SubscriptionStatus.cancelled => l10n.statusCancelled,
      SubscriptionStatus.expired => l10n.statusExpired,
    };

ChipTone statusTone(SubscriptionStatus status) => switch (status) {
      SubscriptionStatus.active => ChipTone.success,
      SubscriptionStatus.paused => ChipTone.warning,
      SubscriptionStatus.cancelled => ChipTone.error,
      SubscriptionStatus.expired => ChipTone.neutral,
    };

String fieldErrorText(AppLocalizations l10n, FieldError error) =>
    switch (error) {
      FieldError.required => l10n.errorRequired,
      FieldError.tooLong => l10n.errorTooLong,
      FieldError.invalidAmount => l10n.errorInvalidAmount,
      FieldError.tooManyDecimals => l10n.errorTooManyDecimals,
      FieldError.mustBePositive => l10n.errorMustBePositive,
      FieldError.invalidLast4 => l10n.errorInvalidLast4,
    };

String reminderLabel(AppLocalizations l10n, int? days) =>
    (days == null || days == 0) ? l10n.reminderNone : l10n.reminderDaysBefore(days);

String formatDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(date);
