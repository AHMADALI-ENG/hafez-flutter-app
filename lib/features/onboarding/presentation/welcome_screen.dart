import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// Guest mode is the primary path. Accounts arrive with cloud sync later.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Gaps.section),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: Gaps.section),
                    StatusChip(label: l10n.offlineReady, tone: ChipTone.success),
                    const SizedBox(height: Gaps.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.welcomeTitle,
                        style: context.text.displayLarge,
                      ),
                    ),
                    const SizedBox(height: Gaps.md),
                    Text(
                      l10n.welcomeBody,
                      style: context.text.bodyLarge
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: Gaps.section),
                    HafizCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.shield_outlined, color: cs.primary),
                          const SizedBox(width: Gaps.md),
                          Expanded(
                            child: Text(
                              l10n.guestModeInfo,
                              style: context.text.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gaps.section,
                0,
                Gaps.section,
                Gaps.section,
              ),
              child: Column(
                children: [
                  HafizButton(
                    label: l10n.continueAsGuest,
                    icon: Icons.person_outline,
                    onPressed: () =>
                        unawaited(context.push<void>(AppRoutes.securePrompt)),
                  ),
                  const SizedBox(height: Gaps.sm),
                  HafizButton(
                    label: l10n.signIn,
                    variant: HafizButtonVariant.outline,
                    onPressed: () =>
                        unawaited(context.push<void>(AppRoutes.signIn)),
                  ),
                  const SizedBox(height: Gaps.xs),
                  HafizButton(
                    label: l10n.createAccount,
                    variant: HafizButtonVariant.text,
                    onPressed: () =>
                        unawaited(context.push<void>(AppRoutes.createAccount)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
