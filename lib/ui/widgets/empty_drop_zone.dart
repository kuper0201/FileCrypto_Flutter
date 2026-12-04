import 'dart:io';

import 'package:flutter/material.dart';

import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/models/crypto_mode.dart';
import 'package:file_crypto/theme/app_theme.dart';

class EmptyDropZone extends StatelessWidget {
  final CryptoMode mode;
  final VoidCallback onPickFiles;

  const EmptyDropZone({
    super.key,
    required this.mode,
    required this.onPickFiles,
  });

  bool get _isDesktop =>
      Platform.isMacOS || Platform.isWindows || Platform.isLinux;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final cryptoColors = context.cryptoColors;
    final accent = cryptoColors.accentFor(mode);
    final containerColor = cryptoColors.containerFor(mode);

    final isEncrypt = mode == CryptoMode.encrypt;
    final title = isEncrypt ? l10n.emptyEncryptTitle : l10n.emptyDecryptTitle;
    final subtitle =
        _isDesktop ? l10n.emptyDesktopSubtitle : l10n.emptyMobileSubtitle;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Material(
            color: Theme.of(context).cardTheme.color ?? colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              key: ValueKey('empty_drop_zone_${mode.name}'),
              borderRadius: BorderRadius.circular(24),
              onTap: onPickFiles,
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: containerColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isEncrypt
                            ? Icons.upload_file_rounded
                            : Icons.file_open_rounded,
                        size: 44,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 22),
                    FilledButton.tonalIcon(
                      onPressed: onPickFiles,
                      style: FilledButton.styleFrom(
                        backgroundColor: containerColor,
                        foregroundColor: accent,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        l10n.addFiles,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
