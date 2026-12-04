import 'package:flutter/material.dart';

import 'package:file_crypto/controllers/app_settings_controller.dart';
import 'package:file_crypto/controllers/crypto_controller.dart';
import 'package:file_crypto/core/platform/foreground_service.dart';
import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/theme/app_theme.dart';
import 'package:file_crypto/ui/screens/home_screen.dart';

class FileCryptoApp extends StatefulWidget {
  final AppSettingsController? settingsController;
  final CryptoController? encryptController;
  final CryptoController? decryptController;
  final BackgroundTaskService? backgroundTaskService;

  const FileCryptoApp({
    super.key,
    this.settingsController,
    this.encryptController,
    this.decryptController,
    this.backgroundTaskService,
  });

  @override
  State<FileCryptoApp> createState() => _FileCryptoAppState();
}

class _FileCryptoAppState extends State<FileCryptoApp> {
  late final AppSettingsController _settings;
  late final bool _ownsSettings;

  @override
  void initState() {
    super.initState();
    _ownsSettings = widget.settingsController == null;
    _settings = widget.settingsController ?? AppSettingsController();
  }

  @override
  void dispose() {
    if (_ownsSettings) _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _settings.themeMode,
          locale: _settings.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          home: HomeScreen(
            settings: _settings,
            encryptController: widget.encryptController,
            decryptController: widget.decryptController,
            backgroundTaskService: widget.backgroundTaskService,
          ),
        );
      },
    );
  }
}
