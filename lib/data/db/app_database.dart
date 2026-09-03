import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// One row per night, keyed by the wake date.
@DataClassName('NightRow')
class NightRows extends Table {
  DateTimeColumn get nightOf => dateTime()();
  DateTimeColumn get asleepAt => dateTime().nullable()();
  DateTimeColumn get wokeAt => dateTime().nullable()();
  TextColumn get source => text()();
  IntColumn get quality => integer().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get recordedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {nightOf};
}

/// The schedule is a row rather than a bag of preferences so that per-day or
/// weekday/weekend profiles remain possible without a migration rewrite.
@DataClassName('ScheduleRow')
class ScheduleRows extends Table {
  IntColumn get id => integer()();
  IntColumn get goalMinutes => integer()();
  IntColumn get bedtimeMinutes => integer()();
  IntColumn get wakeMinutes => integer()();
  IntColumn get windDownLeadMinutes => integer()();
  IntColumn get noScreensLeadMinutes => integer()();
  IntColumn get checkInDelayMinutes => integer()();
  BoolColumn get windDownEnabled => boolean()();
  BoolColumn get noScreensEnabled => boolean()();
  BoolColumn get bedtimeEnabled => boolean()();
  BoolColumn get checkInEnabled => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [NightRows, ScheduleRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'sleep_helper'));

  /// In-memory instance for tests: real SQL, no device, no mocks.
  AppDatabase.forTesting(super.executor);

  /// The single active schedule profile.
  static const int defaultScheduleId = 0;

  @override
  int get schemaVersion => 1;
}
