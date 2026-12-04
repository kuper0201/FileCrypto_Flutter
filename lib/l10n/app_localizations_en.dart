// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FileCrypto';

  @override
  String get navEncrypt => 'Encrypt';

  @override
  String get navDecrypt => 'Decrypt';

  @override
  String get encryptTitle => 'Encrypt Files';

  @override
  String get decryptTitle => 'Decrypt Files';

  @override
  String get encryptSubtitle => 'ChaCha20-Poly1305 AEAD · PBKDF2';

  @override
  String get decryptSubtitle => 'Verify integrity & restore files';

  @override
  String get actionEncrypt => 'Encrypt';

  @override
  String get actionDecrypt => 'Decrypt';

  @override
  String get addFiles => 'Add';

  @override
  String get clearAll => 'Clear';

  @override
  String get cancel => 'Cancel';

  @override
  String get done => 'Done';

  @override
  String get undo => 'Undo';

  @override
  String get openFolder => 'Open Folder';

  @override
  String get emptyEncryptTitle => 'Select files to encrypt';

  @override
  String get emptyDecryptTitle => 'Select .chacha files to decrypt';

  @override
  String get emptyDesktopSubtitle => 'Click here or drag & drop files to begin';

  @override
  String get emptyMobileSubtitle => 'Tap here or the + button to choose files';

  @override
  String get dropOverlayLabel => 'Drop files here';

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String nonChachaWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files do not end with .chacha',
      one: '1 file does not end with .chacha',
    );
    return '$_temp0';
  }

  @override
  String fileRemoved(String fileName) {
    return 'Removed $fileName';
  }

  @override
  String foldersSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders were skipped (files only)',
      one: '1 folder was skipped (files only)',
    );
    return '$_temp0';
  }

  @override
  String get pleaseAddFilesFirst => 'Please add at least one file first';

  @override
  String get enterPasswordTitle => 'Enter Password';

  @override
  String get setPasswordTitle => 'Set Encryption Password';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get encryptPasswordHint => 'Enter a strong password';

  @override
  String get decryptPasswordHint => 'Enter the decryption password';

  @override
  String get confirmPasswordHint => 'Re-enter password';

  @override
  String get passwordEmptyError => 'Please enter a password';

  @override
  String get passwordMismatchError => 'Passwords do not match';

  @override
  String get passwordStrengthWeak => 'Weak';

  @override
  String get passwordStrengthFair => 'Fair';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String selectedFilesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files selected',
      one: '1 file selected',
    );
    return '$_temp0';
  }

  @override
  String encryptingProgress(int current, int total) {
    return 'Encrypting ($current / $total)';
  }

  @override
  String decryptingProgress(int current, int total) {
    return 'Decrypting ($current / $total)';
  }

  @override
  String get foregroundProcessing => 'Processing files...';

  @override
  String get resultSuccessTitle => 'All Done';

  @override
  String get resultPartialTitle => 'Completed with Errors';

  @override
  String get resultFailedTitle => 'Operation Failed';

  @override
  String encryptedSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files encrypted successfully.',
      one: '1 file encrypted successfully.',
    );
    return '$_temp0';
  }

  @override
  String decryptedSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files decrypted successfully.',
      one: '1 file decrypted successfully.',
    );
    return '$_temp0';
  }

  @override
  String failedSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files failed and remain in your list.',
      one: '1 file failed and remains in your list.',
    );
    return '$_temp0';
  }

  @override
  String get legacyFormatNotice =>
      'Legacy v2.0.1 format detected and decrypted cleanly.';

  @override
  String get savedToLabel => 'Saved to';

  @override
  String get errorWrongPassword => 'Wrong password or corrupted file';

  @override
  String get errorInvalidFile => 'Not a valid encrypted file';

  @override
  String get errorStorageCancelled => 'Output folder selection was cancelled';

  @override
  String get errorGeneric => 'Failed to process file';

  @override
  String get themeSystemTooltip => 'Theme: System';

  @override
  String get themeLightTooltip => 'Theme: Light';

  @override
  String get themeDarkTooltip => 'Theme: Dark';

  @override
  String get languageTooltip => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get removeFileTooltip => 'Remove file';

  @override
  String get encryptedBadge => 'ENCRYPTED';
}
