import 'package:flutter/material.dart';

import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/models/crypto_mode.dart';
import 'package:file_crypto/theme/app_theme.dart';

class FileSummaryBar extends StatelessWidget {
  final CryptoMode mode;
  final int fileCount;
  final String formattedTotalSize;
  final int nonEncryptedFileCount;
  final VoidCallback onAddFiles;
  final VoidCallback onClearAll;

  const FileSummaryBar({
    super.key,
    required this.mode,
    required this.fileCount,
    required this.formattedTotalSize,
    required this.nonEncryptedFileCount,
    required this.onAddFiles,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final cryptoColors = context.cryptoColors;
    final accent = cryptoColors.accentFor(mode);

    final showNonChachaWarning =
        mode == CryptoMode.decrypt && nonEncryptedFileCount > 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 16, 6),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${l10n.fileCount(fileCount)} · $formattedTotalSize',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton.icon(
                onPressed: onAddFiles,
                icon: const Icon(Icons.add_rounded, size: 17),
                label: Text(l10n.addFiles),
                style: TextButton.styleFrom(
                  foregroundColor: accent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 4),
              TextButton.icon(
                onPressed: onClearAll,
                icon: const Icon(Icons.delete_sweep_outlined, size: 17),
                label: Text(l10n.clearAll),
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          if (showNonChachaWarning) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: cryptoColors.warningContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: cryptoColors.warningAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.nonChachaWarning(nonEncryptedFileCount),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cryptoColors.warningAccent,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
