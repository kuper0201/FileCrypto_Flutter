// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'FileCrypto';

  @override
  String get navEncrypt => '암호화';

  @override
  String get navDecrypt => '복호화';

  @override
  String get encryptTitle => '파일 암호화';

  @override
  String get decryptTitle => '파일 복호화';

  @override
  String get encryptSubtitle => 'ChaCha20-Poly1305 AEAD · PBKDF2';

  @override
  String get decryptSubtitle => '무결성 검증 및 원본 복원';

  @override
  String get actionEncrypt => '암호화';

  @override
  String get actionDecrypt => '복호화';

  @override
  String get addFiles => '추가';

  @override
  String get clearAll => '비우기';

  @override
  String get cancel => '취소';

  @override
  String get done => '완료';

  @override
  String get undo => '실행 취소';

  @override
  String get openFolder => '폴더 열기';

  @override
  String get emptyEncryptTitle => '암호화할 파일을 선택하세요';

  @override
  String get emptyDecryptTitle => '복호화할 .chacha 파일을 선택하세요';

  @override
  String get emptyDesktopSubtitle => '여기를 클릭하거나 파일을 드래그 앤 드롭하세요';

  @override
  String get emptyMobileSubtitle => '여기를 탭하거나 + 버튼으로 파일을 추가하세요';

  @override
  String get dropOverlayLabel => '여기에 파일을 놓으세요';

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 파일',
    );
    return '$_temp0';
  }

  @override
  String nonChachaWarning(int count) {
    return '.chacha 확장자가 아닌 파일이 $count개 포함되어 있습니다';
  }

  @override
  String fileRemoved(String fileName) {
    return '$fileName 제거됨';
  }

  @override
  String foldersSkipped(int count) {
    return '폴더 $count개는 제외되었습니다 (파일만 지원)';
  }

  @override
  String get pleaseAddFilesFirst => '먼저 파일을 하나 이상 추가해 주세요';

  @override
  String get enterPasswordTitle => '비밀번호 입력';

  @override
  String get setPasswordTitle => '암호화 비밀번호 설정';

  @override
  String get passwordLabel => '비밀번호';

  @override
  String get confirmPasswordLabel => '비밀번호 확인';

  @override
  String get encryptPasswordHint => '안전한 비밀번호를 입력하세요';

  @override
  String get decryptPasswordHint => '복호화 비밀번호를 입력하세요';

  @override
  String get confirmPasswordHint => '비밀번호를 한 번 더 입력하세요';

  @override
  String get passwordEmptyError => '비밀번호를 입력해 주세요';

  @override
  String get passwordMismatchError => '비밀번호가 일치하지 않습니다';

  @override
  String get passwordStrengthWeak => '약함';

  @override
  String get passwordStrengthFair => '보통';

  @override
  String get passwordStrengthStrong => '강함';

  @override
  String selectedFilesHint(int count) {
    return '$count개 파일 선택됨';
  }

  @override
  String encryptingProgress(int current, int total) {
    return '암호화 중 ($current / $total)';
  }

  @override
  String decryptingProgress(int current, int total) {
    return '복호화 중 ($current / $total)';
  }

  @override
  String get foregroundProcessing => '파일을 처리하는 중...';

  @override
  String get resultSuccessTitle => '작업 완료';

  @override
  String get resultPartialTitle => '일부 오류 발생';

  @override
  String get resultFailedTitle => '작업 실패';

  @override
  String encryptedSummary(int count) {
    return '$count개 파일의 암호화를 완료했습니다.';
  }

  @override
  String decryptedSummary(int count) {
    return '$count개 파일의 복호화를 완료했습니다.';
  }

  @override
  String failedSummary(int count) {
    return '$count개 파일 처리에 실패하여 목록에 유지되었습니다.';
  }

  @override
  String get legacyFormatNotice => '구버전(v2.0.1) 암호화 포맷을 자동으로 복호화했습니다.';

  @override
  String get savedToLabel => '저장 위치';

  @override
  String get errorWrongPassword => '비밀번호가 올바르지 않거나 파일이 손상되었습니다';

  @override
  String get errorInvalidFile => '유효한 암호화 파일 형식이 아닙니다';

  @override
  String get errorStorageCancelled => '저장 폴더 선택이 취소되었습니다';

  @override
  String get errorGeneric => '파일 처리 중 오류가 발생했습니다';

  @override
  String get themeSystemTooltip => '테마: 시스템 설정';

  @override
  String get themeLightTooltip => '테마: 라이트';

  @override
  String get themeDarkTooltip => '테마: 다크';

  @override
  String get languageTooltip => '언어 설정';

  @override
  String get languageSystem => '시스템 기본값';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get removeFileTooltip => '목록에서 제거';

  @override
  String get encryptedBadge => '암호화됨';
}
