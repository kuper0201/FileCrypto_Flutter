import 'package:path/path.dart' as p;

import 'package:file_crypto/core/crypto/crypto_format.dart';

/// Immutable metadata snapshot for a queued file, avoiding synchronous disk I/O in `build`.
class CryptoFileItem {
  final String path;
  final String name;
  final String extension;
  final int sizeBytes;

  const CryptoFileItem({
    required this.path,
    required this.name,
    required this.extension,
    required this.sizeBytes,
  });

  factory CryptoFileItem.fromPath(String path, {required int sizeBytes}) {
    final name = p.basename(path);
    final rawExt = p.extension(name);
    final ext = rawExt.startsWith('.')
        ? rawExt.substring(1).toLowerCase()
        : rawExt.toLowerCase();
    return CryptoFileItem(
      path: path,
      name: name,
      extension: ext,
      sizeBytes: sizeBytes,
    );
  }

  /// Whether this file carries the `.chacha` encrypted extension.
  bool get isEncryptedExtension =>
      name.toLowerCase().endsWith(CryptoFormat.encryptedExtension);

  String get formattedSize => formatBytes(sizeBytes);

  /// Formats a byte count into a compact human-readable label.
  static String formatBytes(int bytes) {
    if (bytes < 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1073741824) {
      return '${(bytes / 1048576).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CryptoFileItem &&
          runtimeType == other.runtimeType &&
          path == other.path;

  @override
  int get hashCode => path.hashCode;
}
