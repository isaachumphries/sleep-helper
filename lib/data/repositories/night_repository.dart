import 'package:drift/drift.dart';

import '../../core/date_utils.dart';
import '../../domain/models/sleep_night.dart';
import '../../domain/models/sleep_source.dart';
import '../db/app_database.dart';

/// Reads and writes recorded nights.
class NightRepository {
  NightRepository(this._db);

  final AppDatabase _db;

  /// Most recent first.
  Stream<List<SleepNight>> watchAll() {
    final query = _db.select(_db.nightRows)
      ..orderBy([(r) => OrderingTerm.desc(r.nightOf)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  Future<SleepNight?> find(DateTime nightOf) async {
    final query = _db.select(_db.nightRows)
      ..where((r) => r.nightOf.equals(dateOnly(nightOf)));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  Future<void> upsert(SleepNight night) {
    return _db.into(_db.nightRows).insertOnConflictUpdate(
          NightRowsCompanion.insert(
            nightOf: night.nightOf,
            asleepAt: Value(night.asleepAt),
            wokeAt: Value(night.wokeAt),
            source: night.source.name,
            quality: Value(night.quality),
            note: Value(night.note),
            recordedAt: night.recordedAt,
            updatedAt: night.updatedAt,
          ),
        );
  }

  Future<void> upsertAll(Iterable<SleepNight> nights) {
    return _db.batch((batch) {
      for (final night in nights) {
        batch.insert(
          _db.nightRows,
          NightRowsCompanion.insert(
            nightOf: night.nightOf,
            asleepAt: Value(night.asleepAt),
            wokeAt: Value(night.wokeAt),
            source: night.source.name,
            quality: Value(night.quality),
            note: Value(night.note),
            recordedAt: night.recordedAt,
            updatedAt: night.updatedAt,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  Future<void> delete(DateTime nightOf) {
    return (_db.delete(_db.nightRows)
          ..where((r) => r.nightOf.equals(dateOnly(nightOf))))
        .go();
  }

  Future<void> clear() => _db.delete(_db.nightRows).go();

  SleepNight _toDomain(NightRow row) => SleepNight(
        nightOf: row.nightOf,
        asleepAt: row.asleepAt,
        wokeAt: row.wokeAt,
        source: SleepSource.parse(row.source),
        quality: row.quality,
        note: row.note,
        recordedAt: row.recordedAt,
        updatedAt: row.updatedAt,
      );
}
