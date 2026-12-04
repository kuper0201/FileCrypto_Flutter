import 'package:flutter/material.dart';

import 'package:file_crypto/controllers/app_settings_controller.dart';
import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/models/crypto_mode.dart';
import 'package:file_crypto/theme/app_theme.dart';

class WorkspaceHeader extends StatelessWidget {
  final CryptoMode mode;
  final AppSettingsController settings;

  const WorkspaceHeader({
    super.key,
    required this.mode,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final cryptoColors = context.cryptoColors;
    final accent = cryptoColors.accentFor(mode);
    final containerColor = cryptoColors.containerFor(mode);

    final isEncrypt = mode == CryptoMode.encrypt;
    final title = isEncrypt ? l10n.encryptTitle : l10n.decryptTitle;
    final subtitle = isEncrypt ? l10n.encryptSubtitle : l10n.decryptSubtitle;
    final icon = isEncrypt ? Icons.lock_rounded : Icons.lock_open_rounded;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: containerColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            ListenableBuilder(
              listenable: settings,
              builder: (context, _) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: ValueKey('theme_toggle_${mode.name}'),
                      tooltip: _themeTooltip(l10n, settings.themeMode),
                      icon: Icon(
                        _themeIcon(settings.themeMode),
                        size: 21,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      onPressed: settings.cycleThemeMode,
                    ),
                    PopupMenuButton<String>(
                      key: ValueKey('language_menu_${mode.name}'),
                      tooltip: l10n.languageTooltip,
                      icon: Icon(
                        Icons.translate_rounded,
                        size: 21,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      onSelected: (value) {
                        if (value == 'system') {
                          settings.setLocale(null);
                        } else {
                          settings.setLocale(Locale(value));
                        }
                      },
                      itemBuilder: (context) {
                        final currentCode = settings.locale?.languageCode;
                        return [
                          _buildLocaleMenuItem(
                            value: 'system',
                            label: l10n.languageSystem,
                            selected: currentCode == null,
                            accent: accent,
                          ),
                          _buildLocaleMenuItem(
                            value: 'en',
                            label: l10n.languageEnglish,
                            selected: currentCode == 'en',
                            accent: accent,
                          ),
                          _buildLocaleMenuItem(
                            value: 'ko',
                            label: l10n.languageKorean,
                            selected: currentCode == 'ko',
                            accent: accent,
                          ),
                        ];
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildLocaleMenuItem({
    required String value,
    required String label,
    required bool selected,
    required Color accent,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: selected
                ? Icon(Icons.check_rounded, size: 18, color: accent)
                : null,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
    }
  }

  String _themeTooltip(AppLocalizations l10n, ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return l10n.themeSystemTooltip;
      case ThemeMode.light:
        return l10n.themeLightTooltip;
      case ThemeMode.dark:
        return l10n.themeDarkTooltip;
    }
  }
}
