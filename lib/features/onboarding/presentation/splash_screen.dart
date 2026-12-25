import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// First-run splash. Returning users never see it.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Gaps.section),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(Radii.xl),
                          ),
                          child: Icon(
                            Icons.shield_outlined,
                            size: 48,
                            color: cs.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: Gaps.section),
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.appName,
                          style: context.text.displayLarge,
                        ),
                      ),
                      const SizedBox(height: Gaps.sm),
                      Text(
                        l10n.splashTagline,
                        textAlign: TextAlign.center,
                        style: context.text.bodyLarge
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: Gaps.section),
                      _Badge(
                        icon: Icons.lock_outline,
                        label: l10n.splashBadge,
                      ),
                    ],
                  ),
                ),
              ),
              HafizButton(
                label: l10n.getStarted,
                icon: Icons.arrow_forward,
                onPressed: () =>
                    unawaited(context.push<void>(AppRoutes.onboarding)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(Radii.full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gaps.md, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: cs.primary),
            const SizedBox(width: Gaps.xs + 2),
            Text(
              label,
              style: context.text.labelMedium?.copyWith(color: cs.primary),
            ),
          ],
        ),
      ),
    );
  }
}
