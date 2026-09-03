import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/date_utils.dart';
import '../data/db/app_database.dart';
import '../data/repositories/night_repository.dart';
import '../data/repositories/schedule_repository.dart';
import '../domain/models/adherence.dart';
import '../domain/models/sleep_night.dart';
import '../domain/models/sleep_schedule.dart';
import '../domain/models/sleep_source.dart';
import '../domain/models/trend.dart';
import '../domain/services/adherence_calculator.dart';
import '../domain/services/sample_data.dart';
import '../domain/services/schedule_calculator.dart';
import '../domain/services/trend_calculator.dart';
import '../notifications/notification_service.dart';
import 'home_snapshot.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => ScheduleRepository(ref.watch(databaseProvider)),
);

final nightRepositoryProvider = Provider<NightRepository>(
  (ref) => NightRepository(ref.watch(databaseProvider)),
);

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  ref.onDispose(service.cancelAll);
  return service;
});

const scheduleCalculator = ScheduleCalculator();
const adherenceCalculator = AdherenceCalculator();
const trendCalculator = TrendCalculator();

/// Null until onboarding has been completed.
final scheduleProvider = StreamProvider<SleepSchedule?>(
  (ref) => ref.watch(scheduleRepositoryProvider).watch(),
);

final nightsProvider = StreamProvider<List<SleepNight>>(
  (ref) => ref.watch(nightRepositoryProvider).watchAll(),
);

/// Drives live countdowns. Half-minute granularity is plenty for a clock face
/// and avoids rebuilding the tree every second.
final tickerProvider = StreamProvider<DateTime>((ref) async* {
  final clock = ref.watch(clockProvider);
  yield clock.now();
  yield* Stream.periodic(const Duration(seconds: 20), (_) => clock.now());
});

/// Set when the user picks a window explicitly; null means "decide for me".
final chartWindowOverrideProvider = StateProvider<int?>((ref) => null);

/// The number of nights shown on the trends chart.
///
/// Defaults to showing as much history as there is: a fortnight for someone a
/// week in, a month once they have more than that. Picking a window by hand
/// always wins.
final chartWindowProvider = Provider<int>((ref) {
  final override = ref.watch(chartWindowOverrideProvider);
  if (override != null) return override;

  final recorded = (ref.watch(nightsProvider).value ?? const <SleepNight>[])
      .where((n) => n.isComplete)
      .length;
  return recorded > 14 ? 30 : 14;
});

final homeSnapshotProvider = Provider<AsyncValue<HomeSnapshot>>((ref) {
  final schedule = ref.watch(scheduleProvider);
  final nights = ref.watch(nightsProvider);
  final now = ref.watch(tickerProvider);

  if (schedule.isLoading || nights.isLoading || now.isLoading) {
    return const AsyncValue.loading();
  }
  if (schedule.hasError) {
    return AsyncValue.error(schedule.error!, schedule.stackTrace!);
  }
  if (nights.hasError) {
    return AsyncValue.error(nights.error!, nights.stackTrace!);
  }

  final activeSchedule = schedule.value;
  if (activeSchedule == null) {
    return AsyncValue.error(StateError('No schedule configured'), StackTrace.current);
  }

  return AsyncValue.data(
    buildHomeSnapshot(
      schedule: activeSchedule,
      nights: nights.value ?? const [],
      now: now.value ?? ref.read(clockProvider).now(),
    ),
  );
});

/// Pure assembly of the home screen's view model, kept out of the widget tree
/// so it can be exercised directly in tests.
HomeSnapshot buildHomeSnapshot({
  required SleepSchedule schedule,
  required List<SleepNight> nights,
  required DateTime now,
}) {
  final byNight = {for (final n in nights) n.nightOf: n};

  final inProgress = nights.where((n) => n.isInProgress).fold<SleepNight?>(
    null,
    (best, n) => best == null || n.nightOf.isAfter(best.nightOf) ? n : best,
  );

  final completed = nights.where((n) => n.isComplete).toList()
    ..sort((a, b) => b.nightOf.compareTo(a.nightOf));
  final lastNight = completed.isEmpty ? null : completed.first;

  // A night is only "done" once its wake time has passed.
  final todaysWake = schedule.wakeTime.onDate(now);
  final lastNightKey = now.isBefore(todaysWake)
      ? dateOnly(now).subtract(const Duration(days: 1))
      : dateOnly(now);
  final recorded = byNight[lastNightKey];
  final pendingCheckIn =
      (recorded == null || !recorded.isComplete) && !now.isBefore(todaysWake)
          ? lastNightKey
          : null;

  return HomeSnapshot(
    schedule: schedule,
    now: now,
    nightInProgress: inProgress,
    lastNight: lastNight,
    lastAdherence:
        lastNight == null ? null : adherenceCalculator.evaluate(lastNight, schedule),
    pendingCheckInNight: pendingCheckIn,
    tonightsBedtime: scheduleCalculator.tonightsBedtime(now, schedule),
    trend: trendCalculator.summarise(nights, schedule),
  );
}

final trendProvider = Provider<SleepTrend>((ref) {
  final nights = ref.watch(nightsProvider).value ?? const <SleepNight>[];
  final schedule = ref.watch(scheduleProvider).value;
  if (schedule == null) return const SleepTrend.empty();
  return trendCalculator.summarise(nights, schedule);
});

/// One slot per calendar night in the chart window; null where nothing was
/// recorded, so the chart can break the line instead of plotting a zero.
final chartSeriesProvider = Provider<List<SleepNight?>>((ref) {
  final nights = ref.watch(nightsProvider).value ?? const <SleepNight>[];
  final window = ref.watch(chartWindowProvider);
  final now = ref.watch(tickerProvider).value ?? ref.read(clockProvider).now();

  final byNight = {for (final n in nights) n.nightOf: n};
  final today = dateOnly(now);

  return List<SleepNight?>.generate(window, (i) {
    final date = today.subtract(Duration(days: window - 1 - i));
    final night = byNight[date];
    return night != null && night.isComplete ? night : null;
  });
});

/// All the writes the UI can perform.
class SleepActions {
  SleepActions(this._ref);

  final Ref _ref;

  NightRepository get _nights => _ref.read(nightRepositoryProvider);
  ScheduleRepository get _schedules => _ref.read(scheduleRepositoryProvider);
  Clock get _clock => _ref.read(clockProvider);

  Future<void> saveSchedule(SleepSchedule schedule) async {
    await _schedules.save(schedule);
    await _ref
        .read(notificationServiceProvider)
        .reschedule(schedule, _clock.now());
  }

  /// Records the moment the user says they are going to bed. Far more accurate
  /// than asking them to recall it the next morning.
  Future<void> startSleep() async {
    final now = _clock.now();
    final nightOf = SleepNight.resolveNightOf(asleepAt: now);
    final existing = await _nights.find(nightOf);

    await _nights.upsert(
      (existing ?? SleepNight(nightOf: nightOf, recordedAt: now, updatedAt: now))
          .copyWith(
        asleepAt: now,
        source: SleepSource.bedButton,
        updatedAt: now,
      ),
    );
  }

  /// Closes out the night in progress.
  Future<void> endSleep(SleepNight night) async {
    final now = _clock.now();
    await _nights.upsert(night.copyWith(wokeAt: now, updatedAt: now));
    await _ref.read(notificationServiceProvider).cancelCheckIn(night.nightOf);
  }

  /// Cancels an accidental "going to bed" tap.
  Future<void> cancelSleep(SleepNight night) => _nights.delete(night.nightOf);

  Future<void> logNight({
    required DateTime nightOf,
    required DateTime asleepAt,
    required DateTime wokeAt,
    int? quality,
    String? note,
    SleepSource source = SleepSource.manual,
  }) async {
    final now = _clock.now();
    final existing = await _nights.find(nightOf);

    await _nights.upsert(
      SleepNight(
        nightOf: nightOf,
        asleepAt: asleepAt,
        wokeAt: wokeAt,
        source: source,
        quality: quality,
        note: note,
        recordedAt: existing?.recordedAt ?? now,
        updatedAt: now,
      ),
    );
    await _ref.read(notificationServiceProvider).cancelCheckIn(nightOf);
  }

  Future<void> deleteNight(DateTime nightOf) => _nights.delete(nightOf);

  /// Fills in three weeks of plausible history.
  Future<void> loadSampleData(SleepSchedule schedule) async {
    final nights = const SampleDataGenerator()
        .generate(today: _clock.now(), schedule: schedule);
    await _nights.upsertAll(nights);
  }

  Future<void> clearHistory() => _nights.clear();

  Future<void> resetEverything() async {
    await _nights.clear();
    await _schedules.clear();
    await _ref.read(notificationServiceProvider).cancelAll();
  }
}

final sleepActionsProvider = Provider<SleepActions>(SleepActions.new);

/// Adherence for an arbitrary night, used by the history list.
Adherence? adherenceFor(SleepNight night, SleepSchedule schedule) =>
    adherenceCalculator.evaluate(night, schedule);
