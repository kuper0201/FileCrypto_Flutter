import 'dart:collection';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import 'package:file_crypto/core/crypto/crypto_engine.dart';
import 'package:file_crypto/core/crypto/crypto_exceptions.dart';
import 'package:file_crypto/core/crypto/crypto_format.dart';
import 'package:file_crypto/core/platform/foreground_service.dart';
import 'package:file_crypto/core/storage/file_storage_service.dart';
import 'package:file_crypto/models/crypto_batch_result.dart';
import 'package:file_crypto/models/crypto_file_item.dart';
import 'package:file_crypto/models/crypto_mode.dart';

/// Manages the file queue, metadata, and Isolate-backed batch execution
/// for a single workspace ([CryptoMode.encrypt] or [CryptoMode.decrypt]).
class CryptoController extends ChangeNotifier {
  final CryptoMode mode;
  final FileStorageService _storage;
  final BackgroundTaskService _backgroundTask;
  final int pbkdf2Iterations;

  final List<CryptoFileItem> _files = [];
  bool _isProcessing = false;

  /// Emits per-file progress updates during [execute].
  final ValueNotifier<CryptoProgress?> progressNotifier = ValueNotifier(null);

  CryptoController({
    required this.mode,
    FileStorageService? storage,
    BackgroundTaskService? backgroundTask,
    this.pbkdf2Iterations = CryptoFormat.defaultIterations,
  })  : _storage = storage ?? PlatformFileStorageService(),
        _backgroundTask = backgroundTask ?? PlatformForegroundService();

  UnmodifiableListView<CryptoFileItem> get files =>
      UnmodifiableListView(_files);

  bool get isEmpty => _files.isEmpty;
  bool get isNotEmpty => _files.isNotEmpty;
  int get fileCount => _files.length;
  bool get isProcessing => _isProcessing;

  int get totalSizeBytes =>
      _files.fold<int>(0, (sum, item) => sum + item.sizeBytes);

  String get formattedTotalSize => CryptoFileItem.formatBytes(totalSizeBytes);

  /// Number of queued files that do not have the `.chacha` extension.
  int get nonEncryptedFileCount =>
      _files.where((f) => !f.isEncryptedExtension).length;

  /// Adds [paths] to the queue, reading metadata asynchronously once per file.
  Future<AddFilesSummary> addFilePaths(Iterable<String> paths) async {
    final existingPaths = _files.map((e) => e.path).toSet();
    int added = 0;
    int duplicates = 0;
    int directories = 0;

    for (final rawPath in paths) {
      if (existingPaths.contains(rawPath)) {
        duplicates++;
        continue;
      }

      final entityType = await FileSystemEntity.type(rawPath);
      if (entityType == FileSystemEntityType.directory) {
        directories++;
        continue;
      }
      if (entityType == FileSystemEntityType.notFound) {
        continue;
      }

      int sizeBytes = 0;
      try {
        sizeBytes = await File(rawPath).length();
      } catch (_) {
        sizeBytes = 0;
      }

      _files.add(CryptoFileItem.fromPath(rawPath, sizeBytes: sizeBytes));
      existingPaths.add(rawPath);
      added++;
    }

    if (added > 0) {
      notifyListeners();
    }

    return AddFilesSummary(
      addedCount: added,
      skippedDuplicateCount: duplicates,
      skippedDirectoryCount: directories,
    );
  }

  /// Directly inserts an already-constructed item (useful for Undo and tests).
  void insertAt(int index, CryptoFileItem item) {
    if (_files.any((f) => f.path == item.path)) return;
    final clamped = index.clamp(0, _files.length);
    _files.insert(clamped, item);
    notifyListeners();
  }

  /// Removes and returns the item at [index].
  CryptoFileItem? removeAt(int index) {
    if (index < 0 || index >= _files.length) return null;
    final removed = _files.removeAt(index);
    notifyListeners();
    return removed;
  }

  void clearAll() {
    if (_files.isEmpty) return;
    _files.clear();
    notifyListeners();
  }

  /// Processes all queued files using a background [Isolate] per file.
  ///
  /// Succeeded files are removed from the queue; failed files remain so the
  /// user can inspect errors or retry immediately.
  Future<CryptoBatchResult> execute({
    required String password,
    required String foregroundTitle,
    required String foregroundText,
  }) async {
    if (_isProcessing || _files.isEmpty) {
      return const CryptoBatchResult(results: [], outputDirectory: null);
    }

    _isProcessing = true;
    notifyListeners();

    final batch = List<CryptoFileItem>.from(_files);
    final results = <FileProcessResult>[];
    String? outputDirectory;

    try {
      await _backgroundTask.start(title: foregroundTitle, text: foregroundText);
      await _storage.prepareStorage();
      outputDirectory = await _storage.getOutputDirectoryPath();

      for (int i = 0; i < batch.length; i++) {
        final item = batch[i];
        progressNotifier.value = CryptoProgress(
          completedCount: i,
          totalCount: batch.length,
          currentFileName: item.name,
        );

        final result = await _processSingleFile(item, password);
        results.add(result);

        progressNotifier.value = CryptoProgress(
          completedCount: i + 1,
          totalCount: batch.length,
          currentFileName: item.name,
        );
      }

      // Remove only succeeded files so failed items remain ready to retry.
      final succeededPaths = results
          .where((r) => r.success)
          .map((r) => r.item.path)
          .toSet();
      _files.removeWhere((f) => succeededPaths.contains(f.path));

      return CryptoBatchResult(
        results: results,
        outputDirectory: outputDirectory,
      );
    } finally {
      await _storage.clearTemporaryFiles();
      await _backgroundTask.stop();
      _isProcessing = false;
      progressNotifier.value = null;
      notifyListeners();
    }
  }

  Future<FileProcessResult> _processSingleFile(
    CryptoFileItem item,
    String password,
  ) async {
    try {
      if (mode == CryptoMode.encrypt) {
        final iterations = pbkdf2Iterations;
        final filePath = item.path;
        final Uint8List encryptedBytes = await Isolate.run(() async {
          final plainBytes = await File(filePath).readAsBytes();
          return CryptoEngine.encryptBytes(
            plainBytes,
            password,
            iterations: iterations,
          );
        });

        final outputName = '${item.name}${CryptoFormat.encryptedExtension}';
        final savedPath = await _storage.saveBytes(outputName, encryptedBytes);
        return FileProcessResult.success(item: item, outputPath: savedPath);
      } else {
        final filePath = item.path;
        final DecryptionOutput output = await Isolate.run(() async {
          final rawBytes = await File(filePath).readAsBytes();
          return CryptoEngine.decryptBytes(rawBytes, password);
        });

        final outputName = _decryptedOutputName(item.name);
        final savedPath = await _storage.saveBytes(outputName, output.bytes);
        return FileProcessResult.success(
          item: item,
          outputPath: savedPath,
          usedLegacyFormat: output.usedLegacyFormat,
        );
      }
    } on CryptoException catch (e) {
      return FileProcessResult.failure(item: item, error: e);
    } catch (e) {
      return FileProcessResult.failure(
        item: item,
        error: FileProcessingException(e.toString(), cause: e),
      );
    }
  }

  static String _decryptedOutputName(String fileName) {
    const ext = CryptoFormat.encryptedExtension;
    if (fileName.toLowerCase().endsWith(ext) && fileName.length > ext.length) {
      return fileName.substring(0, fileName.length - ext.length);
    }
    return fileName;
  }

  @override
  void dispose() {
    progressNotifier.dispose();
    super.dispose();
  }
}
