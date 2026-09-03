// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $NightRowsTable extends NightRows
    with TableInfo<$NightRowsTable, NightRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NightRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nightOfMeta = const VerificationMeta(
    'nightOf',
  );
  @override
  late final GeneratedColumn<DateTime> nightOf = GeneratedColumn<DateTime>(
    'night_of',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _asleepAtMeta = const VerificationMeta(
    'asleepAt',
  );
  @override
  late final GeneratedColumn<DateTime> asleepAt = GeneratedColumn<DateTime>(
    'asleep_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wokeAtMeta = const VerificationMeta('wokeAt');
  @override
  late final GeneratedColumn<DateTime> wokeAt = GeneratedColumn<DateTime>(
    'woke_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<int> quality = GeneratedColumn<int>(
    'quality',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    nightOf,
    asleepAt,
    wokeAt,
    source,
    quality,
    note,
    recordedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'night_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<NightRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('night_of')) {
      context.handle(
        _nightOfMeta,
        nightOf.isAcceptableOrUnknown(data['night_of']!, _nightOfMeta),
      );
    } else if (isInserting) {
      context.missing(_nightOfMeta);
    }
    if (data.containsKey('asleep_at')) {
      context.handle(
        _asleepAtMeta,
        asleepAt.isAcceptableOrUnknown(data['asleep_at']!, _asleepAtMeta),
      );
    }
    if (data.containsKey('woke_at')) {
      context.handle(
        _wokeAtMeta,
        wokeAt.isAcceptableOrUnknown(data['woke_at']!, _wokeAtMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nightOf};
  @override
  NightRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NightRow(
      nightOf: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}night_of'],
      )!,
      asleepAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}asleep_at'],
      ),
      wokeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}woke_at'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quality'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NightRowsTable createAlias(String alias) {
    return $NightRowsTable(attachedDatabase, alias);
  }
}

class NightRow extends DataClass implements Insertable<NightRow> {
  final DateTime nightOf;
  final DateTime? asleepAt;
  final DateTime? wokeAt;
  final String source;
  final int? quality;
  final String? note;
  final DateTime recordedAt;
  final DateTime updatedAt;
  const NightRow({
    required this.nightOf,
    this.asleepAt,
    this.wokeAt,
    required this.source,
    this.quality,
    this.note,
    required this.recordedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['night_of'] = Variable<DateTime>(nightOf);
    if (!nullToAbsent || asleepAt != null) {
      map['asleep_at'] = Variable<DateTime>(asleepAt);
    }
    if (!nullToAbsent || wokeAt != null) {
      map['woke_at'] = Variable<DateTime>(wokeAt);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || quality != null) {
      map['quality'] = Variable<int>(quality);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NightRowsCompanion toCompanion(bool nullToAbsent) {
    return NightRowsCompanion(
      nightOf: Value(nightOf),
      asleepAt: asleepAt == null && nullToAbsent
          ? const Value.absent()
          : Value(asleepAt),
      wokeAt: wokeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(wokeAt),
      source: Value(source),
      quality: quality == null && nullToAbsent
          ? const Value.absent()
          : Value(quality),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      recordedAt: Value(recordedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NightRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NightRow(
      nightOf: serializer.fromJson<DateTime>(json['nightOf']),
      asleepAt: serializer.fromJson<DateTime?>(json['asleepAt']),
      wokeAt: serializer.fromJson<DateTime?>(json['wokeAt']),
      source: serializer.fromJson<String>(json['source']),
      quality: serializer.fromJson<int?>(json['quality']),
      note: serializer.fromJson<String?>(json['note']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nightOf': serializer.toJson<DateTime>(nightOf),
      'asleepAt': serializer.toJson<DateTime?>(asleepAt),
      'wokeAt': serializer.toJson<DateTime?>(wokeAt),
      'source': serializer.toJson<String>(source),
      'quality': serializer.toJson<int?>(quality),
      'note': serializer.toJson<String?>(note),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NightRow copyWith({
    DateTime? nightOf,
    Value<DateTime?> asleepAt = const Value.absent(),
    Value<DateTime?> wokeAt = const Value.absent(),
    String? source,
    Value<int?> quality = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? recordedAt,
    DateTime? updatedAt,
  }) => NightRow(
    nightOf: nightOf ?? this.nightOf,
    asleepAt: asleepAt.present ? asleepAt.value : this.asleepAt,
    wokeAt: wokeAt.present ? wokeAt.value : this.wokeAt,
    source: source ?? this.source,
    quality: quality.present ? quality.value : this.quality,
    note: note.present ? note.value : this.note,
    recordedAt: recordedAt ?? this.recordedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NightRow copyWithCompanion(NightRowsCompanion data) {
    return NightRow(
      nightOf: data.nightOf.present ? data.nightOf.value : this.nightOf,
      asleepAt: data.asleepAt.present ? data.asleepAt.value : this.asleepAt,
      wokeAt: data.wokeAt.present ? data.wokeAt.value : this.wokeAt,
      source: data.source.present ? data.source.value : this.source,
      quality: data.quality.present ? data.quality.value : this.quality,
      note: data.note.present ? data.note.value : this.note,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NightRow(')
          ..write('nightOf: $nightOf, ')
          ..write('asleepAt: $asleepAt, ')
          ..write('wokeAt: $wokeAt, ')
          ..write('source: $source, ')
          ..write('quality: $quality, ')
          ..write('note: $note, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    nightOf,
    asleepAt,
    wokeAt,
    source,
    quality,
    note,
    recordedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NightRow &&
          other.nightOf == this.nightOf &&
          other.asleepAt == this.asleepAt &&
          other.wokeAt == this.wokeAt &&
          other.source == this.source &&
          other.quality == this.quality &&
          other.note == this.note &&
          other.recordedAt == this.recordedAt &&
          other.updatedAt == this.updatedAt);
}

class NightRowsCompanion extends UpdateCompanion<NightRow> {
  final Value<DateTime> nightOf;
  final Value<DateTime?> asleepAt;
  final Value<DateTime?> wokeAt;
  final Value<String> source;
  final Value<int?> quality;
  final Value<String?> note;
  final Value<DateTime> recordedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NightRowsCompanion({
    this.nightOf = const Value.absent(),
    this.asleepAt = const Value.absent(),
    this.wokeAt = const Value.absent(),
    this.source = const Value.absent(),
    this.quality = const Value.absent(),
    this.note = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NightRowsCompanion.insert({
    required DateTime nightOf,
    this.asleepAt = const Value.absent(),
    this.wokeAt = const Value.absent(),
    required String source,
    this.quality = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime recordedAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : nightOf = Value(nightOf),
       source = Value(source),
       recordedAt = Value(recordedAt),
       updatedAt = Value(updatedAt);
  static Insertable<NightRow> custom({
    Expression<DateTime>? nightOf,
    Expression<DateTime>? asleepAt,
    Expression<DateTime>? wokeAt,
    Expression<String>? source,
    Expression<int>? quality,
    Expression<String>? note,
    Expression<DateTime>? recordedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nightOf != null) 'night_of': nightOf,
      if (asleepAt != null) 'asleep_at': asleepAt,
      if (wokeAt != null) 'woke_at': wokeAt,
      if (source != null) 'source': source,
      if (quality != null) 'quality': quality,
      if (note != null) 'note': note,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NightRowsCompanion copyWith({
    Value<DateTime>? nightOf,
    Value<DateTime?>? asleepAt,
    Value<DateTime?>? wokeAt,
    Value<String>? source,
    Value<int?>? quality,
    Value<String?>? note,
    Value<DateTime>? recordedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NightRowsCompanion(
      nightOf: nightOf ?? this.nightOf,
      asleepAt: asleepAt ?? this.asleepAt,
      wokeAt: wokeAt ?? this.wokeAt,
      source: source ?? this.source,
      quality: quality ?? this.quality,
      note: note ?? this.note,
      recordedAt: recordedAt ?? this.recordedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nightOf.present) {
      map['night_of'] = Variable<DateTime>(nightOf.value);
    }
    if (asleepAt.present) {
      map['asleep_at'] = Variable<DateTime>(asleepAt.value);
    }
    if (wokeAt.present) {
      map['woke_at'] = Variable<DateTime>(wokeAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (quality.present) {
      map['quality'] = Variable<int>(quality.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NightRowsCompanion(')
          ..write('nightOf: $nightOf, ')
          ..write('asleepAt: $asleepAt, ')
          ..write('wokeAt: $wokeAt, ')
          ..write('source: $source, ')
          ..write('quality: $quality, ')
          ..write('note: $note, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleRowsTable extends ScheduleRows
    with TableInfo<$ScheduleRowsTable, ScheduleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalMinutesMeta = const VerificationMeta(
    'goalMinutes',
  );
  @override
  late final GeneratedColumn<int> goalMinutes = GeneratedColumn<int>(
    'goal_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bedtimeMinutesMeta = const VerificationMeta(
    'bedtimeMinutes',
  );
  @override
  late final GeneratedColumn<int> bedtimeMinutes = GeneratedColumn<int>(
    'bedtime_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wakeMinutesMeta = const VerificationMeta(
    'wakeMinutes',
  );
  @override
  late final GeneratedColumn<int> wakeMinutes = GeneratedColumn<int>(
    'wake_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _windDownLeadMinutesMeta =
      const VerificationMeta('windDownLeadMinutes');
  @override
  late final GeneratedColumn<int> windDownLeadMinutes = GeneratedColumn<int>(
    'wind_down_lead_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noScreensLeadMinutesMeta =
      const VerificationMeta('noScreensLeadMinutes');
  @override
  late final GeneratedColumn<int> noScreensLeadMinutes = GeneratedColumn<int>(
    'no_screens_lead_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkInDelayMinutesMeta =
      const VerificationMeta('checkInDelayMinutes');
  @override
  late final GeneratedColumn<int> checkInDelayMinutes = GeneratedColumn<int>(
    'check_in_delay_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _windDownEnabledMeta = const VerificationMeta(
    'windDownEnabled',
  );
  @override
  late final GeneratedColumn<bool> windDownEnabled = GeneratedColumn<bool>(
    'wind_down_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("wind_down_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _noScreensEnabledMeta = const VerificationMeta(
    'noScreensEnabled',
  );
  @override
  late final GeneratedColumn<bool> noScreensEnabled = GeneratedColumn<bool>(
    'no_screens_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("no_screens_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _bedtimeEnabledMeta = const VerificationMeta(
    'bedtimeEnabled',
  );
  @override
  late final GeneratedColumn<bool> bedtimeEnabled = GeneratedColumn<bool>(
    'bedtime_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bedtime_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _checkInEnabledMeta = const VerificationMeta(
    'checkInEnabled',
  );
  @override
  late final GeneratedColumn<bool> checkInEnabled = GeneratedColumn<bool>(
    'check_in_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("check_in_enabled" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goalMinutes,
    bedtimeMinutes,
    wakeMinutes,
    windDownLeadMinutes,
    noScreensLeadMinutes,
    checkInDelayMinutes,
    windDownEnabled,
    noScreensEnabled,
    bedtimeEnabled,
    checkInEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_minutes')) {
      context.handle(
        _goalMinutesMeta,
        goalMinutes.isAcceptableOrUnknown(
          data['goal_minutes']!,
          _goalMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_goalMinutesMeta);
    }
    if (data.containsKey('bedtime_minutes')) {
      context.handle(
        _bedtimeMinutesMeta,
        bedtimeMinutes.isAcceptableOrUnknown(
          data['bedtime_minutes']!,
          _bedtimeMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bedtimeMinutesMeta);
    }
    if (data.containsKey('wake_minutes')) {
      context.handle(
        _wakeMinutesMeta,
        wakeMinutes.isAcceptableOrUnknown(
          data['wake_minutes']!,
          _wakeMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wakeMinutesMeta);
    }
    if (data.containsKey('wind_down_lead_minutes')) {
      context.handle(
        _windDownLeadMinutesMeta,
        windDownLeadMinutes.isAcceptableOrUnknown(
          data['wind_down_lead_minutes']!,
          _windDownLeadMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_windDownLeadMinutesMeta);
    }
    if (data.containsKey('no_screens_lead_minutes')) {
      context.handle(
        _noScreensLeadMinutesMeta,
        noScreensLeadMinutes.isAcceptableOrUnknown(
          data['no_screens_lead_minutes']!,
          _noScreensLeadMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_noScreensLeadMinutesMeta);
    }
    if (data.containsKey('check_in_delay_minutes')) {
      context.handle(
        _checkInDelayMinutesMeta,
        checkInDelayMinutes.isAcceptableOrUnknown(
          data['check_in_delay_minutes']!,
          _checkInDelayMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkInDelayMinutesMeta);
    }
    if (data.containsKey('wind_down_enabled')) {
      context.handle(
        _windDownEnabledMeta,
        windDownEnabled.isAcceptableOrUnknown(
          data['wind_down_enabled']!,
          _windDownEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_windDownEnabledMeta);
    }
    if (data.containsKey('no_screens_enabled')) {
      context.handle(
        _noScreensEnabledMeta,
        noScreensEnabled.isAcceptableOrUnknown(
          data['no_screens_enabled']!,
          _noScreensEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_noScreensEnabledMeta);
    }
    if (data.containsKey('bedtime_enabled')) {
      context.handle(
        _bedtimeEnabledMeta,
        bedtimeEnabled.isAcceptableOrUnknown(
          data['bedtime_enabled']!,
          _bedtimeEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bedtimeEnabledMeta);
    }
    if (data.containsKey('check_in_enabled')) {
      context.handle(
        _checkInEnabledMeta,
        checkInEnabled.isAcceptableOrUnknown(
          data['check_in_enabled']!,
          _checkInEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkInEnabledMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_minutes'],
      )!,
      bedtimeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bedtime_minutes'],
      )!,
      wakeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wake_minutes'],
      )!,
      windDownLeadMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wind_down_lead_minutes'],
      )!,
      noScreensLeadMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}no_screens_lead_minutes'],
      )!,
      checkInDelayMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}check_in_delay_minutes'],
      )!,
      windDownEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}wind_down_enabled'],
      )!,
      noScreensEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}no_screens_enabled'],
      )!,
      bedtimeEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bedtime_enabled'],
      )!,
      checkInEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}check_in_enabled'],
      )!,
    );
  }

  @override
  $ScheduleRowsTable createAlias(String alias) {
    return $ScheduleRowsTable(attachedDatabase, alias);
  }
}

class ScheduleRow extends DataClass implements Insertable<ScheduleRow> {
  final int id;
  final int goalMinutes;
  final int bedtimeMinutes;
  final int wakeMinutes;
  final int windDownLeadMinutes;
  final int noScreensLeadMinutes;
  final int checkInDelayMinutes;
  final bool windDownEnabled;
  final bool noScreensEnabled;
  final bool bedtimeEnabled;
  final bool checkInEnabled;
  const ScheduleRow({
    required this.id,
    required this.goalMinutes,
    required this.bedtimeMinutes,
    required this.wakeMinutes,
    required this.windDownLeadMinutes,
    required this.noScreensLeadMinutes,
    required this.checkInDelayMinutes,
    required this.windDownEnabled,
    required this.noScreensEnabled,
    required this.bedtimeEnabled,
    required this.checkInEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal_minutes'] = Variable<int>(goalMinutes);
    map['bedtime_minutes'] = Variable<int>(bedtimeMinutes);
    map['wake_minutes'] = Variable<int>(wakeMinutes);
    map['wind_down_lead_minutes'] = Variable<int>(windDownLeadMinutes);
    map['no_screens_lead_minutes'] = Variable<int>(noScreensLeadMinutes);
    map['check_in_delay_minutes'] = Variable<int>(checkInDelayMinutes);
    map['wind_down_enabled'] = Variable<bool>(windDownEnabled);
    map['no_screens_enabled'] = Variable<bool>(noScreensEnabled);
    map['bedtime_enabled'] = Variable<bool>(bedtimeEnabled);
    map['check_in_enabled'] = Variable<bool>(checkInEnabled);
    return map;
  }

  ScheduleRowsCompanion toCompanion(bool nullToAbsent) {
    return ScheduleRowsCompanion(
      id: Value(id),
      goalMinutes: Value(goalMinutes),
      bedtimeMinutes: Value(bedtimeMinutes),
      wakeMinutes: Value(wakeMinutes),
      windDownLeadMinutes: Value(windDownLeadMinutes),
      noScreensLeadMinutes: Value(noScreensLeadMinutes),
      checkInDelayMinutes: Value(checkInDelayMinutes),
      windDownEnabled: Value(windDownEnabled),
      noScreensEnabled: Value(noScreensEnabled),
      bedtimeEnabled: Value(bedtimeEnabled),
      checkInEnabled: Value(checkInEnabled),
    );
  }

  factory ScheduleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleRow(
      id: serializer.fromJson<int>(json['id']),
      goalMinutes: serializer.fromJson<int>(json['goalMinutes']),
      bedtimeMinutes: serializer.fromJson<int>(json['bedtimeMinutes']),
      wakeMinutes: serializer.fromJson<int>(json['wakeMinutes']),
      windDownLeadMinutes: serializer.fromJson<int>(
        json['windDownLeadMinutes'],
      ),
      noScreensLeadMinutes: serializer.fromJson<int>(
        json['noScreensLeadMinutes'],
      ),
      checkInDelayMinutes: serializer.fromJson<int>(
        json['checkInDelayMinutes'],
      ),
      windDownEnabled: serializer.fromJson<bool>(json['windDownEnabled']),
      noScreensEnabled: serializer.fromJson<bool>(json['noScreensEnabled']),
      bedtimeEnabled: serializer.fromJson<bool>(json['bedtimeEnabled']),
      checkInEnabled: serializer.fromJson<bool>(json['checkInEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalMinutes': serializer.toJson<int>(goalMinutes),
      'bedtimeMinutes': serializer.toJson<int>(bedtimeMinutes),
      'wakeMinutes': serializer.toJson<int>(wakeMinutes),
      'windDownLeadMinutes': serializer.toJson<int>(windDownLeadMinutes),
      'noScreensLeadMinutes': serializer.toJson<int>(noScreensLeadMinutes),
      'checkInDelayMinutes': serializer.toJson<int>(checkInDelayMinutes),
      'windDownEnabled': serializer.toJson<bool>(windDownEnabled),
      'noScreensEnabled': serializer.toJson<bool>(noScreensEnabled),
      'bedtimeEnabled': serializer.toJson<bool>(bedtimeEnabled),
      'checkInEnabled': serializer.toJson<bool>(checkInEnabled),
    };
  }

  ScheduleRow copyWith({
    int? id,
    int? goalMinutes,
    int? bedtimeMinutes,
    int? wakeMinutes,
    int? windDownLeadMinutes,
    int? noScreensLeadMinutes,
    int? checkInDelayMinutes,
    bool? windDownEnabled,
    bool? noScreensEnabled,
    bool? bedtimeEnabled,
    bool? checkInEnabled,
  }) => ScheduleRow(
    id: id ?? this.id,
    goalMinutes: goalMinutes ?? this.goalMinutes,
    bedtimeMinutes: bedtimeMinutes ?? this.bedtimeMinutes,
    wakeMinutes: wakeMinutes ?? this.wakeMinutes,
    windDownLeadMinutes: windDownLeadMinutes ?? this.windDownLeadMinutes,
    noScreensLeadMinutes: noScreensLeadMinutes ?? this.noScreensLeadMinutes,
    checkInDelayMinutes: checkInDelayMinutes ?? this.checkInDelayMinutes,
    windDownEnabled: windDownEnabled ?? this.windDownEnabled,
    noScreensEnabled: noScreensEnabled ?? this.noScreensEnabled,
    bedtimeEnabled: bedtimeEnabled ?? this.bedtimeEnabled,
    checkInEnabled: checkInEnabled ?? this.checkInEnabled,
  );
  ScheduleRow copyWithCompanion(ScheduleRowsCompanion data) {
    return ScheduleRow(
      id: data.id.present ? data.id.value : this.id,
      goalMinutes: data.goalMinutes.present
          ? data.goalMinutes.value
          : this.goalMinutes,
      bedtimeMinutes: data.bedtimeMinutes.present
          ? data.bedtimeMinutes.value
          : this.bedtimeMinutes,
      wakeMinutes: data.wakeMinutes.present
          ? data.wakeMinutes.value
          : this.wakeMinutes,
      windDownLeadMinutes: data.windDownLeadMinutes.present
          ? data.windDownLeadMinutes.value
          : this.windDownLeadMinutes,
      noScreensLeadMinutes: data.noScreensLeadMinutes.present
          ? data.noScreensLeadMinutes.value
          : this.noScreensLeadMinutes,
      checkInDelayMinutes: data.checkInDelayMinutes.present
          ? data.checkInDelayMinutes.value
          : this.checkInDelayMinutes,
      windDownEnabled: data.windDownEnabled.present
          ? data.windDownEnabled.value
          : this.windDownEnabled,
      noScreensEnabled: data.noScreensEnabled.present
          ? data.noScreensEnabled.value
          : this.noScreensEnabled,
      bedtimeEnabled: data.bedtimeEnabled.present
          ? data.bedtimeEnabled.value
          : this.bedtimeEnabled,
      checkInEnabled: data.checkInEnabled.present
          ? data.checkInEnabled.value
          : this.checkInEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleRow(')
          ..write('id: $id, ')
          ..write('goalMinutes: $goalMinutes, ')
          ..write('bedtimeMinutes: $bedtimeMinutes, ')
          ..write('wakeMinutes: $wakeMinutes, ')
          ..write('windDownLeadMinutes: $windDownLeadMinutes, ')
          ..write('noScreensLeadMinutes: $noScreensLeadMinutes, ')
          ..write('checkInDelayMinutes: $checkInDelayMinutes, ')
          ..write('windDownEnabled: $windDownEnabled, ')
          ..write('noScreensEnabled: $noScreensEnabled, ')
          ..write('bedtimeEnabled: $bedtimeEnabled, ')
          ..write('checkInEnabled: $checkInEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    goalMinutes,
    bedtimeMinutes,
    wakeMinutes,
    windDownLeadMinutes,
    noScreensLeadMinutes,
    checkInDelayMinutes,
    windDownEnabled,
    noScreensEnabled,
    bedtimeEnabled,
    checkInEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleRow &&
          other.id == this.id &&
          other.goalMinutes == this.goalMinutes &&
          other.bedtimeMinutes == this.bedtimeMinutes &&
          other.wakeMinutes == this.wakeMinutes &&
          other.windDownLeadMinutes == this.windDownLeadMinutes &&
          other.noScreensLeadMinutes == this.noScreensLeadMinutes &&
          other.checkInDelayMinutes == this.checkInDelayMinutes &&
          other.windDownEnabled == this.windDownEnabled &&
          other.noScreensEnabled == this.noScreensEnabled &&
          other.bedtimeEnabled == this.bedtimeEnabled &&
          other.checkInEnabled == this.checkInEnabled);
}

class ScheduleRowsCompanion extends UpdateCompanion<ScheduleRow> {
  final Value<int> id;
  final Value<int> goalMinutes;
  final Value<int> bedtimeMinutes;
  final Value<int> wakeMinutes;
  final Value<int> windDownLeadMinutes;
  final Value<int> noScreensLeadMinutes;
  final Value<int> checkInDelayMinutes;
  final Value<bool> windDownEnabled;
  final Value<bool> noScreensEnabled;
  final Value<bool> bedtimeEnabled;
  final Value<bool> checkInEnabled;
  const ScheduleRowsCompanion({
    this.id = const Value.absent(),
    this.goalMinutes = const Value.absent(),
    this.bedtimeMinutes = const Value.absent(),
    this.wakeMinutes = const Value.absent(),
    this.windDownLeadMinutes = const Value.absent(),
    this.noScreensLeadMinutes = const Value.absent(),
    this.checkInDelayMinutes = const Value.absent(),
    this.windDownEnabled = const Value.absent(),
    this.noScreensEnabled = const Value.absent(),
    this.bedtimeEnabled = const Value.absent(),
    this.checkInEnabled = const Value.absent(),
  });
  ScheduleRowsCompanion.insert({
    this.id = const Value.absent(),
    required int goalMinutes,
    required int bedtimeMinutes,
    required int wakeMinutes,
    required int windDownLeadMinutes,
    required int noScreensLeadMinutes,
    required int checkInDelayMinutes,
    required bool windDownEnabled,
    required bool noScreensEnabled,
    required bool bedtimeEnabled,
    required bool checkInEnabled,
  }) : goalMinutes = Value(goalMinutes),
       bedtimeMinutes = Value(bedtimeMinutes),
       wakeMinutes = Value(wakeMinutes),
       windDownLeadMinutes = Value(windDownLeadMinutes),
       noScreensLeadMinutes = Value(noScreensLeadMinutes),
       checkInDelayMinutes = Value(checkInDelayMinutes),
       windDownEnabled = Value(windDownEnabled),
       noScreensEnabled = Value(noScreensEnabled),
       bedtimeEnabled = Value(bedtimeEnabled),
       checkInEnabled = Value(checkInEnabled);
  static Insertable<ScheduleRow> custom({
    Expression<int>? id,
    Expression<int>? goalMinutes,
    Expression<int>? bedtimeMinutes,
    Expression<int>? wakeMinutes,
    Expression<int>? windDownLeadMinutes,
    Expression<int>? noScreensLeadMinutes,
    Expression<int>? checkInDelayMinutes,
    Expression<bool>? windDownEnabled,
    Expression<bool>? noScreensEnabled,
    Expression<bool>? bedtimeEnabled,
    Expression<bool>? checkInEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalMinutes != null) 'goal_minutes': goalMinutes,
      if (bedtimeMinutes != null) 'bedtime_minutes': bedtimeMinutes,
      if (wakeMinutes != null) 'wake_minutes': wakeMinutes,
      if (windDownLeadMinutes != null)
        'wind_down_lead_minutes': windDownLeadMinutes,
      if (noScreensLeadMinutes != null)
        'no_screens_lead_minutes': noScreensLeadMinutes,
      if (checkInDelayMinutes != null)
        'check_in_delay_minutes': checkInDelayMinutes,
      if (windDownEnabled != null) 'wind_down_enabled': windDownEnabled,
      if (noScreensEnabled != null) 'no_screens_enabled': noScreensEnabled,
      if (bedtimeEnabled != null) 'bedtime_enabled': bedtimeEnabled,
      if (checkInEnabled != null) 'check_in_enabled': checkInEnabled,
    });
  }

  ScheduleRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? goalMinutes,
    Value<int>? bedtimeMinutes,
    Value<int>? wakeMinutes,
    Value<int>? windDownLeadMinutes,
    Value<int>? noScreensLeadMinutes,
    Value<int>? checkInDelayMinutes,
    Value<bool>? windDownEnabled,
    Value<bool>? noScreensEnabled,
    Value<bool>? bedtimeEnabled,
    Value<bool>? checkInEnabled,
  }) {
    return ScheduleRowsCompanion(
      id: id ?? this.id,
      goalMinutes: goalMinutes ?? this.goalMinutes,
      bedtimeMinutes: bedtimeMinutes ?? this.bedtimeMinutes,
      wakeMinutes: wakeMinutes ?? this.wakeMinutes,
      windDownLeadMinutes: windDownLeadMinutes ?? this.windDownLeadMinutes,
      noScreensLeadMinutes: noScreensLeadMinutes ?? this.noScreensLeadMinutes,
      checkInDelayMinutes: checkInDelayMinutes ?? this.checkInDelayMinutes,
      windDownEnabled: windDownEnabled ?? this.windDownEnabled,
      noScreensEnabled: noScreensEnabled ?? this.noScreensEnabled,
      bedtimeEnabled: bedtimeEnabled ?? this.bedtimeEnabled,
      checkInEnabled: checkInEnabled ?? this.checkInEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalMinutes.present) {
      map['goal_minutes'] = Variable<int>(goalMinutes.value);
    }
    if (bedtimeMinutes.present) {
      map['bedtime_minutes'] = Variable<int>(bedtimeMinutes.value);
    }
    if (wakeMinutes.present) {
      map['wake_minutes'] = Variable<int>(wakeMinutes.value);
    }
    if (windDownLeadMinutes.present) {
      map['wind_down_lead_minutes'] = Variable<int>(windDownLeadMinutes.value);
    }
    if (noScreensLeadMinutes.present) {
      map['no_screens_lead_minutes'] = Variable<int>(
        noScreensLeadMinutes.value,
      );
    }
    if (checkInDelayMinutes.present) {
      map['check_in_delay_minutes'] = Variable<int>(checkInDelayMinutes.value);
    }
    if (windDownEnabled.present) {
      map['wind_down_enabled'] = Variable<bool>(windDownEnabled.value);
    }
    if (noScreensEnabled.present) {
      map['no_screens_enabled'] = Variable<bool>(noScreensEnabled.value);
    }
    if (bedtimeEnabled.present) {
      map['bedtime_enabled'] = Variable<bool>(bedtimeEnabled.value);
    }
    if (checkInEnabled.present) {
      map['check_in_enabled'] = Variable<bool>(checkInEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleRowsCompanion(')
          ..write('id: $id, ')
          ..write('goalMinutes: $goalMinutes, ')
          ..write('bedtimeMinutes: $bedtimeMinutes, ')
          ..write('wakeMinutes: $wakeMinutes, ')
          ..write('windDownLeadMinutes: $windDownLeadMinutes, ')
          ..write('noScreensLeadMinutes: $noScreensLeadMinutes, ')
          ..write('checkInDelayMinutes: $checkInDelayMinutes, ')
          ..write('windDownEnabled: $windDownEnabled, ')
          ..write('noScreensEnabled: $noScreensEnabled, ')
          ..write('bedtimeEnabled: $bedtimeEnabled, ')
          ..write('checkInEnabled: $checkInEnabled')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $NightRowsTable nightRows = $NightRowsTable(this);
  late final $ScheduleRowsTable scheduleRows = $ScheduleRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [nightRows, scheduleRows];
}

typedef $$NightRowsTableCreateCompanionBuilder = NightRowsCompanion Function({
  required DateTime nightOf,
  Value<DateTime?> asleepAt,
  Value<DateTime?> wokeAt,
  required String source,
  Value<int?> quality,
  Value<String?> note,
  required DateTime recordedAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$NightRowsTableUpdateCompanionBuilder = NightRowsCompanion Function({
  Value<DateTime> nightOf,
  Value<DateTime?> asleepAt,
  Value<DateTime?> wokeAt,
  Value<String> source,
  Value<int?> quality,
  Value<String?> note,
  Value<DateTime> recordedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$NightRowsTableFilterComposer
    extends Composer<_$AppDatabase, $NightRowsTable> {
  $$NightRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get nightOf => $composableBuilder(
    column: $table.nightOf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get asleepAt => $composableBuilder(
    column: $table.asleepAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get wokeAt => $composableBuilder(
    column: $table.wokeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NightRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $NightRowsTable> {
  $$NightRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get nightOf => $composableBuilder(
    column: $table.nightOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get asleepAt => $composableBuilder(
    column: $table.asleepAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get wokeAt => $composableBuilder(
    column: $table.wokeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NightRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NightRowsTable> {
  $$NightRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get nightOf =>
      $composableBuilder(column: $table.nightOf, builder: (column) => column);

  GeneratedColumn<DateTime> get asleepAt =>
      $composableBuilder(column: $table.asleepAt, builder: (column) => column);

  GeneratedColumn<DateTime> get wokeAt =>
      $composableBuilder(column: $table.wokeAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NightRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NightRowsTable,
          NightRow,
          $$NightRowsTableFilterComposer,
          $$NightRowsTableOrderingComposer,
          $$NightRowsTableAnnotationComposer,
          $$NightRowsTableCreateCompanionBuilder,
          $$NightRowsTableUpdateCompanionBuilder,
          (NightRow, BaseReferences<_$AppDatabase, $NightRowsTable, NightRow>),
          NightRow,
          PrefetchHooks Function()
        > {
  $$NightRowsTableTableManager(_$AppDatabase db, $NightRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NightRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NightRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NightRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> nightOf = const Value.absent(),
                Value<DateTime?> asleepAt = const Value.absent(),
                Value<DateTime?> wokeAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int?> quality = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NightRowsCompanion(
                nightOf: nightOf,
                asleepAt: asleepAt,
                wokeAt: wokeAt,
                source: source,
                quality: quality,
                note: note,
                recordedAt: recordedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime nightOf,
                Value<DateTime?> asleepAt = const Value.absent(),
                Value<DateTime?> wokeAt = const Value.absent(),
                required String source,
                Value<int?> quality = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime recordedAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NightRowsCompanion.insert(
                nightOf: nightOf,
                asleepAt: asleepAt,
                wokeAt: wokeAt,
                source: source,
                quality: quality,
                note: note,
                recordedAt: recordedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NightRowsTable, NightRow>(table),
                  BaseReferences<_$AppDatabase, $NightRowsTable, NightRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NightRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NightRowsTable,
      NightRow,
      $$NightRowsTableFilterComposer,
      $$NightRowsTableOrderingComposer,
      $$NightRowsTableAnnotationComposer,
      $$NightRowsTableCreateCompanionBuilder,
      $$NightRowsTableUpdateCompanionBuilder,
      (NightRow, BaseReferences<_$AppDatabase, $NightRowsTable, NightRow>),
      NightRow,
      PrefetchHooks Function()
    >;
typedef $$ScheduleRowsTableCreateCompanionBuilder =
    ScheduleRowsCompanion Function({
      Value<int> id,
      required int goalMinutes,
      required int bedtimeMinutes,
      required int wakeMinutes,
      required int windDownLeadMinutes,
      required int noScreensLeadMinutes,
      required int checkInDelayMinutes,
      required bool windDownEnabled,
      required bool noScreensEnabled,
      required bool bedtimeEnabled,
      required bool checkInEnabled,
    });
typedef $$ScheduleRowsTableUpdateCompanionBuilder =
    ScheduleRowsCompanion Function({
      Value<int> id,
      Value<int> goalMinutes,
      Value<int> bedtimeMinutes,
      Value<int> wakeMinutes,
      Value<int> windDownLeadMinutes,
      Value<int> noScreensLeadMinutes,
      Value<int> checkInDelayMinutes,
      Value<bool> windDownEnabled,
      Value<bool> noScreensEnabled,
      Value<bool> bedtimeEnabled,
      Value<bool> checkInEnabled,
    });

class $$ScheduleRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleRowsTable> {
  $$ScheduleRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalMinutes => $composableBuilder(
    column: $table.goalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bedtimeMinutes => $composableBuilder(
    column: $table.bedtimeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wakeMinutes => $composableBuilder(
    column: $table.wakeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get windDownLeadMinutes => $composableBuilder(
    column: $table.windDownLeadMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noScreensLeadMinutes => $composableBuilder(
    column: $table.noScreensLeadMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkInDelayMinutes => $composableBuilder(
    column: $table.checkInDelayMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get windDownEnabled => $composableBuilder(
    column: $table.windDownEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get noScreensEnabled => $composableBuilder(
    column: $table.noScreensEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bedtimeEnabled => $composableBuilder(
    column: $table.bedtimeEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checkInEnabled => $composableBuilder(
    column: $table.checkInEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScheduleRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleRowsTable> {
  $$ScheduleRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalMinutes => $composableBuilder(
    column: $table.goalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bedtimeMinutes => $composableBuilder(
    column: $table.bedtimeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wakeMinutes => $composableBuilder(
    column: $table.wakeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windDownLeadMinutes => $composableBuilder(
    column: $table.windDownLeadMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noScreensLeadMinutes => $composableBuilder(
    column: $table.noScreensLeadMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkInDelayMinutes => $composableBuilder(
    column: $table.checkInDelayMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get windDownEnabled => $composableBuilder(
    column: $table.windDownEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get noScreensEnabled => $composableBuilder(
    column: $table.noScreensEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bedtimeEnabled => $composableBuilder(
    column: $table.bedtimeEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checkInEnabled => $composableBuilder(
    column: $table.checkInEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScheduleRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleRowsTable> {
  $$ScheduleRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get goalMinutes => $composableBuilder(
    column: $table.goalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bedtimeMinutes => $composableBuilder(
    column: $table.bedtimeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wakeMinutes => $composableBuilder(
    column: $table.wakeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get windDownLeadMinutes => $composableBuilder(
    column: $table.windDownLeadMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get noScreensLeadMinutes => $composableBuilder(
    column: $table.noScreensLeadMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get checkInDelayMinutes => $composableBuilder(
    column: $table.checkInDelayMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get windDownEnabled => $composableBuilder(
    column: $table.windDownEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get noScreensEnabled => $composableBuilder(
    column: $table.noScreensEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get bedtimeEnabled => $composableBuilder(
    column: $table.bedtimeEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get checkInEnabled => $composableBuilder(
    column: $table.checkInEnabled,
    builder: (column) => column,
  );
}

class $$ScheduleRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleRowsTable,
          ScheduleRow,
          $$ScheduleRowsTableFilterComposer,
          $$ScheduleRowsTableOrderingComposer,
          $$ScheduleRowsTableAnnotationComposer,
          $$ScheduleRowsTableCreateCompanionBuilder,
          $$ScheduleRowsTableUpdateCompanionBuilder,
          (
            ScheduleRow,
            BaseReferences<_$AppDatabase, $ScheduleRowsTable, ScheduleRow>,
          ),
          ScheduleRow,
          PrefetchHooks Function()
        > {
  $$ScheduleRowsTableTableManager(_$AppDatabase db, $ScheduleRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScheduleRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> goalMinutes = const Value.absent(),
                Value<int> bedtimeMinutes = const Value.absent(),
                Value<int> wakeMinutes = const Value.absent(),
                Value<int> windDownLeadMinutes = const Value.absent(),
                Value<int> noScreensLeadMinutes = const Value.absent(),
                Value<int> checkInDelayMinutes = const Value.absent(),
                Value<bool> windDownEnabled = const Value.absent(),
                Value<bool> noScreensEnabled = const Value.absent(),
                Value<bool> bedtimeEnabled = const Value.absent(),
                Value<bool> checkInEnabled = const Value.absent(),
              }) => ScheduleRowsCompanion(
                id: id,
                goalMinutes: goalMinutes,
                bedtimeMinutes: bedtimeMinutes,
                wakeMinutes: wakeMinutes,
                windDownLeadMinutes: windDownLeadMinutes,
                noScreensLeadMinutes: noScreensLeadMinutes,
                checkInDelayMinutes: checkInDelayMinutes,
                windDownEnabled: windDownEnabled,
                noScreensEnabled: noScreensEnabled,
                bedtimeEnabled: bedtimeEnabled,
                checkInEnabled: checkInEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int goalMinutes,
                required int bedtimeMinutes,
                required int wakeMinutes,
                required int windDownLeadMinutes,
                required int noScreensLeadMinutes,
                required int checkInDelayMinutes,
                required bool windDownEnabled,
                required bool noScreensEnabled,
                required bool bedtimeEnabled,
                required bool checkInEnabled,
              }) => ScheduleRowsCompanion.insert(
                id: id,
                goalMinutes: goalMinutes,
                bedtimeMinutes: bedtimeMinutes,
                wakeMinutes: wakeMinutes,
                windDownLeadMinutes: windDownLeadMinutes,
                noScreensLeadMinutes: noScreensLeadMinutes,
                checkInDelayMinutes: checkInDelayMinutes,
                windDownEnabled: windDownEnabled,
                noScreensEnabled: noScreensEnabled,
                bedtimeEnabled: bedtimeEnabled,
                checkInEnabled: checkInEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScheduleRowsTable, ScheduleRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ScheduleRowsTable,
                    ScheduleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScheduleRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleRowsTable,
      ScheduleRow,
      $$ScheduleRowsTableFilterComposer,
      $$ScheduleRowsTableOrderingComposer,
      $$ScheduleRowsTableAnnotationComposer,
      $$ScheduleRowsTableCreateCompanionBuilder,
      $$ScheduleRowsTableUpdateCompanionBuilder,
      (
        ScheduleRow,
        BaseReferences<_$AppDatabase, $ScheduleRowsTable, ScheduleRow>,
      ),
      ScheduleRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$NightRowsTableTableManager get nightRows =>
      $$NightRowsTableTableManager(_db, _db.nightRows);
  $$ScheduleRowsTableTableManager get scheduleRows =>
      $$ScheduleRowsTableTableManager(_db, _db.scheduleRows);
}
