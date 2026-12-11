import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_reset_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/pin_policy.dart';
import '../domain/pin_service.dart';
import 'lock_controller.dart';
import 'lock_format.dart';
import 'widgets/pin_pad.dart';

/// Full-screen PIN prompt shown by [LockGate] while the app is locked.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String _pin = '';
  bool _wrong = false;
  bool _busy = false;
  Duration? _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_start());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final remaining = await ref.read(pinServiceProvider).remainingLockout();
    if (!mounted) return;
    if (remaining != null) _startCountdown(remaining);
    await _tryBiometrics();
  }

  Future<void> _tryBiometrics() async {
    if (!ref.read(lockControllerProvider).biometricsEnabled) return;
    final reason = AppLocalizations.of(context).biometricReason;
    await ref
        .read(lockControllerProvider.notifier)
        .unlockWithBiometrics(reason);
  }

  void _startCountdown(Duration duration) {
    _timer?.cancel();
    setState(() {
      _remaining = duration;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final current = _remaining;
      if (current == null) {
        timer.cancel();
        return;
      }
      final next = current - const Duration(seconds: 1);
      if (next <= Duration.zero) {
        timer.cancel();
        setState(() {
          _remaining = null;
        });
      } else {
        setState(() {
          _remaining = next;
        });
      }
    });
  }

  void _onDigit(int digit) {
    if (_busy || _remaining != null || _pin.length >= PinPolicy.length) return;
    setState(() {
      _pin += '$digit';
      _wrong = false;
    });
    if (_pin.length == PinPolicy.length) unawaited(_submit());
  }

  void _onBackspace() {
    if (_busy || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _wrong = false;
    });
  }

  Future<void> _submit() async {
    final entered = _pin;
    setState(() {
      _busy = true;
    });
    final result =
        await ref.read(lockControllerProvider.notifier).verify(entered);
    if (!mounted) return;
    if (result.isOk) return; // LockGate removes this screen.

    setState(() {
      _busy = false;
      _pin = '';
      _wrong = result.status == PinVerifyStatus.wrong;
    });
    final retry = result.retryAfter;
    if (retry != null) _startCountdown(retry);
  }

  Future<void> _forgotPin() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showHafizConfirmDialog(
      context,
      title: l10n.resetTitle,
      message: l10n.resetMessage,
      confirmLabel: l10n.resetConfirm,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(appResetProvider)();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lockState = ref.watch(lockControllerProvider);
    final remaining = _remaining;

    final String? error = remaining != null
        ? l10n.lockedOutMessage(formatLockout(remaining))
        : (_wrong ? l10n.wrongPin : null);

    return Scaffold(
      body: PinEntryView(
        title: l10n.lockTitle,
        subtitle: l10n.enterPin,
        filled: _pin.length,
        errorText: error,
        enabled: remaining == null,
        busy: _busy,
        onDigit: _onDigit,
        onBackspace: _onBackspace,
        leading: lockState.biometricsEnabled
            ? IconButton(
                onPressed: _busy ? null : () => unawaited(_tryBiometrics()),
                icon: const Icon(Icons.fingerprint, size: 32),
                tooltip: l10n.useBiometrics,
              )
            : null,
        footer: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: TextButton(
            onPressed: _busy ? null : () => unawaited(_forgotPin()),
            child: Text(l10n.forgotPin),
          ),
        ),
      ),
    );
  }
}
