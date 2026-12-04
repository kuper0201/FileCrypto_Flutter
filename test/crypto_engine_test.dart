import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/export.dart';

import 'package:file_crypto/core/crypto/crypto_engine.dart';
import 'package:file_crypto/core/crypto/crypto_exceptions.dart';
import 'package:file_crypto/core/crypto/crypto_format.dart';

/// Helper that builds a legacy v2.0.1 `.chacha` payload:
/// `[12B nonce][ChaCha20Poly1305(SHA256(password), empty AAD)]`.
Uint8List _encryptLegacyV201(Uint8List plain, String password) {
  final keyBytes =
      Uint8List.fromList(sha256.convert(utf8.encode(password)).bytes);
  final nonce = Uint8List.fromList(List.generate(12, (i) => i + 1));

  final cipher = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305());
  cipher.init(true, AEADParameters(KeyParameter(keyBytes), 128, nonce, Uint8List(0)));

  final out = Uint8List(cipher.getOutputSize(plain.length));
  int len = cipher.processBytes(plain, 0, plain.length, out, 0);
  len += cipher.doFinal(out, len);

  final result = Uint8List(nonce.length + len);
  result.setRange(0, nonce.length, nonce);
  result.setRange(nonce.length, result.length, out.sublist(0, len));
  return result;
}

void main() {
  const fastIterations = 2000;

  group('CryptoEngine v2 (PBKDF2-HMAC-SHA256 + ChaCha20-Poly1305)', () {
    test('round-trip with default 100,000 iterations and v2 magic header', () {
      final plain = Uint8List.fromList(List.generate(256, (i) => i));
      final encrypted = CryptoEngine.encryptBytes(plain, 'StrongPass!2026');

      expect(CryptoFormat.hasV2Magic(encrypted), isTrue);
      expect(
        encrypted.length,
        equals(plain.length + CryptoFormat.v2MinLength),
      );

      final decrypted = CryptoEngine.decryptBytes(encrypted, 'StrongPass!2026');
      expect(decrypted.usedLegacyFormat, isFalse);
      expect(decrypted.bytes, equals(plain));
    });

    test('round-trip with empty data', () {
      final plain = Uint8List(0);
      final encrypted = CryptoEngine.encryptBytes(
        plain,
        'password',
        iterations: fastIterations,
      );

      expect(encrypted.length, equals(CryptoFormat.v2MinLength));

      final decrypted = CryptoEngine.decryptBytes(encrypted, 'password');
      expect(decrypted.usedLegacyFormat, isFalse);
      expect(decrypted.bytes, isEmpty);
    });

    test('round-trip with single byte', () {
      final plain = Uint8List.fromList([42]);
      final encrypted = CryptoEngine.encryptBytes(
        plain,
        'pw',
        iterations: fastIterations,
      );

      final decrypted = CryptoEngine.decryptBytes(encrypted, 'pw');
      expect(decrypted.bytes, equals(plain));
    });

    test('round-trip with large binary payload and Unicode password', () {
      const password = '암호화테스트🔐🔒';
      final plain = Uint8List.fromList(
        List.generate(100000, (i) => (i * 31 + 17) % 256),
      );

      final encrypted = CryptoEngine.encryptBytes(
        plain,
        password,
        iterations: fastIterations,
      );
      expect(encrypted, isNot(equals(plain)));

      final decrypted = CryptoEngine.decryptBytes(encrypted, password);
      expect(decrypted.usedLegacyFormat, isFalse);
      expect(decrypted.bytes, equals(plain));
    });

    test('identical inputs produce different ciphertexts due to random salt/nonce', () {
      final plain = Uint8List.fromList(List.generate(64, (i) => i));

      final enc1 = CryptoEngine.encryptBytes(
        plain,
        'same_password',
        iterations: fastIterations,
      );
      final enc2 = CryptoEngine.encryptBytes(
        plain,
        'same_password',
        iterations: fastIterations,
      );

      expect(enc1, isNot(equals(enc2)));
    });

    test('wrong password throws WrongPasswordOrCorruptedException', () {
      final plain = Uint8List.fromList([10, 20, 30, 40, 50]);
      final encrypted = CryptoEngine.encryptBytes(
        plain,
        'correct_password',
        iterations: fastIterations,
      );

      expect(
        () => CryptoEngine.decryptBytes(encrypted, 'wrong_password'),
        throwsA(isA<WrongPasswordOrCorruptedException>()),
      );
    });

    test('tampered ciphertext throws WrongPasswordOrCorruptedException', () {
      final plain = Uint8List.fromList(List.generate(128, (i) => i));
      final encrypted = CryptoEngine.encryptBytes(
        plain,
        'secret',
        iterations: fastIterations,
      );

      encrypted[CryptoFormat.v2HeaderLength] ^= 0xFF;

      expect(
        () => CryptoEngine.decryptBytes(encrypted, 'secret'),
        throwsA(isA<WrongPasswordOrCorruptedException>()),
      );
    });

    test('tampered salt (AAD) throws WrongPasswordOrCorruptedException', () {
      final plain = Uint8List.fromList(List.generate(64, (i) => i));
      final encrypted = CryptoEngine.encryptBytes(
        plain,
        'secret',
        iterations: fastIterations,
      );

      // Flip a bit inside the 16-byte salt region.
      encrypted[CryptoFormat.magicSize + CryptoFormat.iterationsSize] ^= 0x01;

      expect(
        () => CryptoEngine.decryptBytes(encrypted, 'secret'),
        throwsA(isA<WrongPasswordOrCorruptedException>()),
      );
    });

    test('tampered iterations (AAD) throws WrongPasswordOrCorruptedException', () {
      final plain = Uint8List.fromList(List.generate(64, (i) => i));
      final encrypted = CryptoEngine.encryptBytes(
        plain,
        'secret',
        iterations: fastIterations,
      );

      // Change valid iterations from 2000 -> 2001 (still within bounds, but breaks AAD + key).
      ByteData.sublistView(
        encrypted,
        CryptoFormat.magicSize,
        CryptoFormat.magicSize + CryptoFormat.iterationsSize,
      ).setUint32(0, fastIterations + 1, Endian.big);

      expect(
        () => CryptoEngine.decryptBytes(encrypted, 'secret'),
        throwsA(isA<WrongPasswordOrCorruptedException>()),
      );
    });

    test('out-of-range iterations header throws InvalidEncryptedFileException', () {
      final plain = Uint8List.fromList([1, 2, 3]);
      final encrypted = CryptoEngine.encryptBytes(
        plain,
        'secret',
        iterations: fastIterations,
      );

      ByteData.sublistView(
        encrypted,
        CryptoFormat.magicSize,
        CryptoFormat.magicSize + CryptoFormat.iterationsSize,
      ).setUint32(0, 10, Endian.big);

      expect(
        () => CryptoEngine.decryptBytes(encrypted, 'secret'),
        throwsA(isA<InvalidEncryptedFileException>()),
      );
    });

    test('truncated v2 file throws InvalidEncryptedFileException', () {
      final plain = Uint8List.fromList(List.generate(32, (i) => i));
      final encrypted = CryptoEngine.encryptBytes(
        plain,
        'secret',
        iterations: fastIterations,
      );

      final truncated = Uint8List.sublistView(encrypted, 0, 20);
      expect(
        () => CryptoEngine.decryptBytes(truncated, 'secret'),
        throwsA(isA<InvalidEncryptedFileException>()),
      );
    });
  });

  group('CryptoEngine legacy v2.0.1 fallback', () {
    test('decrypts legacy SHA-256 v2.0.1 payload cleanly', () {
      const password = 'legacy_password_201';
      final plain = Uint8List.fromList(
        List.generate(5000, (i) => (i * 7 + 3) % 256),
      );
      final legacyEncrypted = _encryptLegacyV201(plain, password);

      expect(CryptoFormat.hasV2Magic(legacyEncrypted), isFalse);

      final decrypted = CryptoEngine.decryptBytes(legacyEncrypted, password);
      expect(decrypted.usedLegacyFormat, isTrue);
      expect(decrypted.bytes, equals(plain));
    });

    test('wrong password on legacy file throws WrongPasswordOrCorruptedException', () {
      final plain = Uint8List.fromList([1, 2, 3, 4, 5]);
      final legacyEncrypted = _encryptLegacyV201(plain, 'correct');

      expect(
        () => CryptoEngine.decryptBytes(legacyEncrypted, 'wrong'),
        throwsA(isA<WrongPasswordOrCorruptedException>()),
      );
    });

    test('file shorter than 28 bytes throws InvalidEncryptedFileException', () {
      final tooShort = Uint8List.fromList([1, 2, 3, 4, 5]);
      expect(
        () => CryptoEngine.decryptBytes(tooShort, 'pw'),
        throwsA(isA<InvalidEncryptedFileException>()),
      );
    });
  });
}
