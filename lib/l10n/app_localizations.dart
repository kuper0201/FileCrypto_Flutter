import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FileCrypto'**
  String get appTitle;

  /// No description provided for @navEncrypt.
  ///
  /// In en, this message translates to:
  /// **'Encrypt'**
  String get navEncrypt;

  /// No description provided for @navDecrypt.
  ///
  /// In en, this message translates to:
  /// **'Decrypt'**
  String get navDecrypt;

  /// No description provided for @encryptTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypt Files'**
  String get encryptTitle;

  /// No description provided for @decryptTitle.
  ///
  /// In en, this message translates to:
  /// **'Decrypt Files'**
  String get decryptTitle;

  /// No description provided for @encryptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ChaCha20-Poly1305 AEAD · PBKDF2'**
  String get encryptSubtitle;

  /// No description provided for @decryptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify integrity & restore files'**
  String get decryptSubtitle;

  /// No description provided for @actionEncrypt.
  ///
  /// In en, this message translates to:
  /// **'Encrypt'**
  String get actionEncrypt;

  /// No description provided for @actionDecrypt.
  ///
  /// In en, this message translates to:
  /// **'Decrypt'**
  String get actionDecrypt;

  /// No description provided for @addFiles.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addFiles;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAll;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @openFolder.
  ///
  /// In en, this message translates to:
  /// **'Open Folder'**
  String get openFolder;

  /// No description provided for @emptyEncryptTitle.
  ///
  /// In en, this message translates to:
  /// **'Select files to encrypt'**
  String get emptyEncryptTitle;

  /// No description provided for @emptyDecryptTitle.
  ///
  /// In en, this message translates to:
  /// **'Select .chacha files to decrypt'**
  String get emptyDecryptTitle;

  /// No description provided for @emptyDesktopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Click here or drag & drop files to begin'**
  String get emptyDesktopSubtitle;

  /// No description provided for @emptyMobileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap here or the + button to choose files'**
  String get emptyMobileSubtitle;

  /// No description provided for @dropOverlayLabel.
  ///
  /// In en, this message translates to:
  /// **'Drop files here'**
  String get dropOverlayLabel;

  /// No description provided for @fileCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String fileCount(int count);

  /// No description provided for @nonChachaWarning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file does not end with .chacha} other{{count} files do not end with .chacha}}'**
  String nonChachaWarning(int count);

  /// No description provided for @fileRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {fileName}'**
  String fileRemoved(String fileName);

  /// No description provided for @foldersSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder was skipped (files only)} other{{count} folders were skipped (files only)}}'**
  String foldersSkipped(int count);

  /// No description provided for @pleaseAddFilesFirst.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one file first'**
  String get pleaseAddFilesFirst;

  /// No description provided for @enterPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get enterPasswordTitle;

  /// No description provided for @setPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Encryption Password'**
  String get setPasswordTitle;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @encryptPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a strong password'**
  String get encryptPasswordHint;

  /// No description provided for @decryptPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the decryption password'**
  String get decryptPasswordHint;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get confirmPasswordHint;

  /// No description provided for @passwordEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get passwordEmptyError;

  /// No description provided for @passwordMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatchError;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordStrengthStrong;

  /// No description provided for @selectedFilesHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file selected} other{{count} files selected}}'**
  String selectedFilesHint(int count);

  /// No description provided for @encryptingProgress.
  ///
  /// In en, this message translates to:
  /// **'Encrypting ({current} / {total})'**
  String encryptingProgress(int current, int total);

  /// No description provided for @decryptingProgress.
  ///
  /// In en, this message translates to:
  /// **'Decrypting ({current} / {total})'**
  String decryptingProgress(int current, int total);

  /// No description provided for @foregroundProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing files...'**
  String get foregroundProcessing;

  /// No description provided for @resultSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'All Done'**
  String get resultSuccessTitle;

  /// No description provided for @resultPartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Completed with Errors'**
  String get resultPartialTitle;

  /// No description provided for @resultFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Operation Failed'**
  String get resultFailedTitle;

  /// No description provided for @encryptedSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file encrypted successfully.} other{{count} files encrypted successfully.}}'**
  String encryptedSummary(int count);

  /// No description provided for @decryptedSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file decrypted successfully.} other{{count} files decrypted successfully.}}'**
  String decryptedSummary(int count);

  /// No description provided for @failedSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file failed and remains in your list.} other{{count} files failed and remain in your list.}}'**
  String failedSummary(int count);

  /// No description provided for @legacyFormatNotice.
  ///
  /// In en, this message translates to:
  /// **'Legacy v2.0.1 format detected and decrypted cleanly.'**
  String get legacyFormatNotice;

  /// No description provided for @savedToLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved to'**
  String get savedToLabel;

  /// No description provided for @errorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password or corrupted file'**
  String get errorWrongPassword;

  /// No description provided for @errorInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'Not a valid encrypted file'**
  String get errorInvalidFile;

  /// No description provided for @errorStorageCancelled.
  ///
  /// In en, this message translates to:
  /// **'Output folder selection was cancelled'**
  String get errorStorageCancelled;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Failed to process file'**
  String get errorGeneric;

  /// No description provided for @themeSystemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Theme: System'**
  String get themeSystemTooltip;

  /// No description provided for @themeLightTooltip.
  ///
  /// In en, this message translates to:
  /// **'Theme: Light'**
  String get themeLightTooltip;

  /// No description provided for @themeDarkTooltip.
  ///
  /// In en, this message translates to:
  /// **'Theme: Dark'**
  String get themeDarkTooltip;

  /// No description provided for @languageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTooltip;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageKorean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get languageKorean;

  /// No description provided for @removeFileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get removeFileTooltip;

  /// No description provided for @encryptedBadge.
  ///
  /// In en, this message translates to:
  /// **'ENCRYPTED'**
  String get encryptedBadge;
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
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
