import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/models/crypto_batch_result.dart';
import 'package:file_crypto/models/crypto_mode.dart';
import 'package:file_crypto/theme/app_theme.dart';

/// Native Material 3 non-dismissible progress dialog driven by [progressListenable].
class CryptoProgressDialog extends StatelessWidget {
  final CryptoMode mode;
  final int totalCount;
  final ValueListenable<CryptoProgress?> progressListenable;

  const CryptoProgressDialog({
    super.key,
    required this.mode,
    required this.totalCount,
    required this.progressListenable,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final cryptoColors = context.cryptoColors;
    final accent = cryptoColors.accentFor(mode);
    final isEncrypt = mode == CryptoMode.encrypt;

    return PopScope(
      canPop: false,
      child: ValueListenableBuilder<CryptoProgress?>(
        valueListenable: progressListenable,
        builder: (context, progress, _) {
          final total = progress?.totalCount ?? totalCount;
          final current = progress?.activeFileNumber ?? 1;
          final fileName = progress?.currentFileName ?? '';
          final fraction = progress?.fraction;

          final titleText = isEncrypt
              ? l10n.encryptingProgress(current, total)
              : l10n.decryptingProgress(current, total);

          return AlertDialog(
            contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cryptoColors.containerFor(mode),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isEncrypt
                            ? Icons.lock_clock_rounded
                            : Icons.lock_open_rounded,
                        color: accent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titleText,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (fileName.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              fileName,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (fraction != null && fraction > 0) ? fraction : null,
                    minHeight: 7,
                    color: accent,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
