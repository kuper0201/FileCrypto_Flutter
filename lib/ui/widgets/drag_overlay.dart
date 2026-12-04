import 'package:flutter/material.dart';

import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/models/crypto_mode.dart';
import 'package:file_crypto/theme/app_theme.dart';

class DragOverlay extends StatelessWidget {
  final CryptoMode mode;

  const DragOverlay({
    super.key,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cryptoColors = context.cryptoColors;
    final accent = cryptoColors.accentFor(mode);
    final containerColor = cryptoColors.containerFor(mode);

    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: containerColor.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: accent, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.file_download_outlined,
                size: 52,
                color: accent,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.dropOverlayLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
