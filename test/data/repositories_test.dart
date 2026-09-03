import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_helper/data/db/app_database.dart';
import 'package:sleep_helper/data/repositories/night_repository.dart';
import 'package:sleep_helper/data/repositories/schedule_repository.dart';
import 'package:sleep_helper/domain/models/clock_time.dart';
import 'package:sleep_helper/domain/models/sleep_night.dart';
import 'package:sleep_helper/domain/models/sleep_schedule.dart';
import 'package:sleep_helper/domain/models/sleep_source.dart';

void main() {
  late AppDatabase db;
  late NightRepository nights;
  late ScheduleRepository schedules;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    nights = NightRepository(db);
    schedules = ScheduleRepository(db);
  });

  tearDown(() => db.close());

  test('no stored schedule is what marks a first run', () async {
    expect(await schedules.load(), isNull);
  });

  test('a schedule round-trips through the database', () async {
    const schedule = SleepSchedule(
      goal: Duration(hours: 7, minutes: 30),
      bedtime: ClockTime(23 * 60 + 15),
      wakeTime: ClockTime(6 * 60 + 45),
      windDownEnabled: false,
    );

    await schedules.save(schedule);
    final loaded = await schedules.load();

    expect(loaded, isNotNull);
    expect(loaded!.goal, const Duration(hours: 7, minutes: 30));
    expect(loaded.bedtime, const ClockTime(23 * 60 + 15));
    expect(loaded.wakeTime, const ClockTime(6 * 60 + 45));
    expect(loaded.windDownEnabled, isFalse);
  });

  test('saving twice updates rather than duplicating', () async {
    await schedules.save(const SleepSchedule());
    await schedules.save(const SleepSchedule(goal: Duration(hours: 9)));

    expect((await schedules.load())!.goal, const Duration(hours: 9));
    expect(await db.select(db.scheduleRows).get(), hasLength(1));
  });

  test('a night round-trips with its source and rating', () async {
    final night = SleepNight(
      nightOf: DateTime(2026, 9, 2),
      asleepAt: DateTime(2026, 9, 1, 23, 20),
      wokeAt: DateTime(2026, 9, 2, 7, 5),
      source: SleepSource.bedButton,
      quality: 4,
      note: 'woke once',
      recordedAt: DateTime(2026, 9, 2, 7, 5),
      updatedAt: DateTime(2026, 9, 2, 7, 5),
    );

    await nights.upsert(night);
    final loaded = await nights.find(DateTime(2026, 9, 2));

    expect(loaded, isNotNull);
    expect(loaded!.duration, const Duration(hours: 7, minutes: 45));
    expect(loaded.source, SleepSource.bedButton);
    expect(loaded.quality, 4);
    expect(loaded.note, 'woke once');
  });

  test('a night is looked up by date regardless of the time passed in',
      () async {
    await nights.upsert(
      SleepNight(
        nightOf: DateTime(2026, 9, 2),
        asleepAt: DateTime(2026, 9, 1, 23),
        wokeAt: DateTime(2026, 9, 2, 7),
        recordedAt: DateTime(2026, 9, 2),
        updatedAt: DateTime(2026, 9, 2),
      ),
    );

    expect(await nights.find(DateTime(2026, 9, 2, 18, 43)), isNotNull);
  });

  test('re-logging the same night replaces it instead of adding a second row',
      () async {
    SleepNight build(Duration slept) => SleepNight(
          nightOf: DateTime(2026, 9, 2),
          asleepAt: DateTime(2026, 9, 1, 23),
          wokeAt: DateTime(2026, 9, 1, 23).add(slept),
          recordedAt: DateTime(2026, 9, 2),
          updatedAt: DateTime(2026, 9, 2),
        );

    await nights.upsert(build(const Duration(hours: 6)));
    await nights.upsert(build(const Duration(hours: 8)));

    final all = await nights.watchAll().first;
    expect(all, hasLength(1));
    expect(all.single.duration, const Duration(hours: 8));
  });

  test('nights come back most recent first', () async {
    for (final day in [1, 5, 3]) {
      await nights.upsert(
        SleepNight(
          nightOf: DateTime(2026, 9, day),
          asleepAt: DateTime(2026, 9, day - 1, 23),
          wokeAt: DateTime(2026, 9, day, 7),
          recordedAt: DateTime(2026, 9, day),
          updatedAt: DateTime(2026, 9, day),
        ),
      );
    }

    final all = await nights.watchAll().first;
    expect(all.map((n) => n.nightOf.day), [5, 3, 1]);
  });

  test('an unresolved night persists without a duration', () async {
    await nights.upsert(
      SleepNight(
        nightOf: DateTime(2026, 9, 2),
        asleepAt: DateTime(2026, 9, 1, 23),
        recordedAt: DateTime(2026, 9, 1, 23),
        updatedAt: DateTime(2026, 9, 1, 23),
      ),
    );

    final loaded = await nights.find(DateTime(2026, 9, 2));
    expect(loaded!.isInProgress, isTrue);
    expect(loaded.duration, isNull);
  });
}
