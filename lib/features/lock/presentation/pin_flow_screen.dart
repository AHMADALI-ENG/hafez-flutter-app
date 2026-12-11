import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../domain/pin_flow_mode.dart';
import '../domain/pin_policy.dart';
import '../domain/pin_service.dart';
import 'lock_controller.dart';
import 'lock_format.dart';
import 'widgets/pin_pad.dart';

enum _Stage { current, create, confirm, biometric }

/// Create / change / remove the PIN. One screen, driven by [PinFlowMode].
class PinFlowScreen extends ConsumerStatefulWidget {
  const PinFlowScreen({
    super.key,
    required this.mode,
    this.fromOnboarding = false,
  });

  final PinFlowMode mode;

  /// When true, finishing marks onboarding complete and opens the app.
  final bool fromOnboarding;

  @override
  ConsumerState<PinFlowScreen> createState() => _PinFlowScreenState();
}

class _PinFlowScreenState extends ConsumerState<PinFlowScreen> {
  late _Stage _stage =
      widget.mode == PinFlowMode.create ? _Stage.create : _Stage.current;
  String _pin = '';
  String? _firstPin;
  String? _error;
  bool _busy = false;

  void _onDigit(int digit) {
    if (_busy || _pin.length >= PinPolicy.length) return;
    setState(() {
      _pin += '$digit';
      _error = null;
    });
    if (_pin.length == PinPolicy.length) unawaited(_onComplete());
  }

  void _onBackspace() {
    if (_busy || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = null;
    });
  }

  Future<void> _onComplete() async {
    final l10n = AppLocalizations.of(context);
    final entered = _pin;
    switch (_stage) {
      case _Stage.current:
        await _checkCurrent(entered, l10n);
      case _Stage.create:
        _handleCreate(entered, l10n);
      case _Stage.confirm:
        await _handleConfirm(entered, l10n);
      case _Stage.biometric:
        break;
    }
  }

  String _errorFor(PinVerifyResult result, AppLocalizations l10n) {
    final retry = result.retryAfter;
    if (retry != null) return l10n.lockedOutMessage(formatLockout(retry));
    return l10n.wrongPin;
  }

  Future<void> _checkCurrent(String entered, AppLocalizations l10n) async {
    setState(() {
      _busy = true;
    });
    final controller = ref.read(lockControllerProvider.notifier);
    final result = await controller.checkPin(entered);
    if (!mounted) return;

    if (!result.isOk) {
      setState(() {
        _busy = false;
        _pin = '';
        _error = _errorFor(result, l10n);
      });
      return;
    }

    if (widget.mode == PinFlowMode.disable) {
      await controller.disable();
      if (!mounted) return;
      _showMessage(l10n.lockTurnedOff);
      context.pop();
      return;
    }

    setState(() {
      _busy = false;
      _pin = '';
      _stage = _Stage.create;
    });
  }

  void _handleCreate(String entered, AppLocalizations l10n) {
    if (PinPolicy.isTooWeak(entered)) {
      setState(() {
        _pin = '';
        _error = l10n.pinTooWeak;
      });
      return;
    }
    setState(() {
      _firstPin = entered;
      _pin = '';
      _stage = _Stage.confirm;
    });
  }

  Future<void> _handleConfirm(String entered, AppLocalizations l10n) async {
    if (entered != _firstPin) {
      setState(() {
        _pin = '';
        _firstPin = null;
        _stage = _Stage.create;
        _error = l10n.pinMismatch;
      });
      return;
    }

    setState(() {
      _busy = true;
    });
    await ref.read(lockControllerProvider.notifier).setPin(entered);
    if (!mounted) return;

    final offerBiometrics = widget.mode == PinFlowMode.create &&
        await ref.read(biometricAuthProvider).isAvailable();
    if (!mounted) return;

    if (offerBiometrics) {
      setState(() {
        _busy = false;
        _pin = '';
        _firstPin = null;
        _stage = _Stage.biometric;
      });
      return;
    }

    if (widget.mode == PinFlowMode.change) _showMessage(l10n.pinUpdated);
    await _finish();
  }

  Future<void> _enableBiometrics() async {
    final reason = AppLocalizations.of(context).biometricReason;
    setState(() {
      _busy = true;
    });
    await ref.read(lockControllerProvider.notifier).enableBiometrics(reason);
    if (!mounted) return;
    await _finish();
  }

  Future<void> _finish() async {
    if (widget.fromOnboarding) {
      await ref.read(onboardingDoneProvider.notifier).complete();
      if (!mounted) return;
      context.go(AppRoutes.home);
    } else {
      context.pop();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _title(AppLocalizations l10n) => switch (_stage) {
        _Stage.current => l10n.currentPinTitle,
        _Stage.create => widget.mode == PinFlowMode.change
            ? l10n.newPinTitle
            : l10n.createPinTitle,
        _Stage.confirm => l10n.confirmPinTitle,
        _Stage.biometric => l10n.biometricOfferTitle,
      };

  String? _subtitle(AppLocalizations l10n) => switch (_stage) {
        _Stage.current => widget.mode == PinFlowMode.disable
            ? l10n.disableLockSubtitle
            : l10n.changePinSubtitle,
        _Stage.create => l10n.createPinSubtitle,
        _Stage.confirm => l10n.confirmPinSubtitle,
        _Stage.biometric => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(),
      body: _stage == _Stage.biometric
          ? _BiometricOffer(
              busy: _busy,
              onEnable: () => unawaited(_enableBiometrics()),
              onSkip: () => unawaited(_finish()),
            )
          : PinEntryView(
              title: _title(l10n),
              subtitle: _subtitle(l10n),
              filled: _pin.length,
              errorText: _error,
              busy: _busy,
              onDigit: _onDigit,
              onBackspace: _onBackspace,
            ),
    );
  }
}

class _BiometricOffer extends StatelessWidget {
  const _BiometricOffer({
    required this.busy,
    required this.onEnable,
    required this.onSkip,
  });

  final bool busy;
  final VoidCallback onEnable;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Gaps.section),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.fingerprint, size: 36, color: cs.primary),
                  ),
                ),
                const SizedBox(height: Gaps.lg),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.biometricOfferTitle,
                    textAlign: TextAlign.center,
                    style: context.text.headlineMedium,
                  ),
                ),
                const SizedBox(height: Gaps.sm),
                Text(
                  l10n.biometricOfferBody,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: Gaps.section + Gaps.sm),
                HafizButton(
                  label: l10n.enableBiometrics,
                  isLoading: busy,
                  onPressed: busy ? null : onEnable,
                ),
                const SizedBox(height: Gaps.sm),
                HafizButton(
                  label: l10n.notNow,
                  variant: HafizButtonVariant.text,
                  onPressed: busy ? null : onSkip,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
