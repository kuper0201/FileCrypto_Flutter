import 'package:flutter/material.dart';

import 'package:file_crypto/models/crypto_mode.dart';

/// Semantic accent palette distinguishing Encrypt vs Decrypt modes cleanly
/// across both Light and Dark themes.
@immutable
class CryptoThemeColors extends ThemeExtension<CryptoThemeColors> {
  final Color encryptAccent;
  final Color encryptContainer;
  final Color decryptAccent;
  final Color decryptContainer;
  final Color warningAccent;
  final Color warningContainer;

  const CryptoThemeColors({
    required this.encryptAccent,
    required this.encryptContainer,
    required this.decryptAccent,
    required this.decryptContainer,
    required this.warningAccent,
    required this.warningContainer,
  });

  Color accentFor(CryptoMode mode) =>
      mode == CryptoMode.encrypt ? encryptAccent : decryptAccent;

  Color containerFor(CryptoMode mode) =>
      mode == CryptoMode.encrypt ? encryptContainer : decryptContainer;

  static const CryptoThemeColors light = CryptoThemeColors(
    encryptAccent: Color(0xFF1B8A5A),
    encryptContainer: Color(0xFFE3F5EC),
    decryptAccent: Color(0xFF1976D2),
    decryptContainer: Color(0xFFE3F0FC),
    warningAccent: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
  );

  static const CryptoThemeColors dark = CryptoThemeColors(
    encryptAccent: Color(0xFF4ADE80),
    encryptContainer: Color(0xFF133326),
    decryptAccent: Color(0xFF60A5FA),
    decryptContainer: Color(0xFF152942),
    warningAccent: Color(0xFFFBBF24),
    warningContainer: Color(0xFF3A2A0A),
  );

  @override
  CryptoThemeColors copyWith({
    Color? encryptAccent,
    Color? encryptContainer,
    Color? decryptAccent,
    Color? decryptContainer,
    Color? warningAccent,
    Color? warningContainer,
  }) {
    return CryptoThemeColors(
      encryptAccent: encryptAccent ?? this.encryptAccent,
      encryptContainer: encryptContainer ?? this.encryptContainer,
      decryptAccent: decryptAccent ?? this.decryptAccent,
      decryptContainer: decryptContainer ?? this.decryptContainer,
      warningAccent: warningAccent ?? this.warningAccent,
      warningContainer: warningContainer ?? this.warningContainer,
    );
  }

  @override
  CryptoThemeColors lerp(ThemeExtension<CryptoThemeColors>? other, double t) {
    if (other is! CryptoThemeColors) return this;
    return CryptoThemeColors(
      encryptAccent: Color.lerp(encryptAccent, other.encryptAccent, t)!,
      encryptContainer:
          Color.lerp(encryptContainer, other.encryptContainer, t)!,
      decryptAccent: Color.lerp(decryptAccent, other.decryptAccent, t)!,
      decryptContainer:
          Color.lerp(decryptContainer, other.decryptContainer, t)!,
      warningAccent: Color.lerp(warningAccent, other.warningAccent, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static const Color _seedColor = Color(0xFF1B8A5A);

  static ThemeData get light => _build(
        brightness: Brightness.light,
        cryptoColors: CryptoThemeColors.light,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        cryptoColors: CryptoThemeColors.dark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required CryptoThemeColors cryptoColors,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    );

    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: [cryptoColors],
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF0F1412) : const Color(0xFFF6F8F7),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? const Color(0xFF18201D) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.6),
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF151C19) : Colors.white,
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}

extension CryptoThemeContext on BuildContext {
  CryptoThemeColors get cryptoColors =>
      Theme.of(this).extension<CryptoThemeColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? CryptoThemeColors.dark
          : CryptoThemeColors.light);
}
