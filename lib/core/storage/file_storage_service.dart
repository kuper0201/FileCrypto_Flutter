import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:file_crypto/core/crypto/crypto_exceptions.dart';
import 'package:file_crypto/core/crypto/crypto_format.dart';

/// Abstraction for persisting encrypted/decrypted output files across platforms.
abstract class FileStorageService {
  /// Ensures the output directory/permission is ready before starting a batch.
  Future<void> prepareStorage();

  /// Saves [bytes] under [fileName] (auto-renaming on collision) and returns
  /// the saved path or display name.
  Future<String> saveBytes(String fileName, Uint8List bytes);

  /// Returns the human-readable output directory path when available.
  Future<String?> getOutputDirectoryPath();

  /// Cleans up temporary picked files (primarily needed on Android).
  Future<void> clearTemporaryFiles();
}

/// Default cross-platform implementation using native Android SAF via
/// [MethodChannel] on Android and `Documents/FileCrypto` on desktop platforms.
class PlatformFileStorageService implements FileStorageService {
  static const String _appFolderName = 'FileCrypto';
  static const MethodChannel _safChannel =
      MethodChannel('com.intejor.file_crypto/saf');

  @override
  Future<void> prepareStorage() async {
    if (Platform.isAndroid) {
      await _resolveAndroidTreeUri();
      return;
    }

    final dir = await _ensureDesktopOutputDir();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  @override
  Future<String> saveBytes(String fileName, Uint8List bytes) async {
    if (Platform.isAndroid) {
      final treeUri = await _resolveAndroidTreeUri();
      try {
        final savedName = await _safChannel.invokeMethod<String>(
          'createFileAsBytes',
          <String, Object>{
            'treeUri': treeUri,
            'displayName': fileName,
            'mimeType': 'application/octet-stream',
            'bytes': bytes,
          },
        );
        if (savedName == null) {
          throw FileProcessingException('Failed to save file: $fileName');
        }
        return savedName;
      } on PlatformException catch (e) {
        throw FileProcessingException(
          e.message ?? 'Failed to save file: $fileName',
          cause: e,
        );
      }
    }

    final outputDir = await _ensureDesktopOutputDir();
    final targetFile = await resolveUniqueFile(outputDir, fileName);
    await targetFile.writeAsBytes(bytes, flush: true);
    return targetFile.path;
  }

  @override
  Future<String?> getOutputDirectoryPath() async {
    if (Platform.isAndroid) {
      final treeUri =
          await _safChannel.invokeMethod<String>('getPersistedTreeUri');
      if (treeUri == null || treeUri.isEmpty) return null;
      return Uri.decodeFull(Uri.parse(treeUri).path);
    }
    final dir = await _ensureDesktopOutputDir();
    return dir.path;
  }

  @override
  Future<void> clearTemporaryFiles() async {
    if (Platform.isAndroid) {
      await FilePicker.platform.clearTemporaryFiles();
    }
  }

  Future<Directory> _ensureDesktopOutputDir() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final outputDir = Directory(p.join(docsDir.path, _appFolderName));
    if (!await outputDir.exists()) {
      await outputDir.create(recursive: true);
    }
    return outputDir;
  }

  Future<String> _resolveAndroidTreeUri() async {
    String? treeUri =
        await _safChannel.invokeMethod<String>('getPersistedTreeUri');
    if (treeUri != null && treeUri.isNotEmpty) {
      return treeUri;
    }

    treeUri = await _safChannel.invokeMethod<String>('openDocumentTree');
    if (treeUri == null || treeUri.isEmpty) {
      throw const StoragePermissionCancelledException();
    }
    return treeUri;
  }

  /// Resolves a non-colliding [File] inside [dir] for [fileName].
  ///
  /// Preserves `.chacha` suffix cleanly:
  /// - `report.pdf` -> `report (1).pdf`
  /// - `report.pdf.chacha` -> `report (1).pdf.chacha`
  static Future<File> resolveUniqueFile(Directory dir, String fileName) async {
    var candidate = File(p.join(dir.path, fileName));
    if (!await candidate.exists()) {
      return candidate;
    }

    final bool isChacha =
        fileName.toLowerCase().endsWith(CryptoFormat.encryptedExtension);
    final String outerSuffix = isChacha
        ? fileName.substring(
            fileName.length - CryptoFormat.encryptedExtension.length,
          )
        : '';
    final String innerName = isChacha
        ? fileName.substring(
            0,
            fileName.length - CryptoFormat.encryptedExtension.length,
          )
        : fileName;

    final String base = p.basenameWithoutExtension(innerName);
    final String ext = p.extension(innerName);

    int counter = 1;
    while (await candidate.exists()) {
      final nextName = '$base ($counter)$ext$outerSuffix';
      candidate = File(p.join(dir.path, nextName));
      counter++;
    }
    return candidate;
  }
}

/// Directory-backed [FileStorageService] for unit/integration tests.
class DirectoryFileStorageService implements FileStorageService {
  final Directory directory;

  const DirectoryFileStorageService(this.directory);

  @override
  Future<void> prepareStorage() async {
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
  }

  @override
  Future<String> saveBytes(String fileName, Uint8List bytes) async {
    await prepareStorage();
    final target =
        await PlatformFileStorageService.resolveUniqueFile(directory, fileName);
    await target.writeAsBytes(bytes, flush: true);
    return target.path;
  }

  @override
  Future<String?> getOutputDirectoryPath() async => directory.path;

  @override
  Future<void> clearTemporaryFiles() async {}
}
