import 'package:flutter/material.dart';

import '../core/widgets/widgets.dart';
import '../l10n/app_localizations.dart';
import 'tab_history.dart';

/// Temporary content until a feature screen is built. As a tab it shows the
/// tab header; with [showAppBar] it is a full screen with a back arrow.
class FeaturePlaceholderScreen extends StatelessWidget {
  const FeaturePlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    this.showAppBar = false,
  });

  final String title;
  final IconData icon;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final content = EmptyStateView(
      icon: icon,
      title: l10n.comingSoonTitle,
      message: l10n.comingSoonMessage,
    );

    if (showAppBar) {
      return Scaffold(appBar: AppBar(title: Text(title)), body: content);
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: title, leading: const TabBackButton()),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}
