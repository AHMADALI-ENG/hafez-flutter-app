import 'package:flutter/foundation.dart' show immutable;

import '../../../core/database/tables.dart';

/// Validated data for creating or editing a subscription.
@immutable
class SubscriptionInput {
  const SubscriptionInput({
    required this.serviceName,
    required this.categoryId,
    required this.amountMinor,
    required this.currencyCode,
    required this.billingCycle,
    required this.startDate,
    this.templateKey,
    this.paymentMethodLabel,
    this.cardLast4,
    this.reminderLeadDays,
    this.notes,
  });

  final String serviceName;
  final String? templateKey;
  final String categoryId;
  final int amountMinor;
  final String currencyCode;
  final BillingCycle billingCycle;
  final DateTime startDate;

  /// Free text such as "Visa" or "Apple Pay". Never a card number.
  final String? paymentMethodLabel;

  /// Optional last four digits, to tell cards apart.
  final String? cardLast4;

  /// null = no reminder; otherwise 1, 3 or 7 (days before renewal).
  final int? reminderLeadDays;
  final String? notes;
}
