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

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get notNow => 'Not now';

  @override
  String get splashTagline => 'Subscription & Expense Manager';

  @override
  String get splashBadge => 'Local-First Vault';

  @override
  String get getStarted => 'Get Started';

  @override
  String onboardingStep(int current, int total) {
    return '$current of $total';
  }

  @override
  String get onboarding1Title => 'Manage All Your Subscriptions';

  @override
  String get onboarding1Body =>
      'Keep all your monthly and yearly subscriptions organized in one place.';

  @override
  String get onboarding2Title => 'Never Miss a Renewal';

  @override
  String get onboarding2Body =>
      'Get timely reminders before your subscriptions renew.';

  @override
  String get onboarding3Title => 'Take Control of Your Budget';

  @override
  String get onboarding3Body =>
      'Track recurring expenses, understand your spending, and reduce unnecessary costs.';

  @override
  String get continueToHafiz => 'Continue to Hafiz';

  @override
  String get offlineReady => 'Offline Ready';

  @override
  String get welcomeTitle => 'Welcome to Hafiz';

  @override
  String get welcomeBody =>
      'Start immediately on your device with full privacy. No account or internet connection required.';

  @override
  String get guestModeInfo =>
      'Guest mode stores all subscriptions, budgets, and reminders locally on your phone.';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get signIn => 'Sign In';

  @override
  String get createAccount => 'Create Account';

  @override
  String get optionalCloudSync => 'Optional Cloud Sync';

  @override
  String get signInSubtitle => 'Sign in to sync your data across devices.';

  @override
  String get createAccountSubtitle =>
      'Create an account to back up and sync your data.';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldFullName => 'Full name';

  @override
  String get noAccountPrompt => 'Do not have an account?';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get accountsComingSoon =>
      'Accounts and cloud sync are coming in a future update. Your data stays safely on this device.';

  @override
  String get securePromptTitle => 'Protect your data';

  @override
  String get securePromptBody =>
      'Add a 6-digit PIN so only you can open Hafiz. You can also use your fingerprint or face.';

  @override
  String get setUpPin => 'Set up PIN';

  @override
  String get securePromptFootnote =>
      'You can change this anytime in Security settings.';

  @override
  String get lockTitle => 'Hafiz is locked';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get wrongPin => 'Wrong PIN. Try again.';

  @override
  String lockedOutMessage(String time) {
    return 'Too many attempts. Try again in $time.';
  }

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get useBiometrics => 'Use fingerprint or face';

  @override
  String get biometricReason => 'Unlock Hafiz';

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count of $total digits entered';
  }

  @override
  String get pinDelete => 'Delete';

  @override
  String get resetTitle => 'Reset Hafiz?';

  @override
  String get resetMessage =>
      'Without your PIN there is no way to recover your data. Resetting erases all subscriptions, budgets and settings on this device. This cannot be undone.';

  @override
  String get resetConfirm => 'Erase and reset';

  @override
  String get createPinTitle => 'Create a PIN';

  @override
  String get createPinSubtitle => 'Choose 6 digits you can remember.';

  @override
  String get newPinTitle => 'Choose a new PIN';

  @override
  String get confirmPinTitle => 'Confirm your PIN';

  @override
  String get confirmPinSubtitle => 'Enter the same 6 digits again.';

  @override
  String get currentPinTitle => 'Enter your current PIN';

  @override
  String get changePinSubtitle => 'Enter your current PIN to change it.';

  @override
  String get disableLockSubtitle => 'Enter your PIN to turn off app lock.';

  @override
  String get pinMismatch => 'The PINs did not match. Start again.';

  @override
  String get pinTooWeak => 'Choose a less obvious PIN.';

  @override
  String get pinUpdated => 'PIN updated';

  @override
  String get lockTurnedOff => 'App lock turned off';

  @override
  String get biometricOfferTitle => 'Use biometrics too?';

  @override
  String get biometricOfferBody =>
      'Unlock faster with your fingerprint or face. Your PIN always works as a backup.';

  @override
  String get enableBiometrics => 'Enable';

  @override
  String get securityTitle => 'Security';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockOn => 'Hafiz asks for your PIN to open.';

  @override
  String get appLockOff => 'Anyone with your phone can open Hafiz.';

  @override
  String get changePin => 'Change PIN';

  @override
  String get biometricUnlock => 'Fingerprint or face unlock';

  @override
  String get biometricUnavailable => 'Not available on this device';

  @override
  String get autoLock => 'Lock automatically';

  @override
  String get autoLockHelp =>
      'How long Hafiz can stay in the background before it locks.';

  @override
  String get autoLockNow => 'Now';

  @override
  String get autoLockOneMinute => '1 min';

  @override
  String get autoLockFiveMinutes => '5 min';

  @override
  String get autoLockFifteenMinutes => '15 min';

  @override
  String get recoveryTitle => 'We could not open your data';

  @override
  String get recoveryMessage =>
      'Your data is encrypted on this device. Try again first. If it still fails, you can erase local data and start fresh.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get eraseLocalData => 'Erase local data';

  @override
  String get eraseConfirmTitle => 'Erase all local data?';

  @override
  String get eraseConfirmMessage =>
      'This permanently deletes every subscription, budget and setting stored on this device. It cannot be undone.';

  @override
  String get erase => 'Erase';

  @override
  String get restoreBackupSoon =>
      'Restoring from a backup will be available in a later update.';

  @override
  String get addSubscription => 'Add Subscription';

  @override
  String get noSubscriptionsTitle => 'No subscriptions yet';

  @override
  String get noSubscriptionsMessage =>
      'Add your first subscription to start tracking renewals and spending.';

  @override
  String get noResultsTitle => 'No results';

  @override
  String get noResultsMessage => 'Try a different search or filter.';

  @override
  String get noServiceResultsMessage =>
      'No ready-made service matches. You can add it as a custom subscription.';

  @override
  String get searchSubscriptions => 'Search subscriptions';

  @override
  String get searchServices => 'Search services';

  @override
  String get customSubscription => 'Custom subscription';

  @override
  String get filterAll => 'All';

  @override
  String get statusActive => 'Active';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusExpired => 'Expired';

  @override
  String get cycleWeekly => 'Weekly';

  @override
  String get cycleMonthly => 'Monthly';

  @override
  String get cycleQuarterly => 'Quarterly';

  @override
  String get cycleYearly => 'Yearly';

  @override
  String renewsOn(String date) {
    return 'Renews $date';
  }

  @override
  String get newSubscription => 'New subscription';

  @override
  String get editSubscription => 'Edit subscription';

  @override
  String get fieldServiceName => 'Service name';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get fieldCurrency => 'Currency';

  @override
  String get fieldBillingCycle => 'Billing cycle';

  @override
  String get fieldStartDate => 'Start date';

  @override
  String get fieldReminder => 'Reminder';

  @override
  String get fieldPaymentMethod => 'Payment method';

  @override
  String get fieldCardLast4 => 'Card last 4 digits (optional)';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get paymentMethodHint => 'e.g. Visa, Apple Pay';

  @override
  String get last4Helper => 'Digits only. Never enter a full card number.';

  @override
  String get sypAmountHint =>
      'In new Syrian pounds (without the two extra zeros).';

  @override
  String get reminderNone => 'No reminder';

  @override
  String reminderDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get save => 'Save';

  @override
  String get saveFailed => 'Could not save. Please try again.';

  @override
  String get subscriptionAdded => 'Subscription added';

  @override
  String get subscriptionUpdated => 'Subscription updated';

  @override
  String get errorRequired => 'This field is required';

  @override
  String get errorTooLong => 'Too long';

  @override
  String get errorInvalidAmount => 'Enter a valid amount';

  @override
  String get errorTooManyDecimals =>
      'Too many decimal places for this currency';

  @override
  String get errorMustBePositive => 'Amount must be greater than zero';

  @override
  String get errorInvalidLast4 => 'Enter exactly 4 digits';

  @override
  String get subscriptionDetails => 'Subscription details';

  @override
  String get subscriptionNotFound => 'Subscription not found';

  @override
  String get subscriptionNotFoundMessage => 'It may have been deleted.';

  @override
  String get nextRenewal => 'Next renewal';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get reactivate => 'Reactivate';

  @override
  String get cancelSubscription => 'Cancel subscription';

  @override
  String get delete => 'Delete';

  @override
  String confirmPauseTitle(String name) {
    return 'Pause $name?';
  }

  @override
  String get confirmPauseMessage =>
      'It will not count in your totals or send reminders until you resume it.';

  @override
  String confirmCancelTitle(String name) {
    return 'Cancel $name?';
  }

  @override
  String get confirmCancelMessage =>
      'It is marked as cancelled and stays in your list, but it is no longer counted. This does not cancel it with the provider.';

  @override
  String confirmDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get confirmDeleteMessage =>
      'This removes it from your list. This cannot be undone.';

  @override
  String get upcomingRenewals => 'Upcoming renewals';

  @override
  String get seeAll => 'See all';

  @override
  String get monthlyTotal => 'Monthly total';

  @override
  String activeSubscriptionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active subscriptions',
      one: '1 active subscription',
      zero: 'No active subscriptions',
    );
    return '$_temp0';
  }

  @override
  String excludedNoRate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions are not counted: no exchange rate set.',
      one: '1 subscription is not counted: no exchange rate set.',
    );
    return '$_temp0';
  }

  @override
  String get navSettings => 'Settings';

  @override
  String get titleSettings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get securityRowSubtitle => 'App lock, PIN and biometrics';

  @override
  String get moreSettingsSoon => 'More settings arrive in upcoming updates.';

  @override
  String get reportsCardSubtitle => 'See where your money goes';
}
