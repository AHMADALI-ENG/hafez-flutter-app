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
  static const String settings = '/settings';

  /// Bottom-bar order. Reports is NOT a tab: it opens full screen.
  static const List<String> tabPaths = <String>[
    home,
    subscriptions,
    calendar,
    budget,
    settings,
  ];

  /// Full-screen (opened from Home).
  static const String reports = '/reports';

  // Subscriptions (full-screen, outside the tab bar)
  static const String addSubscription = '/add-subscription';
  static const String subscriptionFormBase = '/subscription-form';
  static const String subscriptionBase = '/subscription';

  // Other
  static const String security = '/security';
  static const String pinFlowBase = '/pin-flow';

  /// New subscription (optionally from a template) or edit when [editId] is set.
  static String subscriptionForm({String? templateKey, String? editId}) {
    final params = <String, String>{
      if (templateKey != null) 'template': templateKey,
      if (editId != null) 'id': editId,
    };
    return Uri(
      path: subscriptionFormBase,
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  static String subscriptionDetails(String id) => '$subscriptionBase/$id';

  static String pinFlow(PinFlowMode mode, {bool fromOnboarding = false}) {
    final flow = fromOnboarding ? '&flow=onboarding' : '';
    return '$pinFlowBase?mode=${mode.name}$flow';
  }
}
