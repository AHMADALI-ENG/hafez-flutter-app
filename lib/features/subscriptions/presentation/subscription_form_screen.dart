import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../../core/settings/settings_repository.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currencies.dart';
import '../../../core/utils/iso_date.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/renewal_calculator.dart';
import '../domain/service_template.dart';
import '../domain/subscription_input.dart';
import '../domain/subscription_validator.dart';
import 'subscription_labels.dart';
import 'subscription_providers.dart';

/// Create (optionally from a template) or edit a subscription.
class SubscriptionFormScreen extends ConsumerStatefulWidget {
  const SubscriptionFormScreen({
    super.key,
    this.subscriptionId,
    this.templateKey,
  });

  final String? subscriptionId;
  final String? templateKey;

  @override
  ConsumerState<SubscriptionFormScreen> createState() =>
      _SubscriptionFormScreenState();
}

class _SubscriptionFormScreenState
    extends ConsumerState<SubscriptionFormScreen> {
  static const List<int> _reminderChoices = <int>[0, 1, 3, 7];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _paymentLabel = TextEditingController();
  final _last4 = TextEditingController();
  final _notes = TextEditingController();

  String? _categoryId;
  String? _templateKey;
  String _currency = 'USD';
  BillingCycle _cycle = BillingCycle.monthly;
  DateTime _startDate = RenewalCalculator.dateOnly(DateTime.now());
  int _leadDays = 3; // 0 = no reminder

  bool _ready = false;
  bool _notFound = false;
  bool _saving = false;

  bool get _isEdit => widget.subscriptionId != null;

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _paymentLabel.dispose();
    _last4.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final id = widget.subscriptionId;
    if (id != null) {
      final existing = await ref.read(subscriptionRepositoryProvider).getById(id);
      if (!mounted) return;
      setState(() {
        if (existing == null) {
          _notFound = true;
        } else {
          _applyExisting(existing);
        }
        _ready = true;
      });
      return;
    }

    final base = await ref.read(baseCurrencyProvider.future);
    final savedLead = int.tryParse(
      await ref
              .read(settingsRepositoryProvider)
              .get(SettingKeys.defaultLeadDays) ??
          '',
    );
    final categories = await ref.read(categoriesProvider.future);
    final templates = await ref.read(templatesProvider.future);
    if (!mounted) return;

    ServiceTemplate? template;
    for (final t in templates) {
      if (t.key == widget.templateKey) template = t;
    }
    final wanted = template?.categoryId ?? 'cat_other';
    String? categoryId;
    for (final c in categories) {
      if (c.id == wanted) categoryId = c.id;
    }
    categoryId ??= categories.isEmpty ? null : categories.first.id;

    setState(() {
      _currency = kSupportedCurrencies.contains(base) ? base : 'USD';
      _leadDays = (savedLead != null && _reminderChoices.contains(savedLead))
          ? savedLead
          : 3;
      _categoryId = categoryId;
      if (template != null) {
        _templateKey = template.key;
        _name.text = template.name;
        _cycle = template.cycle;
      }
      _ready = true;
    });
  }

  void _applyExisting(Subscription s) {
    _templateKey = s.templateKey;
    _name.text = s.serviceName;
    _categoryId = s.categoryId;
    _currency = s.currencyCode;
    _amount.text = Money.toInputText(s.amountMinor, s.currencyCode);
    _cycle = s.billingCycle;
    _startDate = parseIsoDate(s.startDate);
    _paymentLabel.text = s.paymentMethodLabel ?? '';
    _last4.text = s.cardLast4 ?? '';
    _leadDays = s.reminderLeadDays ?? 0;
    _notes.text = s.notes ?? '';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _startDate = RenewalCalculator.dateOnly(picked));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final categoryId = _categoryId;
    if (!(_formKey.currentState?.validate() ?? false) || categoryId == null) {
      return;
    }

    final input = SubscriptionInput(
      serviceName: _name.text.trim(),
      templateKey: _templateKey,
      categoryId: categoryId,
      amountMinor: Money.parseToMinor(
        Money.normalizeInput(_amount.text),
        _currency,
      ),
      currencyCode: _currency,
      billingCycle: _cycle,
      startDate: _startDate,
      paymentMethodLabel: _paymentLabel.text,
      cardLast4: _last4.text,
      reminderLeadDays: _leadDays == 0 ? null : _leadDays,
      notes: _notes.text,
    );

    setState(() => _saving = true);
    final repository = ref.read(subscriptionRepositoryProvider);
    try {
      final id = widget.subscriptionId;
      if (id != null) {
        await repository.update(id, input);
      } else {
        await repository.create(input);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _isEdit ? l10n.subscriptionUpdated : l10n.subscriptionAdded,
        ),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (!_ready) {
      return Scaffold(appBar: AppBar(), body: const LoadingView());
    }
    if (_notFound) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyStateView(
          icon: Icons.search_off,
          title: l10n.subscriptionNotFound,
          message: l10n.subscriptionNotFoundMessage,
        ),
      );
    }

    String? err(FieldError? e) => e == null ? null : fieldErrorText(l10n, e);
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final categoryValue =
        categories.any((c) => c.id == _categoryId) ? _categoryId : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? l10n.editSubscription : l10n.newSubscription),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(Gaps.pageMargin),
            children: [
              HafizTextField(
                label: l10n.fieldServiceName,
                controller: _name,
                textInputAction: TextInputAction.next,
                validator: (v) => err(SubscriptionValidator.name(v)),
              ),
              const SizedBox(height: Gaps.lg),
              HafizDropdownField<String>(
                label: l10n.fieldCategory,
                value: categoryValue,
                items: [
                  for (final c in categories)
                    DropdownMenuItem<String>(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _categoryId = v),
              ),
              const SizedBox(height: Gaps.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: HafizTextField(
                      label: l10n.fieldAmount,
                      controller: _amount,
                      tabularFigures: true,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      helperText: _currency == 'SYP' ? l10n.sypAmountHint : null,
                      validator: (v) =>
                          err(SubscriptionValidator.amount(v, _currency)),
                    ),
                  ),
                  const SizedBox(width: Gaps.md),
                  Expanded(
                    flex: 2,
                    child: HafizDropdownField<String>(
                      label: l10n.fieldCurrency,
                      value: _currency,
                      items: [
                        for (final code in kSupportedCurrencies)
                          DropdownMenuItem<String>(
                            value: code,
                            child: Text(code),
                          ),
                      ],
                      onChanged: (v) => setState(() => _currency = v ?? 'USD'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gaps.lg),
              HafizDropdownField<BillingCycle>(
                label: l10n.fieldBillingCycle,
                value: _cycle,
                items: [
                  for (final c in BillingCycle.values)
                    DropdownMenuItem<BillingCycle>(
                      value: c,
                      child: Text(cycleLabel(l10n, c)),
                    ),
                ],
                onChanged: (v) =>
                    setState(() => _cycle = v ?? BillingCycle.monthly),
              ),
              const SizedBox(height: Gaps.lg),
              HafizDateField(
                label: l10n.fieldStartDate,
                valueText: formatDate(context, _startDate),
                onTap: () => unawaited(_pickDate()),
              ),
              const SizedBox(height: Gaps.lg),
              HafizDropdownField<int>(
                label: l10n.fieldReminder,
                value: _leadDays,
                items: [
                  for (final d in _reminderChoices)
                    DropdownMenuItem<int>(
                      value: d,
                      child: Text(reminderLabel(l10n, d)),
                    ),
                ],
                onChanged: (v) => setState(() => _leadDays = v ?? 0),
              ),
              const SizedBox(height: Gaps.lg),
              HafizTextField(
                label: l10n.fieldPaymentMethod,
                controller: _paymentLabel,
                hintText: l10n.paymentMethodHint,
                textInputAction: TextInputAction.next,
                validator: (v) => err(SubscriptionValidator.paymentLabel(v)),
              ),
              const SizedBox(height: Gaps.lg),
              HafizTextField(
                label: l10n.fieldCardLast4,
                controller: _last4,
                helperText: l10n.last4Helper,
                keyboardType: TextInputType.number,
                maxLength: 4,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => err(SubscriptionValidator.cardLast4(v)),
              ),
              const SizedBox(height: Gaps.lg),
              HafizTextField(
                label: l10n.fieldNotes,
                controller: _notes,
                maxLines: 3,
                validator: (v) => err(SubscriptionValidator.notes(v)),
              ),
              const SizedBox(height: Gaps.section),
              HafizButton(
                label: l10n.save,
                isLoading: _saving,
                onPressed: () => unawaited(_save()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
