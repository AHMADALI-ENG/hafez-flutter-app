import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/widgets.dart';
import '../features/auth/presentation/create_account_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/lock/domain/pin_flow_mode.dart';
import '../features/lock/presentation/pin_flow_screen.dart';
import '../features/lock/presentation/security_screen.dart';
import '../features/onboarding/presentation/onboarding_controller.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/secure_prompt_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';
import 'placeholder_screen.dart';
import 'routes.dart';

export 'routes.dart';

const Set<String> _firstRunRoutes = <String>{
  AppRoutes.splash,
  AppRoutes.onboarding,
  AppRoutes.welcome,
  AppRoutes.signIn,
  AppRoutes.createAccount,
  AppRoutes.securePrompt,
};

/// Before onboarding is done only the first-run screens (and the PIN flow they
/// open) are reachable; afterwards those screens are skipped.
String? _redirect(String path, {required bool onboardingDone}) {
  if (onboardingDone && _firstRunRoutes.contains(path)) return AppRoutes.home;
  if (!onboardingDone &&
      !_firstRunRoutes.contains(path) &&
      path != AppRoutes.pinFlowBase) {
    return AppRoutes.splash;
  }
  return null;
}

/// Builds the app router. A function (not a global) so tests can create their
/// own instance. Pass [isOnboardingDone] to enable the first-run redirects.
GoRouter createRouter({
  String initialLocation = AppRoutes.home,
  bool Function()? isOnboardingDone,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: isOnboardingDone == null
        ? null
        : (context, state) => _redirect(
              state.uri.path,
              onboardingDone: isOnboardingDone(),
            ),
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: ErrorStateView(onRetry: () => context.go(AppRoutes.home)),
      ),
    ),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.createAccount,
        builder: (context, state) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.securePrompt,
        builder: (context, state) => const SecurePromptScreen(),
      ),
      GoRoute(
        path: AppRoutes.pinFlowBase,
        builder: (context, state) => PinFlowScreen(
          mode: PinFlowMode.parse(state.uri.queryParameters['mode']),
          fromOnboarding: state.uri.queryParameters['flow'] == 'onboarding',
        ),
      ),
      GoRoute(
        path: AppRoutes.security,
        builder: (context, state) => const SecurityScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) {
                  final l10n = AppLocalizations.of(context);
                  return FeaturePlaceholderScreen(
                    title: l10n.titleHome,
                    icon: Icons.home_rounded,
                    // Temporary: Settings (which will hold this) comes later.
                    action: HafizButton(
                      label: l10n.securityTitle,
                      icon: Icons.lock_outline,
                      variant: HafizButtonVariant.tonal,
                      expand: false,
                      onPressed: () =>
                          unawaited(context.push<void>(AppRoutes.security)),
                    ),
                  );
                },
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
  final done = ref.read(onboardingDoneProvider);
  final router = createRouter(
    initialLocation: done ? AppRoutes.home : AppRoutes.splash,
    isOnboardingDone: () => ref.read(onboardingDoneProvider),
  );
  ref.onDispose(router.dispose);
  return router;
});
