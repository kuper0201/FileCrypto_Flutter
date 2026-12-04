import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:file_crypto/app.dart';
import 'package:file_crypto/controllers/app_settings_controller.dart';
import 'package:file_crypto/controllers/crypto_controller.dart';
import 'package:file_crypto/core/platform/foreground_service.dart';
import 'package:file_crypto/models/crypto_file_item.dart';
import 'package:file_crypto/models/crypto_mode.dart';

void main() {
  testWidgets('renders Encrypt workspace in English and switches to Korean',
      (WidgetTester tester) async {
    final settings = AppSettingsController(initialLocale: const Locale('en'));
    addTearDown(settings.dispose);

    await tester.pumpWidget(
      FileCryptoApp(
        settingsController: settings,
        backgroundTaskService: const NoOpBackgroundTaskService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Encrypt Files'), findsOneWidget);
    expect(find.text('Select files to encrypt'), findsOneWidget);

    // Switch language to Korean via settings popup menu
    await tester.tap(find.byKey(const ValueKey('language_menu_encrypt')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('한국어'));
    await tester.pumpAndSettle();

    expect(find.text('파일 암호화'), findsOneWidget);
    expect(find.text('암호화할 파일을 선택하세요'), findsOneWidget);
  });

  testWidgets('preserves file lists across Encrypt and Decrypt tab switches',
      (WidgetTester tester) async {
    final settings = AppSettingsController(initialLocale: const Locale('en'));
    final encryptController = CryptoController(
      mode: CryptoMode.encrypt,
      backgroundTask: const NoOpBackgroundTaskService(),
    );
    final decryptController = CryptoController(
      mode: CryptoMode.decrypt,
      backgroundTask: const NoOpBackgroundTaskService(),
    );
    addTearDown(() {
      settings.dispose();
      encryptController.dispose();
      decryptController.dispose();
    });

    encryptController.insertAt(
      0,
      CryptoFileItem.fromPath('/tmp/report.pdf', sizeBytes: 2048),
    );
    decryptController.insertAt(
      0,
      CryptoFileItem.fromPath('/tmp/secret.bin.chacha', sizeBytes: 4096),
    );

    await tester.pumpWidget(
      FileCryptoApp(
        settingsController: settings,
        encryptController: encryptController,
        decryptController: decryptController,
        backgroundTaskService: const NoOpBackgroundTaskService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('report.pdf'), findsOneWidget);

    // Switch to Decrypt tab
    await tester.tap(find.text('Decrypt'));
    await tester.pumpAndSettle();

    expect(find.text('secret.bin.chacha'), findsOneWidget);

    // Switch back to Encrypt tab and verify state was preserved
    await tester.tap(find.text('Encrypt').first);
    await tester.pumpAndSettle();

    expect(find.text('report.pdf'), findsOneWidget);
  });

  testWidgets('cycles theme mode via header toggle button',
      (WidgetTester tester) async {
    final settings = AppSettingsController(
      initialThemeMode: ThemeMode.system,
      initialLocale: const Locale('en'),
    );
    addTearDown(settings.dispose);

    await tester.pumpWidget(
      FileCryptoApp(
        settingsController: settings,
        backgroundTaskService: const NoOpBackgroundTaskService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(settings.themeMode, equals(ThemeMode.system));

    await tester.tap(find.byKey(const ValueKey('theme_toggle_encrypt')));
    await tester.pumpAndSettle();
    expect(settings.themeMode, equals(ThemeMode.light));

    await tester.tap(find.byKey(const ValueKey('theme_toggle_encrypt')));
    await tester.pumpAndSettle();
    expect(settings.themeMode, equals(ThemeMode.dark));
  });

  testWidgets('encrypt password dialog validates mismatch and shows strength',
      (WidgetTester tester) async {
    final settings = AppSettingsController(initialLocale: const Locale('en'));
    final encryptController = CryptoController(
      mode: CryptoMode.encrypt,
      backgroundTask: const NoOpBackgroundTaskService(),
    );
    addTearDown(() {
      settings.dispose();
      encryptController.dispose();
    });

    encryptController.insertAt(
      0,
      CryptoFileItem.fromPath('/tmp/notes.txt', sizeBytes: 512),
    );

    await tester.pumpWidget(
      FileCryptoApp(
        settingsController: settings,
        encryptController: encryptController,
        backgroundTaskService: const NoOpBackgroundTaskService(),
      ),
    );
    await tester.pumpAndSettle();

    // Open PasswordDialog via extended FAB
    await tester.tap(find.byKey(const ValueKey('fab_action_encrypt')));
    await tester.pumpAndSettle();

    expect(find.text('Set Encryption Password'), findsOneWidget);

    // Enter strong password and mismatched confirmation
    await tester.enterText(
      find.byKey(const ValueKey('password_field')),
      'SuperStrong!2026',
    );
    await tester.pump();
    expect(find.text('Strong'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('confirm_password_field')),
      'DifferentPass',
    );
    await tester.tap(find.byKey(const ValueKey('password_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match'), findsOneWidget);
    // Dialog stays open on validation error
    expect(find.text('Set Encryption Password'), findsOneWidget);
  });

  testWidgets('remove button removes file and Undo restores it',
      (WidgetTester tester) async {
    final settings = AppSettingsController(initialLocale: const Locale('en'));
    final encryptController = CryptoController(
      mode: CryptoMode.encrypt,
      backgroundTask: const NoOpBackgroundTaskService(),
    );
    addTearDown(() {
      settings.dispose();
      encryptController.dispose();
    });

    encryptController.insertAt(
      0,
      CryptoFileItem.fromPath('/tmp/archive.zip', sizeBytes: 1024),
    );

    await tester.pumpWidget(
      FileCryptoApp(
        settingsController: settings,
        encryptController: encryptController,
        backgroundTaskService: const NoOpBackgroundTaskService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('remove_/tmp/archive.zip')));
    await tester.pumpAndSettle();

    expect(encryptController.isEmpty, isTrue);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(encryptController.fileCount, equals(1));
    expect(find.text('archive.zip'), findsOneWidget);
  });
}
