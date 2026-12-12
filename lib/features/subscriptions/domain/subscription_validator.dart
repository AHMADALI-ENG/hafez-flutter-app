import '../../../core/utils/money.dart';

enum FieldError {
  required,
  tooLong,
  invalidAmount,
  tooManyDecimals,
  mustBePositive,
  invalidLast4,
}

/// Field rules shared by the form (and unit-tested without any UI).
abstract final class SubscriptionValidator {
  static const int maxName = 80;
  static const int maxPaymentLabel = 40;
  static const int maxNotes = 500;

  static final RegExp _last4 = RegExp(r'^\d{4}$');

  static FieldError? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return FieldError.required;
    if (text.length > maxName) return FieldError.tooLong;
    return null;
  }

  static FieldError? amount(String? value, String currency) {
    final text = Money.normalizeInput(value ?? '');
    if (text.isEmpty) return FieldError.required;
    final int minor;
    try {
      minor = Money.parseToMinor(text, currency);
    } on MoneyFormatException catch (e) {
      return e.tooManyDecimals
          ? FieldError.tooManyDecimals
          : FieldError.invalidAmount;
    }
    return minor > 0 ? null : FieldError.mustBePositive;
  }

  /// Optional. Exactly four digits when present.
  static FieldError? cardLast4(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    return _last4.hasMatch(text) ? null : FieldError.invalidLast4;
  }

  static FieldError? paymentLabel(String? value) =>
      (value?.trim().length ?? 0) > maxPaymentLabel ? FieldError.tooLong : null;

  static FieldError? notes(String? value) =>
      (value?.trim().length ?? 0) > maxNotes ? FieldError.tooLong : null;
}
