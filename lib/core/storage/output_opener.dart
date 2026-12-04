import 'dart:io';

/// Opens a directory in the host OS file manager on desktop platforms.
class OutputOpener {
  OutputOpener._();

  static bool get isSupported =>
      Platform.isMacOS || Platform.isWindows || Platform.isLinux;

  static Future<bool> openDirectory(String directoryPath) async {
    if (!isSupported) return false;
    try {
      final ProcessResult result;
      if (Platform.isMacOS) {
        result = await Process.run('open', [directoryPath]);
      } else if (Platform.isWindows) {
        result = await Process.run('explorer', [directoryPath]);
      } else {
        result = await Process.run('xdg-open', [directoryPath]);
      }
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }
}
