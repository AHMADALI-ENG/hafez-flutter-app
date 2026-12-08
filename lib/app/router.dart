import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/widgets.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';
import 'placeholder_screen.dart';

abstract final class AppRoutes {
  static const String home = '/home';
  static const String subscriptions = '/subscriptions';
  static const String calendar = '/calendar';
  static const String budget = '/budget';
  static const String reports = '/reports';
}

/// Builds the app router. A function (not a global) so tests can create their
/// own instance. Auth/app-lock redirects are added in the next batch.
GoRouter createRouter({String initialLocation = AppRoutes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: ErrorStateView(onRetry: () => context.go(AppRoutes.home)),
      ),
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => FeaturePlaceholderScreen(
                  title: AppLocalizations.of(context).titleHome,
                  icon: Icons.home_rounded,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.subscriptions,
                builder: (context, state) => FeaturePlaceholderScreen(
                  title: AppLocalizations.of(context).titleSubscriptions,
                  icon: Icons.subscriptions,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                builder: (context, state) => FeaturePlaceholderScreen(
                  title: AppLocalizations.of(context).titleCalendar,
                  icon: Icons.calendar_month,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.budget,
                builder: (context, state) => FeaturePlaceholderScreen(
                  title: AppLocalizations.of(context).titleBudget,
                  icon: Icons.account_balance_wallet,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                builder: (context, state) => FeaturePlaceholderScreen(
                  title: AppLocalizations.of(context).titleReports,
                  icon: Icons.pie_chart,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = createRouter();
  ref.onDispose(router.dispose);
  return router;
});
