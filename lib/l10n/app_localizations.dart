import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Hafiz'**
  String get appName;

  /// No description provided for @dbReady.
  ///
  /// In en, this message translates to:
  /// **'Encrypted vault ready'**
  String get dbReady;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSubs.
  ///
  /// In en, this message translates to:
  /// **'Subs'**
  String get navSubs;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get navBudget;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @titleHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get titleHome;

  /// No description provided for @titleSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get titleSubscriptions;

  /// No description provided for @titleCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get titleCalendar;

  /// No description provided for @titleBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get titleBudget;

  /// No description provided for @titleReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get titleReports;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'This screen is built in an upcoming batch.'**
  String get comingSoonMessage;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get errorMessage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Subscription & Expense Manager'**
  String get splashTagline;

  /// No description provided for @splashBadge.
  ///
  /// In en, this message translates to:
  /// **'Local-First Vault'**
  String get splashBadge;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @onboardingStep.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String onboardingStep(int current, int total);

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Manage All Your Subscriptions'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Keep all your monthly and yearly subscriptions organized in one place.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Never Miss a Renewal'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Get timely reminders before your subscriptions renew.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Take Control of Your Budget'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Track recurring expenses, understand your spending, and reduce unnecessary costs.'**
  String get onboarding3Body;

  /// No description provided for @continueToHafiz.
  ///
  /// In en, this message translates to:
  /// **'Continue to Hafiz'**
  String get continueToHafiz;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline Ready'**
  String get offlineReady;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Hafiz'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Start immediately on your device with full privacy. No account or internet connection required.'**
  String get welcomeBody;

  /// No description provided for @guestModeInfo.
  ///
  /// In en, this message translates to:
  /// **'Guest mode stores all subscriptions, budgets, and reminders locally on your phone.'**
  String get guestModeInfo;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @optionalCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Optional Cloud Sync'**
  String get optionalCloudSync;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync your data across devices.'**
  String get signInSubtitle;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to back up and sync your data.'**
  String get createAccountSubtitle;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @fieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fieldFullName;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Do not have an account?'**
  String get noAccountPrompt;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// No description provided for @accountsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Accounts and cloud sync are coming in a future update. Your data stays safely on this device.'**
  String get accountsComingSoon;

  /// No description provided for @securePromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your data'**
  String get securePromptTitle;

  /// No description provided for @securePromptBody.
  ///
  /// In en, this message translates to:
  /// **'Add a 6-digit PIN so only you can open Hafiz. You can also use your fingerprint or face.'**
  String get securePromptBody;

  /// No description provided for @setUpPin.
  ///
  /// In en, this message translates to:
  /// **'Set up PIN'**
  String get setUpPin;

  /// No description provided for @securePromptFootnote.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Security settings.'**
  String get securePromptFootnote;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Hafiz is locked'**
  String get lockTitle;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Try again.'**
  String get wrongPin;

  /// No description provided for @lockedOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {time}.'**
  String lockedOutMessage(String time);

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get forgotPin;

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face'**
  String get useBiometrics;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Hafiz'**
  String get biometricReason;

  /// No description provided for @pinDigitsEntered.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} digits entered'**
  String pinDigitsEntered(int count, int total);

  /// No description provided for @pinDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get pinDelete;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Hafiz?'**
  String get resetTitle;

  /// No description provided for @resetMessage.
  ///
  /// In en, this message translates to:
  /// **'Without your PIN there is no way to recover your data. Resetting erases all subscriptions, budgets and settings on this device. This cannot be undone.'**
  String get resetMessage;

  /// No description provided for @resetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Erase and reset'**
  String get resetConfirm;

  /// No description provided for @createPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a PIN'**
  String get createPinTitle;

  /// No description provided for @createPinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose 6 digits you can remember.'**
  String get createPinSubtitle;

  /// No description provided for @newPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new PIN'**
  String get newPinTitle;

  /// No description provided for @confirmPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get confirmPinTitle;

  /// No description provided for @confirmPinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the same 6 digits again.'**
  String get confirmPinSubtitle;

  /// No description provided for @currentPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get currentPinTitle;

  /// No description provided for @changePinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN to change it.'**
  String get changePinSubtitle;

  /// No description provided for @disableLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to turn off app lock.'**
  String get disableLockSubtitle;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs did not match. Start again.'**
  String get pinMismatch;

  /// No description provided for @pinTooWeak.
  ///
  /// In en, this message translates to:
  /// **'Choose a less obvious PIN.'**
  String get pinTooWeak;

  /// No description provided for @pinUpdated.
  ///
  /// In en, this message translates to:
  /// **'PIN updated'**
  String get pinUpdated;

  /// No description provided for @lockTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'App lock turned off'**
  String get lockTurnedOff;

  /// No description provided for @biometricOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics too?'**
  String get biometricOfferTitle;

  /// No description provided for @biometricOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock faster with your fingerprint or face. Your PIN always works as a backup.'**
  String get biometricOfferBody;

  /// No description provided for @enableBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enableBiometrics;

  /// No description provided for @securityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityTitle;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockOn.
  ///
  /// In en, this message translates to:
  /// **'Hafiz asks for your PIN to open.'**
  String get appLockOn;

  /// No description provided for @appLockOff.
  ///
  /// In en, this message translates to:
  /// **'Anyone with your phone can open Hafiz.'**
  String get appLockOff;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face unlock'**
  String get biometricUnlock;

  /// No description provided for @biometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available on this device'**
  String get biometricUnavailable;

  /// No description provided for @autoLock.
  ///
  /// In en, this message translates to:
  /// **'Lock automatically'**
  String get autoLock;

  /// No description provided for @autoLockHelp.
  ///
  /// In en, this message translates to:
  /// **'How long Hafiz can stay in the background before it locks.'**
  String get autoLockHelp;

  /// No description provided for @autoLockNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get autoLockNow;

  /// No description provided for @autoLockOneMinute.
  ///
  /// In en, this message translates to:
  /// **'1 min'**
  String get autoLockOneMinute;

  /// No description provided for @autoLockFiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'5 min'**
  String get autoLockFiveMinutes;

  /// No description provided for @autoLockFifteenMinutes.
  ///
  /// In en, this message translates to:
  /// **'15 min'**
  String get autoLockFifteenMinutes;

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'We could not open your data'**
  String get recoveryTitle;

  /// No description provided for @recoveryMessage.
  ///
  /// In en, this message translates to:
  /// **'Your data is encrypted on this device. Try again first. If it still fails, you can erase local data and start fresh.'**
  String get recoveryMessage;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @eraseLocalData.
  ///
  /// In en, this message translates to:
  /// **'Erase local data'**
  String get eraseLocalData;

  /// No description provided for @eraseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase all local data?'**
  String get eraseConfirmTitle;

  /// No description provided for @eraseConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes every subscription, budget and setting stored on this device. It cannot be undone.'**
  String get eraseConfirmMessage;

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get erase;

  /// No description provided for @restoreBackupSoon.
  ///
  /// In en, this message translates to:
  /// **'Restoring from a backup will be available in a later update.'**
  String get restoreBackupSoon;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
