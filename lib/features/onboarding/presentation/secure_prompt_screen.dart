import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../lock/domain/pin_flow_mode.dart';
import 'onboarding_controller.dart';

/// Last first-run step: offer to protect the app with a PIN (skippable).
class SecurePromptScreen extends ConsumerWidget {
  const SecurePromptScreen({super.key});

  Future<void> _skip(BuildContext context, WidgetRef ref) async {
    await ref.read(onboardingDoneProvider.notifier).complete();
    if (!context.mounted) return;
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Gaps.section),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExcludeSemantics(
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: cs.surfaceContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.lock_outline,
                              size: 36,
                              color: cs.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: Gaps.section),
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.securePromptTitle,
                            textAlign: TextAlign.center,
                            style: context.text.headlineLarge,
                          ),
                        ),
                        const SizedBox(height: Gaps.md),
                        Text(
                          l10n.securePromptBody,
                          textAlign: TextAlign.center,
                          style: context.text.bodyLarge
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              HafizButton(
                label: l10n.setUpPin,
                onPressed: () => unawaited(
                  context.push<void>(
                    AppRoutes.pinFlow(
                      PinFlowMode.create,
                      fromOnboarding: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Gaps.sm),
              HafizButton(
                label: l10n.notNow,
                variant: HafizButtonVariant.text,
                onPressed: () => unawaited(_skip(context, ref)),
              ),
              const SizedBox(height: Gaps.xs),
              Text(
                l10n.securePromptFootnote,
                textAlign: TextAlign.center,
                style: context.text.bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
