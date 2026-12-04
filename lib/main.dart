import 'dart:io';

import 'package:desktop_window/desktop_window.dart';
import 'package:flutter/material.dart';

import 'package:file_crypto/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await DesktopWindow.setWindowSize(const Size(440, 720));
    await DesktopWindow.setMinWindowSize(const Size(380, 620));
  }

  runApp(const FileCryptoApp());
}
