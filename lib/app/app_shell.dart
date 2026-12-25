import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'routes.dart';
import 'tab_history.dart';

/// Persistent bottom navigation: Home, Subs, Calendar, Budget, Settings.
/// Each tab keeps its own navigation stack and scroll position.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return BackButtonListener(
      // System back: first close any screen opened on top of the tabs, then
      // walk back through the tabs the user visited, then leave the app.
      onBackButtonPressed: () async {
        if (GoRouter.of(context).canPop()) return false;
        final previous = ref.read(tabHistoryProvider.notifier).back();
        if (previous == null) return false;
        context.go(AppRoutes.tabPaths[previous]);
        return true;
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              ref.read(tabHistoryProvider.notifier).visit(
                    from: navigationShell.currentIndex,
                    to: index,
                  );
              navigationShell.goBranch(
                index,
                // Tapping the active tab returns to that tab's root screen.
                initialLocation: index == navigationShell.currentIndex,
              );
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.subscriptions_outlined),
                selectedIcon: const Icon(Icons.subscriptions),
                label: l10n.navSubs,
              ),
              NavigationDestination(
                icon: const Icon(Icons.calendar_month_outlined),
                selectedIcon: const Icon(Icons.calendar_month),
                label: l10n.navCalendar,
              ),
              NavigationDestination(
                icon: const Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: const Icon(Icons.account_balance_wallet),
                label: l10n.navBudget,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: l10n.navSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
