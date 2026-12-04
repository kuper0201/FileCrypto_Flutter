import 'package:flutter/material.dart';

import 'package:file_crypto/core/crypto/crypto_exceptions.dart';
import 'package:file_crypto/core/storage/output_opener.dart';
import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/models/crypto_batch_result.dart';
import 'package:file_crypto/models/crypto_mode.dart';
import 'package:file_crypto/theme/app_theme.dart';

/// Displays the batch completion summary, per-file error reasons, and
/// an "Open Folder" shortcut on desktop platforms.
class CryptoResultDialog extends StatelessWidget {
  final CryptoMode mode;
  final CryptoBatchResult result;

  const CryptoResultDialog({
    super.key,
    required this.mode,
    required this.result,
  });

  static Future<void> show(
    BuildContext context, {
    required CryptoMode mode,
    required CryptoBatchResult result,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => CryptoResultDialog(mode: mode, result: result),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final cryptoColors = context.cryptoColors;
    final isEncrypt = mode == CryptoMode.encrypt;

    final IconData statusIcon;
    final Color statusColor;
    final String title;

    if (result.allSucceeded) {
      statusIcon = Icons.check_circle_rounded;
      statusColor = cryptoColors.accentFor(mode);
      title = l10n.resultSuccessTitle;
    } else if (result.succeededCount > 0) {
      statusIcon = Icons.warning_amber_rounded;
      statusColor = cryptoColors.warningAccent;
      title = l10n.resultPartialTitle;
    } else {
      statusIcon = Icons.error_outline_rounded;
      statusColor = colorScheme.error;
      title = l10n.resultFailedTitle;
    }

    final outputDir = result.outputDirectory;
    final canOpenFolder =
        OutputOpener.isSupported && outputDir != null && result.succeededCount > 0;

    return AlertDialog(
      title: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 340),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (result.succeededCount > 0)
                Text(
                  isEncrypt
                      ? l10n.encryptedSummary(result.succeededCount)
                      : l10n.decryptedSummary(result.succeededCount),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              if (result.failedCount > 0) ...[
                if (result.succeededCount > 0) const SizedBox(height: 6),
                Text(
                  l10n.failedSummary(result.failedCount),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.error,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
              if (result.hasLegacyDecrypted) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cryptoColors.decryptContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 16,
                        color: cryptoColors.decryptAccent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.legacyFormatNotice,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: cryptoColors.decryptAccent,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (result.hasFailures) ...[
                const SizedBox(height: 12),
                ...result.failed.map(
                  (failure) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            failure.item.name,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _localizeError(l10n, failure.error),
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: colorScheme.error,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (outputDir != null && result.succeededCount > 0) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.savedToLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        outputDir,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (canOpenFolder)
          OutlinedButton.icon(
            onPressed: () {
              OutputOpener.openDirectory(outputDir);
            },
            icon: const Icon(Icons.folder_open_rounded, size: 18),
            label: Text(l10n.openFolder),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.done),
        ),
      ],
    );
  }

  String _localizeError(AppLocalizations l10n, CryptoException? error) {
    return switch (error) {
      WrongPasswordOrCorruptedException() => l10n.errorWrongPassword,
      InvalidEncryptedFileException() => l10n.errorInvalidFile,
      StoragePermissionCancelledException() => l10n.errorStorageCancelled,
      FileProcessingException(:final message) =>
        message.isNotEmpty ? message : l10n.errorGeneric,
      null => l10n.errorGeneric,
    };
  }
}
