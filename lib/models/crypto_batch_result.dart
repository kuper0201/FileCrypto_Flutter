import 'package:file_crypto/core/crypto/crypto_exceptions.dart';
import 'package:file_crypto/models/crypto_file_item.dart';

/// Real-time progress snapshot emitted while processing a batch of files.
class CryptoProgress {
  final int completedCount;
  final int totalCount;
  final String currentFileName;

  const CryptoProgress({
    required this.completedCount,
    required this.totalCount,
    required this.currentFileName,
  });

  double get fraction => totalCount <= 0 ? 0.0 : completedCount / totalCount;

  /// 1-based index of the file currently being processed.
  int get activeFileNumber =>
      totalCount == 0 ? 0 : (completedCount + 1).clamp(1, totalCount);
}

/// Outcome of processing a single file in a batch.
class FileProcessResult {
  final CryptoFileItem item;
  final bool success;
  final String? outputPath;
  final CryptoException? error;
  final bool usedLegacyFormat;

  const FileProcessResult._({
    required this.item,
    required this.success,
    this.outputPath,
    this.error,
    this.usedLegacyFormat = false,
  });

  factory FileProcessResult.success({
    required CryptoFileItem item,
    required String outputPath,
    bool usedLegacyFormat = false,
  }) {
    return FileProcessResult._(
      item: item,
      success: true,
      outputPath: outputPath,
      usedLegacyFormat: usedLegacyFormat,
    );
  }

  factory FileProcessResult.failure({
    required CryptoFileItem item,
    required CryptoException error,
  }) {
    return FileProcessResult._(
      item: item,
      success: false,
      error: error,
    );
  }
}

/// Aggregated result of a completed encryption or decryption batch.
class CryptoBatchResult {
  final List<FileProcessResult> results;
  final String? outputDirectory;

  const CryptoBatchResult({
    required this.results,
    required this.outputDirectory,
  });

  List<FileProcessResult> get succeeded =>
      results.where((r) => r.success).toList(growable: false);

  List<FileProcessResult> get failed =>
      results.where((r) => !r.success).toList(growable: false);

  int get succeededCount => succeeded.length;
  int get failedCount => failed.length;
  bool get hasFailures => failedCount > 0;
  bool get allSucceeded => results.isNotEmpty && failedCount == 0;
  bool get hasLegacyDecrypted =>
      results.any((r) => r.success && r.usedLegacyFormat);
}

/// Summary returned when adding files to the queue.
class AddFilesSummary {
  final int addedCount;
  final int skippedDuplicateCount;
  final int skippedDirectoryCount;

  const AddFilesSummary({
    required this.addedCount,
    required this.skippedDuplicateCount,
    required this.skippedDirectoryCount,
  });
}
