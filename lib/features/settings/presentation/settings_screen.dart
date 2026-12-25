import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/tab_history.dart';
import '../../../core/settings/settings_repository.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// Settings tab. More sections (currency, notifications, data, about) arrive
/// in later batches.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cs = context.colors;
    final mode = ref.watch(themeModeProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: Gaps.section),
          children: [
            ScreenHeader(
              title: l10n.titleSettings,
              leading: const TabBackButton(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gaps.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HafizCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.appearance, style: context.text.titleMedium),
                        const SizedBox(height: Gaps.md),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                label: Text(l10n.themeLight),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                label: Text(l10n.themeDark),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.system,
                                label: Text(l10n.themeSystem),
                              ),
                            ],
                            selected: {mode},
                            onSelectionChanged: (selection) => unawaited(
                              ref
                                  .read(themeModeProvider.notifier)
                                  .setMode(selection.first),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gaps.lg),
                  HafizCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(Icons.lock_outline, color: cs.primary),
                      title: Text(l10n.securityTitle),
                      subtitle: Text(l10n.securityRowSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          unawaited(context.push<void>(AppRoutes.security)),
                    ),
                  ),
                  const SizedBox(height: Gaps.lg),
                  Text(
                    l10n.moreSettingsSoon,
                    style: context.text.bodySmall
                        ?.copyWith(color: cs.onSurfaceVariant),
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
