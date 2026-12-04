import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pointycastle/export.dart';

import 'package:file_crypto/controllers/crypto_controller.dart';
import 'package:file_crypto/core/crypto/crypto_exceptions.dart';
import 'package:file_crypto/core/platform/foreground_service.dart';
import 'package:file_crypto/core/storage/file_storage_service.dart';
import 'package:file_crypto/models/crypto_mode.dart';

Uint8List _buildLegacyEncryptedFile(Uint8List plain, String password) {
  final keyBytes =
      Uint8List.fromList(sha256.convert(utf8.encode(password)).bytes);
  final nonce = Uint8List.fromList(List.generate(12, (i) => 100 + i));

  final cipher = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305());
  cipher.init(
    true,
    AEADParameters(KeyParameter(keyBytes), 128, nonce, Uint8List(0)),
  );
  final out = Uint8List(cipher.getOutputSize(plain.length));
  int len = cipher.processBytes(plain, 0, plain.length, out, 0);
  len += cipher.doFinal(out, len);

  final bytes = Uint8List(nonce.length + len);
  bytes.setRange(0, nonce.length, nonce);
  bytes.setRange(nonce.length, bytes.length, out.sublist(0, len));
  return bytes;
}

void main() {
  late Directory inputDir;
  late Directory outputDir;
  late DirectoryFileStorageService storage;

  setUp(() async {
    inputDir = await Directory.systemTemp.createTemp('fc_in_');
    outputDir = await Directory.systemTemp.createTemp('fc_out_');
    storage = DirectoryFileStorageService(outputDir);
  });

  tearDown(() async {
    await inputDir.delete(recursive: true);
    await outputDir.delete(recursive: true);
  });

  group('CryptoController batch pipeline', () {
    test('encrypts and decrypts files end-to-end via background Isolate', () async {
      final originalBytes = Uint8List.fromList(
        List.generate(4096, (i) => (i * 13 + 5) % 256),
      );
      final srcFile = File(p.join(inputDir.path, 'document.pdf'));
      await srcFile.writeAsBytes(originalBytes);

      final encryptController = CryptoController(
        mode: CryptoMode.encrypt,
        storage: storage,
        backgroundTask: const NoOpBackgroundTaskService(),
        pbkdf2Iterations: 2000,
      );
      addTearDown(encryptController.dispose);

      final addSummary = await encryptController.addFilePaths([srcFile.path]);
      expect(addSummary.addedCount, equals(1));
      expect(encryptController.totalSizeBytes, equals(originalBytes.length));

      final encResult = await encryptController.execute(
        password: 'MySecretPassword!1',
        foregroundTitle: 'Encrypt',
        foregroundText: 'Processing...',
      );

      expect(encResult.allSucceeded, isTrue);
      expect(encResult.succeededCount, equals(1));
      expect(encryptController.isEmpty, isTrue);

      final encryptedPath = encResult.succeeded.first.outputPath!;
      expect(p.basename(encryptedPath), equals('document.pdf.chacha'));

      // Decrypt back
      final decryptController = CryptoController(
        mode: CryptoMode.decrypt,
        storage: storage,
        backgroundTask: const NoOpBackgroundTaskService(),
      );
      addTearDown(decryptController.dispose);

      await decryptController.addFilePaths([encryptedPath]);
      final decResult = await decryptController.execute(
        password: 'MySecretPassword!1',
        foregroundTitle: 'Decrypt',
        foregroundText: 'Processing...',
      );

      expect(decResult.allSucceeded, isTrue);
      expect(decResult.hasLegacyDecrypted, isFalse);
      final restoredFile = File(decResult.succeeded.first.outputPath!);
      expect(p.basename(restoredFile.path), equals('document.pdf'));
      expect(await restoredFile.readAsBytes(), equals(originalBytes));
    });

    test('skips duplicates and directories cleanly', () async {
      final file = File(p.join(inputDir.path, 'notes.txt'));
      await file.writeAsString('hello');
      final subDir = await Directory(p.join(inputDir.path, 'nested')).create();

      final controller = CryptoController(
        mode: CryptoMode.encrypt,
        storage: storage,
        backgroundTask: const NoOpBackgroundTaskService(),
        pbkdf2Iterations: 2000,
      );
      addTearDown(controller.dispose);

      final summary = await controller.addFilePaths([
        file.path,
        file.path,
        subDir.path,
      ]);

      expect(summary.addedCount, equals(1));
      expect(summary.skippedDuplicateCount, equals(1));
      expect(summary.skippedDirectoryCount, equals(1));
      expect(controller.fileCount, equals(1));
    });

    test('resolves output filename collisions cleanly without overwriting', () async {
      final f1 = File(p.join(inputDir.path, 'photo.jpg'));
      await f1.writeAsBytes([1, 2, 3]);

      final controller = CryptoController(
        mode: CryptoMode.encrypt,
        storage: storage,
        backgroundTask: const NoOpBackgroundTaskService(),
        pbkdf2Iterations: 2000,
      );
      addTearDown(controller.dispose);

      await controller.addFilePaths([f1.path]);
      final res1 = await controller.execute(
        password: 'pw',
        foregroundTitle: 'Encrypt',
        foregroundText: 'Processing...',
      );

      await controller.addFilePaths([f1.path]);
      final res2 = await controller.execute(
        password: 'pw',
        foregroundTitle: 'Encrypt',
        foregroundText: 'Processing...',
      );

      expect(
        p.basename(res1.succeeded.first.outputPath!),
        equals('photo.jpg.chacha'),
      );
      expect(
        p.basename(res2.succeeded.first.outputPath!),
        equals('photo (1).jpg.chacha'),
      );
    });

    test('handles partial failure: removes succeeded files and keeps failed files', () async {
      final f1 = File(p.join(inputDir.path, 'ok.txt'));
      final f2 = File(p.join(inputDir.path, 'other_pw.txt'));
      await f1.writeAsString('alpha');
      await f2.writeAsString('beta');

      final enc1 = CryptoController(
        mode: CryptoMode.encrypt,
        storage: storage,
        backgroundTask: const NoOpBackgroundTaskService(),
        pbkdf2Iterations: 2000,
      );
      addTearDown(enc1.dispose);

      await enc1.addFilePaths([f1.path]);
      final r1 = await enc1.execute(
        password: 'pwA',
        foregroundTitle: 'Encrypt',
        foregroundText: 'Processing...',
      );

      await enc1.addFilePaths([f2.path]);
      final r2 = await enc1.execute(
        password: 'pwB',
        foregroundTitle: 'Encrypt',
        foregroundText: 'Processing...',
      );

      final dec = CryptoController(
        mode: CryptoMode.decrypt,
        storage: storage,
        backgroundTask: const NoOpBackgroundTaskService(),
      );
      addTearDown(dec.dispose);

      await dec.addFilePaths([
        r1.succeeded.first.outputPath!,
        r2.succeeded.first.outputPath!,
      ]);

      final decResult = await dec.execute(
        password: 'pwA',
        foregroundTitle: 'Decrypt',
        foregroundText: 'Processing...',
      );

      expect(decResult.succeededCount, equals(1));
      expect(decResult.failedCount, equals(1));
      expect(
        decResult.failed.first.error,
        isA<WrongPasswordOrCorruptedException>(),
      );
      // Only the failed file remains in the queue for retry.
      expect(dec.fileCount, equals(1));
      expect(dec.files.first.name, equals('other_pw.txt.chacha'));
    });

    test('decrypts legacy v2.0.1 file and reports hasLegacyDecrypted', () async {
      final plain = Uint8List.fromList(utf8.encode('legacy secret content'));
      final legacyFile = File(p.join(inputDir.path, 'old.txt.chacha'));
      await legacyFile.writeAsBytes(_buildLegacyEncryptedFile(plain, 'oldpw'));

      final dec = CryptoController(
        mode: CryptoMode.decrypt,
        storage: storage,
        backgroundTask: const NoOpBackgroundTaskService(),
      );
      addTearDown(dec.dispose);

      await dec.addFilePaths([legacyFile.path]);
      final result = await dec.execute(
        password: 'oldpw',
        foregroundTitle: 'Decrypt',
        foregroundText: 'Processing...',
      );

      expect(result.allSucceeded, isTrue);
      expect(result.hasLegacyDecrypted, isTrue);
      final restored = await File(result.succeeded.first.outputPath!).readAsBytes();
      expect(restored, equals(plain));
    });
  });
}
