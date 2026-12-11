import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../core/widgets/widgets.dart';
import '../l10n/app_localizations.dart';

/// Temporary tab content until each feature screen is built.
class FeaturePlaceholderScreen extends StatelessWidget {
  const FeaturePlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    this.action,
  });

  final String title;
  final IconData icon;

  /// Optional temporary entry point (e.g. Security on Home until Settings exists).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final extra = action;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: title),
            Expanded(
              child: EmptyStateView(
                icon: icon,
                title: l10n.comingSoonTitle,
                message: l10n.comingSoonMessage,
              ),
            ),
            if (extra != null)
              Padding(
                padding: const EdgeInsets.all(Gaps.pageMargin),
                child: extra,
              ),
          ],
        ),
      ),
    );
  }
}
