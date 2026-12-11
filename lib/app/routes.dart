import '../features/lock/domain/pin_flow_mode.dart';

abstract final class AppRoutes {
  // First-run flow
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String createAccount = '/create-account';
  static const String securePrompt = '/secure-prompt';

  // Tabs
  static const String home = '/home';
  static const String subscriptions = '/subscriptions';
  static const String calendar = '/calendar';
  static const String budget = '/budget';
  static const String reports = '/reports';

  // Other
  static const String security = '/security';
  static const String pinFlowBase = '/pin-flow';

  static String pinFlow(PinFlowMode mode, {bool fromOnboarding = false}) {
    final flow = fromOnboarding ? '&flow=onboarding' : '';
    return '$pinFlowBase?mode=${mode.name}$flow';
  }
}
