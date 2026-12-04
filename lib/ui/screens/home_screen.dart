import 'package:flutter/material.dart';

import 'package:file_crypto/controllers/app_settings_controller.dart';
import 'package:file_crypto/controllers/crypto_controller.dart';
import 'package:file_crypto/core/platform/foreground_service.dart';
import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/models/crypto_mode.dart';
import 'package:file_crypto/theme/app_theme.dart';
import 'package:file_crypto/ui/screens/crypto_workspace.dart';

class HomeScreen extends StatefulWidget {
  final AppSettingsController settings;
  final CryptoController? encryptController;
  final CryptoController? decryptController;
  final BackgroundTaskService? backgroundTaskService;

  const HomeScreen({
    super.key,
    required this.settings,
    this.encryptController,
    this.decryptController,
    this.backgroundTaskService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final BackgroundTaskService _bgService;
  late final CryptoController _encryptController;
  late final CryptoController _decryptController;
  late final bool _ownsEncryptController;
  late final bool _ownsDecryptController;

  @override
  void initState() {
    super.initState();
    _bgService = widget.backgroundTaskService ?? PlatformForegroundService();
    _bgService.init();

    _ownsEncryptController = widget.encryptController == null;
    _ownsDecryptController = widget.decryptController == null;

    _encryptController = widget.encryptController ??
        CryptoController(
          mode: CryptoMode.encrypt,
          backgroundTask: _bgService,
        );
    _decryptController = widget.decryptController ??
        CryptoController(
          mode: CryptoMode.decrypt,
          backgroundTask: _bgService,
        );
  }

  @override
  void dispose() {
    if (_ownsEncryptController) _encryptController.dispose();
    if (_ownsDecryptController) _decryptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cryptoColors = context.cryptoColors;
    final activeMode =
        _selectedIndex == 0 ? CryptoMode.encrypt : CryptoMode.decrypt;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          CryptoWorkspace(
            controller: _encryptController,
            settings: widget.settings,
          ),
          CryptoWorkspace(
            controller: _decryptController,
            settings: widget.settings,
          ),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: Listenable.merge([_encryptController, _decryptController]),
        builder: (context, _) {
          return DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withValues(alpha: 0.45),
                ),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              indicatorColor: cryptoColors.containerFor(activeMode),
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: [
                NavigationDestination(
                  icon: _badgedIcon(
                    Icons.lock_outline_rounded,
                    _encryptController.fileCount,
                    cryptoColors.encryptAccent,
                  ),
                  selectedIcon: _badgedIcon(
                    Icons.lock_rounded,
                    _encryptController.fileCount,
                    cryptoColors.encryptAccent,
                    selected: true,
                  ),
                  label: l10n.navEncrypt,
                ),
                NavigationDestination(
                  icon: _badgedIcon(
                    Icons.lock_open_outlined,
                    _decryptController.fileCount,
                    cryptoColors.decryptAccent,
                  ),
                  selectedIcon: _badgedIcon(
                    Icons.lock_open_rounded,
                    _decryptController.fileCount,
                    cryptoColors.decryptAccent,
                    selected: true,
                  ),
                  label: l10n.navDecrypt,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _badgedIcon(
    IconData iconData,
    int count,
    Color accent, {
    bool selected = false,
  }) {
    final icon = Icon(
      iconData,
      color: selected ? accent : null,
    );
    if (count <= 0) return icon;
    return Badge.count(
      count: count,
      backgroundColor: accent,
      textColor: Colors.white,
      child: icon,
    );
  }
}
