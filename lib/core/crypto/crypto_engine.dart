import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';

import 'package:file_crypto/core/crypto/crypto_exceptions.dart';
import 'package:file_crypto/core/crypto/crypto_format.dart';

/// Result of a decryption operation, including whether legacy v2.0.1 format was used.
class DecryptionOutput {
  final Uint8List bytes;
  final bool usedLegacyFormat;

  const DecryptionOutput({
    required this.bytes,
    required this.usedLegacyFormat,
  });
}

/// Stateless ChaCha20-Poly1305 AEAD encryption/decryption engine.
///
/// Safe to invoke directly inside `Isolate.run(...)`.
class CryptoEngine {
  CryptoEngine._();

  /// Encrypts [plainBytes] using v2 format:
  /// PBKDF2-HMAC-SHA256 + 16B random salt + 12B random nonce + ChaCha20-Poly1305 AEAD.
  static Uint8List encryptBytes(
    Uint8List plainBytes,
    String password, {
    int iterations = CryptoFormat.defaultIterations,
  }) {
    final salt = _randomBytes(CryptoFormat.saltSize);
    final nonce = _randomBytes(CryptoFormat.nonceSize);
    final aad = CryptoFormat.buildV2Aad(iterations: iterations, salt: salt);
    final key = _deriveKeyPbkdf2(password, salt, iterations);

    final cipherWithTag = _processAead(
      forEncryption: true,
      key: key,
      nonce: nonce,
      aad: aad,
      input: plainBytes,
    );

    final output = Uint8List(
      CryptoFormat.v2HeaderLength + cipherWithTag.length,
    );
    output.setRange(0, CryptoFormat.v2AadLength, aad);
    output.setRange(CryptoFormat.v2AadLength, CryptoFormat.v2HeaderLength, nonce);
    output.setRange(CryptoFormat.v2HeaderLength, output.length, cipherWithTag);
    return output;
  }

  /// Decrypts [encryptedBytes], supporting both v2 (PBKDF2) and legacy v2.0.1 (SHA-256) formats.
  static DecryptionOutput decryptBytes(
    Uint8List encryptedBytes,
    String password,
  ) {
    if (CryptoFormat.hasV2Magic(encryptedBytes)) {
      final parsed = CryptoFormat.parseV2(encryptedBytes);
      final key = _deriveKeyPbkdf2(password, parsed.salt, parsed.iterations);
      final plain = _decryptAeadOrThrow(
        key: key,
        nonce: parsed.nonce,
        aad: parsed.aad,
        cipherWithTag: parsed.cipherWithTag,
      );
      return DecryptionOutput(bytes: plain, usedLegacyFormat: false);
    }

    // Legacy v2.0.1 fallback: [12B nonce][ciphertext][16B tag], SHA-256(password), empty AAD.
    final legacy = CryptoFormat.parseLegacy(encryptedBytes);
    final legacyKey = _deriveKeyLegacySha256(password);
    final plain = _decryptAeadOrThrow(
      key: legacyKey,
      nonce: legacy.nonce,
      aad: Uint8List(0),
      cipherWithTag: legacy.cipherWithTag,
    );
    return DecryptionOutput(bytes: plain, usedLegacyFormat: true);
  }

  static Uint8List _decryptAeadOrThrow({
    required Uint8List key,
    required Uint8List nonce,
    required Uint8List aad,
    required Uint8List cipherWithTag,
  }) {
    try {
      return _processAead(
        forEncryption: false,
        key: key,
        nonce: nonce,
        aad: aad,
        input: cipherWithTag,
      );
    } on InvalidCipherTextException {
      throw const WrongPasswordOrCorruptedException();
    } on ArgumentError {
      throw const WrongPasswordOrCorruptedException();
    }
  }

  static Uint8List _processAead({
    required bool forEncryption,
    required Uint8List key,
    required Uint8List nonce,
    required Uint8List aad,
    required Uint8List input,
  }) {
    final cipher = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305());
    cipher.init(
      forEncryption,
      AEADParameters(
        KeyParameter(key),
        CryptoFormat.tagSize * 8,
        nonce,
        aad,
      ),
    );

    final outSize = cipher.getOutputSize(input.length);
    final output = Uint8List(outSize);
    int len = cipher.processBytes(input, 0, input.length, output, 0);
    len += cipher.doFinal(output, len);
    return Uint8List.fromList(Uint8List.sublistView(output, 0, len));
  }

  static Uint8List _deriveKeyPbkdf2(
    String password,
    Uint8List salt,
    int iterations,
  ) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
    derivator.init(Pbkdf2Parameters(salt, iterations, CryptoFormat.keySize));
    final passwordBytes = Uint8List.fromList(utf8.encode(password));
    return derivator.process(passwordBytes);
  }

  static Uint8List _deriveKeyLegacySha256(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return Uint8List.fromList(hash.bytes.sublist(0, CryptoFormat.keySize));
  }

  static Uint8List _randomBytes(int length) {
    final random = Random.secure();
    final bytes = Uint8List(length);
    for (int i = 0; i < length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return bytes;
  }
}
