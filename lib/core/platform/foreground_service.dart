import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Abstraction for keeping long-running crypto tasks alive in the background.
abstract class BackgroundTaskService {
  void init();
  Future<void> start({required String title, required String text});
  Future<void> stop();
}

/// Android-only implementation backed by `flutter_foreground_task`.
/// Safely no-ops on desktop and non-Android platforms.
class PlatformForegroundService implements BackgroundTaskService {
  bool _initialized = false;

  @override
  void init() {
    if (!Platform.isAndroid || _initialized) return;
    _initialized = true;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'foreground_service',
        channelName: 'FileCrypto Processing',
        channelDescription:
            'Shows progress while FileCrypto encrypts or decrypts files.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5000),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }

  @override
  Future<void> start({required String title, required String text}) async {
    if (!Platform.isAndroid) return;
    init();
    await FlutterForegroundTask.startService(
      notificationTitle: title,
      notificationText: text,
    );
  }

  @override
  Future<void> stop() async {
    if (!Platform.isAndroid) return;
    await FlutterForegroundTask.stopService();
  }
}

/// No-op implementation useful for unit and widget tests.
class NoOpBackgroundTaskService implements BackgroundTaskService {
  const NoOpBackgroundTaskService();

  @override
  void init() {}

  @override
  Future<void> start({required String title, required String text}) async {}

  @override
  Future<void> stop() async {}
}
