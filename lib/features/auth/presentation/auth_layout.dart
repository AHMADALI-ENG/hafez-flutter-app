import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// Shared layout for the Sign in / Create account screens.
///
/// Accounts need the cloud backend, which is not built yet, so the form is a
/// disabled preview with an explanation. We deliberately do not fake a login.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.submitLabel,
    required this.switchPrompt,
    required this.switchLabel,
    required this.onSwitch,
  });

  final String title;
  final String subtitle;
  final List<Widget> fields;
  final String submitLabel;
  final String switchPrompt;
  final String switchLabel;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Gaps.section),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusChip(
                label: l10n.optionalCloudSync,
                tone: ChipTone.neutral,
              ),
            ),
            const SizedBox(height: Gaps.lg),
            Semantics(
              header: true,
              child: Text(title, style: context.text.headlineLarge),
            ),
            const SizedBox(height: Gaps.sm),
            Text(
              subtitle,
              style: context.text.bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: Gaps.section),
            for (final field in fields) ...[
              field,
              const SizedBox(height: Gaps.lg),
            ],
            HafizCard(
              color: cs.surfaceContainer,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: cs.primary),
                  const SizedBox(width: Gaps.md),
                  Expanded(
                    child: Text(
                      l10n.accountsComingSoon,
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gaps.lg),
            HafizButton(label: submitLabel, onPressed: null),
            const SizedBox(height: Gaps.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    switchPrompt,
                    style: context.text.bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
                TextButton(onPressed: onSwitch, child: Text(switchLabel)),
              ],
            ),
            const SizedBox(height: Gaps.sm),
            HafizButton(
              label: l10n.continueAsGuest,
              variant: HafizButtonVariant.outline,
              onPressed: () =>
                  unawaited(context.push<void>(AppRoutes.securePrompt)),
            ),
          ],
        ),
      ),
    );
  }
}
