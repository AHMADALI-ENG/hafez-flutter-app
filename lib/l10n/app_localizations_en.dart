// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Hafiz';

  @override
  String get dbReady => 'Encrypted vault ready';

  @override
  String get navHome => 'Home';

  @override
  String get navSubs => 'Subs';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navBudget => 'Budget';

  @override
  String get navReports => 'Reports';

  @override
  String get titleHome => 'Home';

  @override
  String get titleSubscriptions => 'Subscriptions';

  @override
  String get titleCalendar => 'Calendar';

  @override
  String get titleBudget => 'Budget';

  @override
  String get titleReports => 'Reports';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonMessage => 'This screen is built in an upcoming batch.';

  @override
  String get loading => 'Loading…';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorMessage => 'Please try again.';

  @override
  String get retry => 'Retry';
}
