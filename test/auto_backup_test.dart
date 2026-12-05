import 'package:account_app/service/auto_backup_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 2, 12);

  group('AutoBackupService.isBackupDue', () {
    test('first backup is always due', () {
      expect(
          AutoBackupService.isBackupDue(lastBackup: null, now: now, every: 0),
          isTrue);
    });

    test('daily setting (every = 0)', () {
      bool due(Duration ago) => AutoBackupService.isBackupDue(
          lastBackup: now.subtract(ago), now: now, every: 0);

      expect(due(const Duration(hours: 5)), isFalse);
      expect(due(const Duration(hours: 23)), isTrue);
      expect(due(const Duration(days: 3)), isTrue);
    });

    test('follows the 2 days, week and month settings', () {
      bool due(int every, Duration ago) => AutoBackupService.isBackupDue(
          lastBackup: now.subtract(ago), now: now, every: every);

      expect(due(1, const Duration(days: 1)), isFalse);
      expect(due(1, const Duration(days: 2)), isTrue);
      expect(due(2, const Duration(days: 6)), isFalse);
      expect(due(2, const Duration(days: 7)), isTrue);
      expect(due(3, const Duration(days: 20)), isFalse);
      expect(due(3, const Duration(days: 30)), isTrue);
    });

    test('out of range setting falls back to nearest interval', () {
      expect(
          AutoBackupService.isBackupDue(
              lastBackup: now.subtract(const Duration(days: 10)),
              now: now,
              every: 99),
          isFalse);
    });
  });
}
