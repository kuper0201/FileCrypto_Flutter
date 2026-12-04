/// Base exception for all cryptographic and file-processing errors.
sealed class CryptoException implements Exception {
  final String message;
  const CryptoException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when AEAD authentication fails due to a wrong password or file tampering.
final class WrongPasswordOrCorruptedException extends CryptoException {
  const WrongPasswordOrCorruptedException([
    super.message = 'Wrong password or corrupted file.',
  ]);
}

/// Thrown when the input file does not match a valid encrypted structure.
final class InvalidEncryptedFileException extends CryptoException {
  const InvalidEncryptedFileException([
    super.message = 'File is too short or has an invalid encrypted header.',
  ]);
}

/// Thrown when the user cancels choosing a storage directory (e.g. Android SAF).
final class StoragePermissionCancelledException extends CryptoException {
  const StoragePermissionCancelledException([
    super.message = 'Storage directory selection was cancelled.',
  ]);
}

/// Thrown when an unexpected I/O or system failure occurs while processing a file.
final class FileProcessingException extends CryptoException {
  final Object? cause;
  const FileProcessingException(super.message, {this.cause});
}
