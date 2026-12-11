import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/pin_flow_mode.dart';
import '../domain/pin_service.dart';
import 'lock_controller.dart';

/// App lock settings: PIN, biometrics, auto-lock delay.
class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  Future<void> _toggleBiometrics(
    WidgetRef ref,
    AppLocalizations l10n, {
    required bool enable,
  }) async {
    final controller = ref.read(lockControllerProvider.notifier);
    if (enable) {
      await controller.enableBiometrics(l10n.biometricReason);
    } else {
      await controller.disableBiometrics();
    }
  }

  String _delayLabel(AppLocalizations l10n, int seconds) => switch (seconds) {
        0 => l10n.autoLockNow,
        60 => l10n.autoLockOneMinute,
        300 => l10n.autoLockFiveMinutes,
        _ => l10n.autoLockFifteenMinutes,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;
    final lock = ref.watch(lockControllerProvider);
    final controller = ref.read(lockControllerProvider.notifier);
    final biometricsAvailable =
        ref.watch(biometricAvailableProvider).valueOrNull ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.securityTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Gaps.pageMargin),
        children: [
          HafizCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(l10n.appLock),
                  subtitle: Text(
                    lock.enabled ? l10n.appLockOn : l10n.appLockOff,
                  ),
                  value: lock.enabled,
                  onChanged: (on) => unawaited(
                    context.push<void>(
                      AppRoutes.pinFlow(
                        on ? PinFlowMode.create : PinFlowMode.disable,
                      ),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  enabled: lock.enabled,
                  title: Text(l10n.changePin),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: lock.enabled
                      ? () => unawaited(
                            context.push<void>(
                              AppRoutes.pinFlow(PinFlowMode.change),
                            ),
                          )
                      : null,
                ),
                const Divider(),
                SwitchListTile(
                  title: Text(l10n.biometricUnlock),
                  subtitle: biometricsAvailable
                      ? null
                      : Text(l10n.biometricUnavailable),
                  value: lock.biometricsEnabled,
                  onChanged: (lock.enabled && biometricsAvailable)
                      ? (on) => unawaited(
                            _toggleBiometrics(ref, l10n, enable: on),
                          )
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: Gaps.section),
          HafizCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.autoLock, style: context.text.titleMedium),
                const SizedBox(height: Gaps.xs),
                Text(
                  l10n.autoLockHelp,
                  style: context.text.bodySmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: Gaps.md),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (final seconds in LockPrefs.allowedAutoLockSeconds)
                        ButtonSegment<int>(
                          value: seconds,
                          label: Text(_delayLabel(l10n, seconds)),
                        ),
                    ],
                    selected: {lock.autoLockSeconds},
                    onSelectionChanged: lock.enabled
                        ? (selection) => unawaited(
                              controller.setAutoLockSeconds(selection.first),
                            )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
