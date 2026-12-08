import 'package:flutter/material.dart';

import '../core/widgets/widgets.dart';
import '../l10n/app_localizations.dart';

/// Temporary tab content until each feature screen is built.
class FeaturePlaceholderScreen extends StatelessWidget {
  const FeaturePlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
          ],
        ),
      ),
    );
  }
}
