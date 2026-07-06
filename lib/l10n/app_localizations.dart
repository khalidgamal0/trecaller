import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// App title
  ///
  /// In en, this message translates to:
  /// **'Manho'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageAr.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageAr;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @profileTab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTab;

  /// No description provided for @dialerTab.
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get dialerTab;

  /// No description provided for @spamTab.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get spamTab;

  /// No description provided for @homeTab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTab;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @myProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, email, and profile picture'**
  String get myProfileSubtitle;

  /// No description provided for @blockedNumbers.
  ///
  /// In en, this message translates to:
  /// **'Blocked Numbers'**
  String get blockedNumbers;

  /// No description provided for @blockedNumbersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View and manage blocked numbers'**
  String get blockedNumbersSubtitle;

  /// No description provided for @generalSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalSection;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn how your data is protected'**
  String get privacyPolicySubtitle;

  /// No description provided for @securitySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securitySection;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account'**
  String get signOutSubtitle;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account and all its data'**
  String get deleteAccountSubtitle;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @userLabel.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userLabel;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,'**
  String get welcomeBack;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @operatingSystem.
  ///
  /// In en, this message translates to:
  /// **'Operating System'**
  String get operatingSystem;

  /// No description provided for @android.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get android;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account?\n\nAll your data will be permanently deleted and cannot be recovered. This includes search history, uploaded contacts, and spam reports.'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account deleted successfully'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while deleting your account'**
  String get deleteAccountError;

  /// No description provided for @noUserLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'No user is logged in'**
  String get noUserLoggedIn;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutConfirm;

  /// No description provided for @blockedNumbersTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked Numbers'**
  String get blockedNumbersTitle;

  /// No description provided for @blockedNumbersError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading blocked numbers'**
  String get blockedNumbersError;

  /// No description provided for @blockedNumbersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No blocked numbers'**
  String get blockedNumbersEmpty;

  /// No description provided for @blockedNumbersEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'When you block a number, it will appear here'**
  String get blockedNumbersEmptySubtitle;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @unblockSuccess.
  ///
  /// In en, this message translates to:
  /// **'Unblocked from system'**
  String get unblockSuccess;

  /// No description provided for @unblockFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to unblock'**
  String get unblockFailed;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicyLastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last updated: January 1, 2026'**
  String get privacyPolicyLastUpdate;

  /// No description provided for @privacyPolicyIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get privacyPolicyIntroTitle;

  /// No description provided for @privacyPolicyIntroBody.
  ///
  /// In en, this message translates to:
  /// **'At Manho, we are committed to protecting your privacy and personal data. This Privacy Policy explains how we collect, use, and safeguard the information you provide when using the Manho application.'**
  String get privacyPolicyIntroBody;

  /// No description provided for @privacyPolicyDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Data We Collect'**
  String get privacyPolicyDataTitle;

  /// No description provided for @privacyPolicyDataBody.
  ///
  /// In en, this message translates to:
  /// **'When you use Manho, we may collect the following data:\n\n• Contact names and phone numbers (with your explicit consent)\n• Your account phone number\n• Search history for phone numbers\n• Spam reports you submit\n• Device and advertising identifiers'**
  String get privacyPolicyDataBody;

  /// No description provided for @privacyPolicyUseTitle.
  ///
  /// In en, this message translates to:
  /// **'How We Use Your Data'**
  String get privacyPolicyUseTitle;

  /// No description provided for @privacyPolicyUseBody.
  ///
  /// In en, this message translates to:
  /// **'We use the collected data for the following purposes:\n\n• Identifying unknown callers and displaying their names\n• Improving our spam database\n• Automatically blocking spam numbers\n• Providing a personalized user experience\n• Improving application performance and reliability'**
  String get privacyPolicyUseBody;

  /// No description provided for @privacyPolicyProtectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Protection'**
  String get privacyPolicyProtectionTitle;

  /// No description provided for @privacyPolicyProtectionBody.
  ///
  /// In en, this message translates to:
  /// **'We take your data security seriously:\n\n• Phone numbers are hashed using SHA-256 before storage\n• Your data is never sold or shared with third parties\n• We use secure (HTTPS) connections for data transfer\n• Data is stored on secure servers with restricted access\n• We apply data minimization — we collect only what we need'**
  String get privacyPolicyProtectionBody;

  /// No description provided for @privacyPolicyRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Rights'**
  String get privacyPolicyRightsTitle;

  /// No description provided for @privacyPolicyRightsBody.
  ///
  /// In en, this message translates to:
  /// **'You have the following rights regarding your data:\n\n• Access your personal data and request a copy\n• Correct any inaccurate data\n• Delete your account and all associated data\n• Withdraw consent for contact sharing at any time\n• File a complaint with the relevant regulatory authority'**
  String get privacyPolicyRightsBody;

  /// No description provided for @privacyPolicyConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get privacyPolicyConsentTitle;

  /// No description provided for @privacyPolicyConsentBody.
  ///
  /// In en, this message translates to:
  /// **'By using Manho, you consent to the collection and use of your data in accordance with this Privacy Policy. You may withdraw your consent at any time by deleting your account from the in-app settings.'**
  String get privacyPolicyConsentBody;

  /// No description provided for @privacyPolicyContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get privacyPolicyContactTitle;

  /// No description provided for @privacyPolicyContactBody.
  ///
  /// In en, this message translates to:
  /// **'If you have any questions about this Privacy Policy or our privacy practices, please contact us at: support@manho.app'**
  String get privacyPolicyContactBody;

  /// No description provided for @privacyPolicyUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Policy Updates'**
  String get privacyPolicyUpdatesTitle;

  /// No description provided for @privacyPolicyUpdatesBody.
  ///
  /// In en, this message translates to:
  /// **'We may update this Privacy Policy from time to time. We will notify you of any material changes through the application or via email. We recommend reviewing this page periodically for the latest updates.'**
  String get privacyPolicyUpdatesBody;

  /// No description provided for @privacyPolicyFooter.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Manho. All rights reserved.'**
  String get privacyPolicyFooter;

  /// No description provided for @spamTitle.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get spamTitle;

  /// No description provided for @spamRecentCalls.
  ///
  /// In en, this message translates to:
  /// **'Recent spam calls'**
  String get spamRecentCalls;

  /// No description provided for @spamBlockedCalls.
  ///
  /// In en, this message translates to:
  /// **'Blocked spam calls'**
  String get spamBlockedCalls;

  /// No description provided for @spamLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get spamLast30Days;

  /// No description provided for @spamAutoBlocked.
  ///
  /// In en, this message translates to:
  /// **'Auto blocked'**
  String get spamAutoBlocked;

  /// No description provided for @spamManualBlocked.
  ///
  /// In en, this message translates to:
  /// **'Manual blocked'**
  String get spamManualBlocked;

  /// No description provided for @spamReported.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get spamReported;

  /// No description provided for @spamLoadingError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data'**
  String get spamLoadingError;

  /// No description provided for @spamLoadingErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get spamLoadingErrorSubtitle;

  /// No description provided for @spamEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No spam calls detected'**
  String get spamEmptyTitle;

  /// No description provided for @spamEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'You are currently protected from spam calls.'**
  String get spamEmptySubtitle;

  /// No description provided for @dialerHint.
  ///
  /// In en, this message translates to:
  /// **'Press the numbers to call'**
  String get dialerHint;

  /// No description provided for @dialerUnknownNumber.
  ///
  /// In en, this message translates to:
  /// **'Unknown number'**
  String get dialerUnknownNumber;

  /// No description provided for @dialerSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get dialerSearching;

  /// No description provided for @dialerSpamWarning.
  ///
  /// In en, this message translates to:
  /// **'Likely spam'**
  String get dialerSpamWarning;

  /// No description provided for @dialerReports.
  ///
  /// In en, this message translates to:
  /// **'reports'**
  String get dialerReports;

  /// No description provided for @dialerPasteFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard:'**
  String get dialerPasteFromClipboard;

  /// No description provided for @dialerCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get dialerCall;

  /// No description provided for @dialerVoiceCall.
  ///
  /// In en, this message translates to:
  /// **'Voice call'**
  String get dialerVoiceCall;

  /// No description provided for @dialerSendSms.
  ///
  /// In en, this message translates to:
  /// **'Send SMS'**
  String get dialerSendSms;

  /// No description provided for @dialerShareWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Share via WhatsApp'**
  String get dialerShareWhatsApp;

  /// No description provided for @dialerReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Report Spam'**
  String get dialerReportSpam;

  /// No description provided for @dialerReportSpamTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Spam'**
  String get dialerReportSpamTitle;

  /// No description provided for @dialerReportSpamConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to report the number {number} as spam?'**
  String dialerReportSpamConfirm(Object number);

  /// No description provided for @dialerReportSpamSuccess.
  ///
  /// In en, this message translates to:
  /// **'Number reported'**
  String get dialerReportSpamSuccess;

  /// No description provided for @dialerReportSpamFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to report, please try again'**
  String get dialerReportSpamFailed;

  /// No description provided for @dialerBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block & Report'**
  String get dialerBlockTitle;

  /// No description provided for @dialerBlockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to block the number {number} and report it as spam?'**
  String dialerBlockConfirm(Object number);

  /// No description provided for @dialerBlockSuccess.
  ///
  /// In en, this message translates to:
  /// **'Blocked at system level and reported successfully'**
  String get dialerBlockSuccess;

  /// No description provided for @dialerBlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to block, please try again'**
  String get dialerBlockFailed;

  /// No description provided for @dialerUnblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock Number'**
  String get dialerUnblockTitle;

  /// No description provided for @dialerUnblockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to unblock the number {number}?'**
  String dialerUnblockConfirm(Object number);

  /// No description provided for @dialerAlternateNames.
  ///
  /// In en, this message translates to:
  /// **'Alternate names'**
  String get dialerAlternateNames;

  /// No description provided for @dialerNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network:'**
  String get dialerNetwork;

  /// No description provided for @dialerMatchType.
  ///
  /// In en, this message translates to:
  /// **'Match type:'**
  String get dialerMatchType;

  /// No description provided for @dialerMatchExactPhone.
  ///
  /// In en, this message translates to:
  /// **'Exact phone'**
  String get dialerMatchExactPhone;

  /// No description provided for @dialerMatchExactName.
  ///
  /// In en, this message translates to:
  /// **'Exact name'**
  String get dialerMatchExactName;

  /// No description provided for @dialerMatchFuzzyName.
  ///
  /// In en, this message translates to:
  /// **'Similar name'**
  String get dialerMatchFuzzyName;

  /// No description provided for @dialerSafeNumber.
  ///
  /// In en, this message translates to:
  /// **'Safe number'**
  String get dialerSafeNumber;

  /// No description provided for @dialerSpamNumber.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get dialerSpamNumber;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchByNumber.
  ///
  /// In en, this message translates to:
  /// **'Search by number'**
  String get searchByNumber;

  /// No description provided for @searchByName.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get searchByName;

  /// No description provided for @searchWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get searchWhatsApp;

  /// No description provided for @searchRemoveNumber.
  ///
  /// In en, this message translates to:
  /// **'Remove your number from the app'**
  String get searchRemoveNumber;

  /// No description provided for @searchDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting...'**
  String get searchDeleting;

  /// No description provided for @searchByNumberOrName.
  ///
  /// In en, this message translates to:
  /// **'Search by number or name'**
  String get searchByNumberOrName;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchNoResults;

  /// No description provided for @searchDeleteNumberFirst.
  ///
  /// In en, this message translates to:
  /// **'Search for a number first to delete it'**
  String get searchDeleteNumberFirst;

  /// No description provided for @searchDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Number'**
  String get searchDeleteTitle;

  /// No description provided for @searchDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove your number from the public directory?\n\nThis action cannot be undone.'**
  String get searchDeleteConfirm;

  /// No description provided for @searchDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your number has been removed from the directory successfully'**
  String get searchDeleteSuccess;

  /// No description provided for @searchDeleteNotFound.
  ///
  /// In en, this message translates to:
  /// **'Number was not found in the directory'**
  String get searchDeleteNotFound;

  /// No description provided for @searchDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete number'**
  String get searchDeleteError;

  /// No description provided for @searchSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get searchSelectCountry;

  /// No description provided for @searchEnterPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get searchEnterPhone;

  /// No description provided for @searchEnterName.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get searchEnterName;

  /// No description provided for @contactPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get contactPhoneNumber;

  /// No description provided for @contactNameCount.
  ///
  /// In en, this message translates to:
  /// **'Times named'**
  String get contactNameCount;

  /// No description provided for @contactMatchType.
  ///
  /// In en, this message translates to:
  /// **'Match type'**
  String get contactMatchType;

  /// No description provided for @contactAlternateNames.
  ///
  /// In en, this message translates to:
  /// **'Alternate names'**
  String get contactAlternateNames;

  /// No description provided for @contactNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get contactNetwork;

  /// No description provided for @contactLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get contactLocation;

  /// No description provided for @contactRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get contactRating;

  /// No description provided for @contactSpamNumber.
  ///
  /// In en, this message translates to:
  /// **'Spam number'**
  String get contactSpamNumber;

  /// No description provided for @contactSafeNumber.
  ///
  /// In en, this message translates to:
  /// **'Safe number'**
  String get contactSafeNumber;

  /// No description provided for @contactReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by'**
  String get contactReportedBy;

  /// No description provided for @contactUsers.
  ///
  /// In en, this message translates to:
  /// **'users'**
  String get contactUsers;

  /// No description provided for @contactNoReports.
  ///
  /// In en, this message translates to:
  /// **'No reports'**
  String get contactNoReports;

  /// No description provided for @contactOpenWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Open in WhatsApp'**
  String get contactOpenWhatsApp;

  /// No description provided for @contactCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get contactCopied;

  /// No description provided for @contactDetailCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get contactDetailCall;

  /// No description provided for @contactDetailMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get contactDetailMessage;

  /// No description provided for @contactDetailWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get contactDetailWhatsApp;

  /// No description provided for @contactDetailUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get contactDetailUnblock;

  /// No description provided for @contactDetailBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get contactDetailBlock;

  /// No description provided for @contactDetailStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get contactDetailStatus;

  /// No description provided for @contactDetailBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get contactDetailBlocked;

  /// No description provided for @contactDetailReportAsSpam.
  ///
  /// In en, this message translates to:
  /// **'Report as Spam'**
  String get contactDetailReportAsSpam;

  /// No description provided for @contactDetailSpamReports.
  ///
  /// In en, this message translates to:
  /// **'Spam reports'**
  String get contactDetailSpamReports;

  /// No description provided for @contactDetailReport.
  ///
  /// In en, this message translates to:
  /// **'reports'**
  String get contactDetailReport;

  /// No description provided for @recentCallsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recentCallsAll;

  /// No description provided for @recentCallsMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get recentCallsMissed;

  /// No description provided for @recentCallsIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get recentCallsIncoming;

  /// No description provided for @recentCallsOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get recentCallsOutgoing;

  /// No description provided for @recentCallsSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get recentCallsSpam;

  /// No description provided for @recentCallsRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentCallsRecent;

  /// No description provided for @callDetailCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callDetailCall;

  /// No description provided for @callDetailReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get callDetailReport;

  /// No description provided for @callDetailUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get callDetailUnblock;

  /// No description provided for @callDetailBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get callDetailBlock;

  /// No description provided for @callDetailTime.
  ///
  /// In en, this message translates to:
  /// **'Call time'**
  String get callDetailTime;

  /// No description provided for @callDetailDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get callDetailDuration;

  /// No description provided for @callDetailType.
  ///
  /// In en, this message translates to:
  /// **'Call type'**
  String get callDetailType;

  /// No description provided for @callDetailIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get callDetailIncoming;

  /// No description provided for @callDetailOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get callDetailOutgoing;

  /// No description provided for @callDetailMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get callDetailMissed;

  /// No description provided for @callDetailMinutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get callDetailMinutes;

  /// No description provided for @callDetailSeconds.
  ///
  /// In en, this message translates to:
  /// **'sec'**
  String get callDetailSeconds;

  /// No description provided for @unknownContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Unknown Number'**
  String get unknownContactTitle;

  /// No description provided for @unknownContactNoInfo.
  ///
  /// In en, this message translates to:
  /// **'No information found for this number.'**
  String get unknownContactNoInfo;

  /// No description provided for @unknownContactReport.
  ///
  /// In en, this message translates to:
  /// **'Report Number'**
  String get unknownContactReport;

  /// No description provided for @contactsPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Contact'**
  String get contactsPickerTitle;

  /// No description provided for @contactsPickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search contacts'**
  String get contactsPickerSearch;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'Identify unknown callers and protect yourself from spam calls.'**
  String get authTagline;

  /// No description provided for @authSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get authSigningIn;

  /// No description provided for @authPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get authPleaseWait;

  /// No description provided for @authAgreeTo.
  ///
  /// In en, this message translates to:
  /// **'By signing in, you agree to our'**
  String get authAgreeTo;

  /// No description provided for @authTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get authTermsOfService;

  /// No description provided for @authAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get authAnd;

  /// No description provided for @authPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authPrivacyPolicy;

  /// No description provided for @authGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authGoogle;

  /// No description provided for @authApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authApple;

  /// No description provided for @authNoInternet.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get authNoInternet;

  /// No description provided for @authAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authAccountDisabled;

  /// No description provided for @authWrongProvider.
  ///
  /// In en, this message translates to:
  /// **'An account is already registered with a different sign-in method.'**
  String get authWrongProvider;

  /// No description provided for @authCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get authCancelled;

  /// No description provided for @authError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while signing in. Please try again.'**
  String get authError;

  /// No description provided for @authUnknownError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get authUnknownError;

  /// No description provided for @contactConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact Sharing Permission'**
  String get contactConsentTitle;

  /// No description provided for @contactConsentUpload.
  ///
  /// In en, this message translates to:
  /// **'Contact Upload'**
  String get contactConsentUpload;

  /// No description provided for @contactConsentUploadBody.
  ///
  /// In en, this message translates to:
  /// **'Your contacts (names and numbers) will be uploaded to Manho servers to help identify unknown callers for all users.'**
  String get contactConsentUploadBody;

  /// No description provided for @contactConsentPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Protected'**
  String get contactConsentPrivacyTitle;

  /// No description provided for @contactConsentPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Numbers are hashed (SHA-256) before storage. Data is never sold or shared with third parties.'**
  String get contactConsentPrivacyBody;

  /// No description provided for @contactConsentChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Choice'**
  String get contactConsentChoiceTitle;

  /// No description provided for @contactConsentChoiceBody.
  ///
  /// In en, this message translates to:
  /// **'You can decline and still use the app. No contacts will be uploaded without your consent.'**
  String get contactConsentChoiceBody;

  /// No description provided for @contactConsentAgree.
  ///
  /// In en, this message translates to:
  /// **'I Agree'**
  String get contactConsentAgree;

  /// No description provided for @contactConsentDecline.
  ///
  /// In en, this message translates to:
  /// **'No Thanks'**
  String get contactConsentDecline;

  /// No description provided for @contactConsentSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing contacts...'**
  String get contactConsentSyncing;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @spamLabel.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get spamLabel;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @noCallerId.
  ///
  /// In en, this message translates to:
  /// **'No Caller ID'**
  String get noCallerId;

  /// No description provided for @noAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get noAnswer;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutes;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'sec'**
  String get seconds;

  /// No description provided for @whatsappNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Cannot open WhatsApp, make sure the app is installed'**
  String get whatsappNotInstalled;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
