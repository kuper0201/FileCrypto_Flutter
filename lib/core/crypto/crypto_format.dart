import 'dart:typed_data';

import 'package:file_crypto/core/crypto/crypto_exceptions.dart';

/// Binary layout constants and header codec for `.chacha` files.
///
/// Format v2 (PBKDF2-HMAC-SHA256 + ChaCha20-Poly1305 AEAD):
/// ```text
/// [8B Magic: "FCRYPTO\x02"]
/// [4B PBKDF2 iterations (uint32 big-endian)]
/// [16B Random Salt]
/// [12B Random Nonce]
/// [N bytes Ciphertext]
/// [16B Poly1305 Auth Tag]
/// ```
/// Bytes `0..28` (`magic + iterations + salt`) are authenticated as AEAD AAD.
///
/// Legacy v2.0.1 format (fallback for decryption):
/// ```text
/// [12B Random Nonce]
/// [N bytes Ciphertext]
/// [16B Poly1305 Auth Tag]
/// ```
/// Key = `SHA-256(utf8(password))`, AAD = empty.
class CryptoFormat {
  CryptoFormat._();

  static const String encryptedExtension = '.chacha';

  /// 8-byte signature identifying v2 encrypted files ("FCRYPTO\x02").
  static const List<int> magicV2 = <int>[
    0x46, // F
    0x43, // C
    0x52, // R
    0x59, // Y
    0x50, // P
    0x54, // T
    0x4F, // O
    0x02, // version 2
  ];

  static const int magicSize = 8;
  static const int iterationsSize = 4;
  static const int saltSize = 16;
  static const int nonceSize = 12;
  static const int tagSize = 16;
  static const int keySize = 32;

  /// Associated Authenticated Data length for v2: magic(8) + iterations(4) + salt(16).
  static const int v2AadLength = magicSize + iterationsSize + saltSize; // 28
  static const int v2HeaderLength = v2AadLength + nonceSize; // 40
  static const int v2MinLength = v2HeaderLength + tagSize; // 56

  static const int legacyMinLength = nonceSize + tagSize; // 28

  static const int defaultIterations = 100000;
  static const int minIterations = 1000;
  static const int maxIterations = 5000000;

  /// Returns `true` if [bytes] begins with the 8-byte v2 magic header.
  static bool hasV2Magic(Uint8List bytes) {
    if (bytes.length < magicSize) return false;
    for (int i = 0; i < magicSize; i++) {
      if (bytes[i] != magicV2[i]) return false;
    }
    return true;
  }

  /// Builds the 28-byte AAD prefix (`magic + iterations + salt`) for v2.
  static Uint8List buildV2Aad({
    required int iterations,
    required Uint8List salt,
  }) {
    if (salt.length != saltSize) {
      throw ArgumentError.value(salt.length, 'salt.length', 'Must be $saltSize');
    }
    if (iterations < minIterations || iterations > maxIterations) {
      throw ArgumentError.value(
        iterations,
        'iterations',
        'Must be between $minIterations and $maxIterations',
      );
    }

    final aad = Uint8List(v2AadLength);
    aad.setRange(0, magicSize, magicV2);
    ByteData.sublistView(aad, magicSize, magicSize + iterationsSize)
        .setUint32(0, iterations, Endian.big);
    aad.setRange(magicSize + iterationsSize, v2AadLength, salt);
    return aad;
  }

  /// Parses a v2 payload from raw encrypted file bytes.
  static ParsedV2Payload parseV2(Uint8List bytes) {
    if (bytes.length < v2MinLength) {
      throw const InvalidEncryptedFileException(
        'Encrypted v2 file is truncated.',
      );
    }

    final iterations = ByteData.sublistView(
      bytes,
      magicSize,
      magicSize + iterationsSize,
    ).getUint32(0, Endian.big);

    if (iterations < minIterations || iterations > maxIterations) {
      throw InvalidEncryptedFileException(
        'Unsupported PBKDF2 iteration count: $iterations',
      );
    }

    final aad = Uint8List.sublistView(bytes, 0, v2AadLength);
    final salt = Uint8List.sublistView(
      bytes,
      magicSize + iterationsSize,
      v2AadLength,
    );
    final nonce = Uint8List.sublistView(bytes, v2AadLength, v2HeaderLength);
    final cipherWithTag = Uint8List.sublistView(bytes, v2HeaderLength);

    return ParsedV2Payload(
      iterations: iterations,
      aad: aad,
      salt: salt,
      nonce: nonce,
      cipherWithTag: cipherWithTag,
    );
  }

  /// Parses a legacy v2.0.1 payload (`[12B nonce][ciphertext][16B tag]`).
  static ParsedLegacyPayload parseLegacy(Uint8List bytes) {
    if (bytes.length < legacyMinLength) {
      throw const InvalidEncryptedFileException(
        'File is too short to be a valid encrypted file.',
      );
    }

    final nonce = Uint8List.sublistView(bytes, 0, nonceSize);
    final cipherWithTag = Uint8List.sublistView(bytes, nonceSize);
    return ParsedLegacyPayload(nonce: nonce, cipherWithTag: cipherWithTag);
  }
}

class ParsedV2Payload {
  final int iterations;
  final Uint8List aad;
  final Uint8List salt;
  final Uint8List nonce;
  final Uint8List cipherWithTag;

  const ParsedV2Payload({
    required this.iterations,
    required this.aad,
    required this.salt,
    required this.nonce,
    required this.cipherWithTag,
  });
}

class ParsedLegacyPayload {
  final Uint8List nonce;
  final Uint8List cipherWithTag;

  const ParsedLegacyPayload({
    required this.nonce,
    required this.cipherWithTag,
  });
}
