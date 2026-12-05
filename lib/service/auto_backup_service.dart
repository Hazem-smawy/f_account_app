import 'dart:io' as io;

import 'package:account_app/service/database/helper/database_service.dart';
import 'package:account_app/service/database/sitting_data.dart';
import 'package:account_app/service/http_service/google_drive_service.dart';
import 'package:external_path/external_path.dart' as ex;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

enum AutoBackupResult { disabled, noNewData, notDue, success, failed }

/// Automatic backup driven by the settings stored in the `sitting` table.
///
/// Runs from background fetch (including the Android headless task), so it
/// must not use GetX dialogs, snackbars or interactive sign-in.
class AutoBackupService {
  /// Backup interval in days for each value of `SittingModel.every`.
  static const intervalsInDays = [1, 2, 7, 30];

  /// Background fetch fires roughly every 24h, so allow a little early drift.
  static const _tolerance = Duration(hours: 2);

  static const _lastBackupFileName = 'last_auto_backup.txt';

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static FlutterLocalNotificationsPlugin get notificationsPlugin =>
      _notifications;
  static bool _notificationsReady = false;
  static bool _running = false;

  static bool isBackupDue({
    required DateTime? lastBackup,
    required DateTime now,
    required int every,
  }) {
    if (lastBackup == null) return true;
    final days = intervalsInDays[every.clamp(0, intervalsInDays.length - 1)];
    return now.difference(lastBackup) >= Duration(days: days) - _tolerance;
  }

  static Future<AutoBackupResult> runIfDue() async {
    if (_running) return AutoBackupResult.notDue;
    _running = true;
    try {
      final sittingData = SittingData();
      final sitting = await sittingData.read(1);
      if (sitting == null || !sitting.isCopyOn) {
        return AutoBackupResult.disabled;
      }
      if (!sitting.newData) return AutoBackupResult.noNewData;
      if (!isBackupDue(
        lastBackup: await readLastBackupTime(),
        now: DateTime.now(),
        every: sitting.every,
      )) {
        return AutoBackupResult.notDue;
      }

      final uploaded = await _uploadToGoogleDrive();
      await _copyToLocalFolder();

      if (uploaded) {
        await sittingData.updateNewData(0);
        await markBackupDone();
        await _notify("تم عمل نسخة إحتياطية");
        return AutoBackupResult.success;
      }
      await _notify("تعذر رفع النسخة الإحتياطية الى جوجل درايف");
      return AutoBackupResult.failed;
    } catch (e) {
      debugPrint('Auto backup failed: $e');
      return AutoBackupResult.failed;
    } finally {
      _running = false;
    }
  }

  static Future<DateTime?> readLastBackupTime() async {
    try {
      final file = await _lastBackupFile();
      if (!await file.exists()) return null;
      return DateTime.tryParse((await file.readAsString()).trim());
    } catch (_) {
      return null;
    }
  }

  static Future<void> markBackupDone() async {
    try {
      final file = await _lastBackupFile();
      await file.create(recursive: true);
      await file.writeAsString(DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('Could not save last backup time: $e');
    }
  }

  static Future<io.File> _lastBackupFile() async {
    final dir = await getApplicationSupportDirectory();
    return io.File(p.join(dir.path, _lastBackupFileName));
  }

  static Future<bool> _uploadToGoogleDrive() async {
    if (!GoogleDriveAppData.isConfigured) return false;
    final drive = GoogleDriveAppData();
    GoogleSignInAccount? user;
    try {
      user = await drive.googleSignIn.signInSilently();
    } catch (e) {
      debugPrint('Silent Google sign-in failed: $e');
    }
    if (user == null) return false;

    final driveApi = await drive.getDriveApi(user);
    if (driveApi == null) return false;

    final dbFile = io.File(await DatabaseService().fullPath);
    if (!await dbFile.exists()) return false;

    final response =
        await drive.uploadDriveFile(driveApi: driveApi, file: dbFile);
    return response != null;
  }

  static Future<void> _copyToLocalFolder() async {
    try {
      final dbFile = io.File(await DatabaseService().fullPath);
      if (!await dbFile.exists()) return;

      final String folder;
      if (io.Platform.isIOS) {
        folder = (await getApplicationDocumentsDirectory()).path;
      } else {
        // Permissions cannot be requested in the background.
        final granted = await Permission.manageExternalStorage.isGranted ||
            await Permission.storage.isGranted;
        if (!granted) return;
        final downloads =
            await ex.ExternalPath.getExternalStoragePublicDirectory(
                ex.ExternalPath.DIRECTORY_DOWNLOADS);
        folder = p.join(downloads, 'E-smart', 'database_copy');
      }

      final target = io.File(p.join(
          folder, 'account_app${DateTime.now().millisecondsSinceEpoch}.db'));
      await target.create(recursive: true);
      await dbFile.copy(target.path);
    } catch (e) {
      debugPrint('Local auto backup failed: $e');
    }
  }

  static Future<void> initNotifications() async {
    if (_notificationsReady) return;
    try {
      // Asking for permission here would block background runs until the
      // user answers; see [requestNotificationPermission].
      await _notifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('logo'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _notificationsReady = true;
    } catch (e) {
      debugPrint('Notifications init failed: $e');
    }
  }

  /// Call from the UI, e.g. when the user turns automatic backup on.
  static Future<void> requestNotificationPermission() async {
    await initNotifications();
    try {
      await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      await _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  static Future<void> _notify(String body) async {
    await initNotifications();
    try {
      await _notifications.show(
        90,
        "النسخ الإ حتياطي",
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
              "coding is the life", "android channal service",
              ongoing: false, icon: "logo"),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('Backup notification failed: $e');
    }
  }
}
