import 'package:drift/drift.dart';

import '../../domain/models/clock_time.dart';
import '../../domain/models/sleep_schedule.dart';
import '../db/app_database.dart';

/// Reads and writes the user's schedule.
///
/// The absence of a stored row is what marks a first run, so onboarding does
/// not need a separate flag that can drift out of sync with the data.
class ScheduleRepository {
  ScheduleRepository(this._db);

  final AppDatabase _db;

  Stream<SleepSchedule?> watch() {
    final query = _db.select(_db.scheduleRows)
      ..where((r) => r.id.equals(AppDatabase.defaultScheduleId));
    return query.watchSingleOrNull().map((row) => row == null ? null : _toDomain(row));
  }

  Future<SleepSchedule?> load() async {
    final query = _db.select(_db.scheduleRows)
      ..where((r) => r.id.equals(AppDatabase.defaultScheduleId));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  Future<void> save(SleepSchedule schedule) {
    return _db.into(_db.scheduleRows).insertOnConflictUpdate(
          ScheduleRowsCompanion.insert(
            id: Value(AppDatabase.defaultScheduleId),
            goalMinutes: schedule.goal.inMinutes,
            bedtimeMinutes: schedule.bedtime.minutesSinceMidnight,
            wakeMinutes: schedule.wakeTime.minutesSinceMidnight,
            windDownLeadMinutes: schedule.windDownLead.inMinutes,
            noScreensLeadMinutes: schedule.noScreensLead.inMinutes,
            checkInDelayMinutes: schedule.checkInDelay.inMinutes,
            windDownEnabled: schedule.windDownEnabled,
            noScreensEnabled: schedule.noScreensEnabled,
            bedtimeEnabled: schedule.bedtimeEnabled,
            checkInEnabled: schedule.checkInEnabled,
          ),
        );
  }

  Future<void> clear() =>
      _db.delete(_db.scheduleRows).go();

  SleepSchedule _toDomain(ScheduleRow row) => SleepSchedule(
        goal: Duration(minutes: row.goalMinutes),
        bedtime: ClockTime(row.bedtimeMinutes),
        wakeTime: ClockTime(row.wakeMinutes),
        windDownLead: Duration(minutes: row.windDownLeadMinutes),
        noScreensLead: Duration(minutes: row.noScreensLeadMinutes),
        checkInDelay: Duration(minutes: row.checkInDelayMinutes),
        windDownEnabled: row.windDownEnabled,
        noScreensEnabled: row.noScreensEnabled,
        bedtimeEnabled: row.bedtimeEnabled,
        checkInEnabled: row.checkInEnabled,
      );
}
