// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalCalendarsTable extends LocalCalendars
    with TableInfo<$LocalCalendarsTable, LocalCalendarRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCalendarsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nativeCalendarIdMeta = const VerificationMeta(
    'nativeCalendarId',
  );
  @override
  late final GeneratedColumn<String> nativeCalendarId = GeneratedColumn<String>(
    'native_calendar_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountNameMeta = const VerificationMeta(
    'accountName',
  );
  @override
  late final GeneratedColumn<String> accountName = GeneratedColumn<String>(
    'account_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isVisibleMeta = const VerificationMeta(
    'isVisible',
  );
  @override
  late final GeneratedColumn<bool> isVisible = GeneratedColumn<bool>(
    'is_visible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_visible" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isReadOnlyMeta = const VerificationMeta(
    'isReadOnly',
  );
  @override
  late final GeneratedColumn<bool> isReadOnly = GeneratedColumn<bool>(
    'is_read_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    colorHex,
    sourceType,
    nativeCalendarId,
    accountName,
    isVisible,
    isDefault,
    isReadOnly,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_calendars';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalCalendarRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('native_calendar_id')) {
      context.handle(
        _nativeCalendarIdMeta,
        nativeCalendarId.isAcceptableOrUnknown(
          data['native_calendar_id']!,
          _nativeCalendarIdMeta,
        ),
      );
    }
    if (data.containsKey('account_name')) {
      context.handle(
        _accountNameMeta,
        accountName.isAcceptableOrUnknown(
          data['account_name']!,
          _accountNameMeta,
        ),
      );
    }
    if (data.containsKey('is_visible')) {
      context.handle(
        _isVisibleMeta,
        isVisible.isAcceptableOrUnknown(data['is_visible']!, _isVisibleMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('is_read_only')) {
      context.handle(
        _isReadOnlyMeta,
        isReadOnly.isAcceptableOrUnknown(
          data['is_read_only']!,
          _isReadOnlyMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCalendarRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCalendarRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      nativeCalendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_calendar_id'],
      ),
      accountName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_name'],
      ),
      isVisible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_visible'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      isReadOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read_only'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LocalCalendarsTable createAlias(String alias) {
    return $LocalCalendarsTable(attachedDatabase, alias);
  }
}

class LocalCalendarRow extends DataClass
    implements Insertable<LocalCalendarRow> {
  /// UUID for a local calendar or `native:<nativeCalendarId>`.
  final String id;

  /// Display name (default seeded calendar: `Mon agenda`).
  final String name;

  /// ARGB color integer (e.g. `0xFF2F7CF6`).
  final int colorHex;

  /// Calendar source type: `local` or `native`.
  final String sourceType;

  /// Native OS calendar identifier when [sourceType] is `native`.
  final String? nativeCalendarId;

  /// Native account name (e.g. `user@gmail.com`) when [sourceType] is `native`.
  final String? accountName;

  /// Whether events from this calendar are visible in calendar views.
  final bool isVisible;

  /// Whether this calendar is selected by default when creating events.
  final bool isDefault;

  /// Whether this calendar is read-only (e.g. subscribed native calendars).
  final bool isReadOnly;

  /// Creation timestamp in epoch milliseconds UTC.
  final int createdAt;
  const LocalCalendarRow({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.sourceType,
    this.nativeCalendarId,
    this.accountName,
    required this.isVisible,
    required this.isDefault,
    required this.isReadOnly,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<int>(colorHex);
    map['source_type'] = Variable<String>(sourceType);
    if (!nullToAbsent || nativeCalendarId != null) {
      map['native_calendar_id'] = Variable<String>(nativeCalendarId);
    }
    if (!nullToAbsent || accountName != null) {
      map['account_name'] = Variable<String>(accountName);
    }
    map['is_visible'] = Variable<bool>(isVisible);
    map['is_default'] = Variable<bool>(isDefault);
    map['is_read_only'] = Variable<bool>(isReadOnly);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  LocalCalendarsCompanion toCompanion(bool nullToAbsent) {
    return LocalCalendarsCompanion(
      id: Value(id),
      name: Value(name),
      colorHex: Value(colorHex),
      sourceType: Value(sourceType),
      nativeCalendarId: nativeCalendarId == null && nullToAbsent
          ? const Value.absent()
          : Value(nativeCalendarId),
      accountName: accountName == null && nullToAbsent
          ? const Value.absent()
          : Value(accountName),
      isVisible: Value(isVisible),
      isDefault: Value(isDefault),
      isReadOnly: Value(isReadOnly),
      createdAt: Value(createdAt),
    );
  }

  factory LocalCalendarRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCalendarRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      nativeCalendarId: serializer.fromJson<String?>(json['nativeCalendarId']),
      accountName: serializer.fromJson<String?>(json['accountName']),
      isVisible: serializer.fromJson<bool>(json['isVisible']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      isReadOnly: serializer.fromJson<bool>(json['isReadOnly']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<int>(colorHex),
      'sourceType': serializer.toJson<String>(sourceType),
      'nativeCalendarId': serializer.toJson<String?>(nativeCalendarId),
      'accountName': serializer.toJson<String?>(accountName),
      'isVisible': serializer.toJson<bool>(isVisible),
      'isDefault': serializer.toJson<bool>(isDefault),
      'isReadOnly': serializer.toJson<bool>(isReadOnly),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  LocalCalendarRow copyWith({
    String? id,
    String? name,
    int? colorHex,
    String? sourceType,
    Value<String?> nativeCalendarId = const Value.absent(),
    Value<String?> accountName = const Value.absent(),
    bool? isVisible,
    bool? isDefault,
    bool? isReadOnly,
    int? createdAt,
  }) => LocalCalendarRow(
    id: id ?? this.id,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    sourceType: sourceType ?? this.sourceType,
    nativeCalendarId: nativeCalendarId.present
        ? nativeCalendarId.value
        : this.nativeCalendarId,
    accountName: accountName.present ? accountName.value : this.accountName,
    isVisible: isVisible ?? this.isVisible,
    isDefault: isDefault ?? this.isDefault,
    isReadOnly: isReadOnly ?? this.isReadOnly,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalCalendarRow copyWithCompanion(LocalCalendarsCompanion data) {
    return LocalCalendarRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      nativeCalendarId: data.nativeCalendarId.present
          ? data.nativeCalendarId.value
          : this.nativeCalendarId,
      accountName: data.accountName.present
          ? data.accountName.value
          : this.accountName,
      isVisible: data.isVisible.present ? data.isVisible.value : this.isVisible,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      isReadOnly: data.isReadOnly.present
          ? data.isReadOnly.value
          : this.isReadOnly,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCalendarRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('sourceType: $sourceType, ')
          ..write('nativeCalendarId: $nativeCalendarId, ')
          ..write('accountName: $accountName, ')
          ..write('isVisible: $isVisible, ')
          ..write('isDefault: $isDefault, ')
          ..write('isReadOnly: $isReadOnly, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    colorHex,
    sourceType,
    nativeCalendarId,
    accountName,
    isVisible,
    isDefault,
    isReadOnly,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCalendarRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.sourceType == this.sourceType &&
          other.nativeCalendarId == this.nativeCalendarId &&
          other.accountName == this.accountName &&
          other.isVisible == this.isVisible &&
          other.isDefault == this.isDefault &&
          other.isReadOnly == this.isReadOnly &&
          other.createdAt == this.createdAt);
}

class LocalCalendarsCompanion extends UpdateCompanion<LocalCalendarRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> colorHex;
  final Value<String> sourceType;
  final Value<String?> nativeCalendarId;
  final Value<String?> accountName;
  final Value<bool> isVisible;
  final Value<bool> isDefault;
  final Value<bool> isReadOnly;
  final Value<int> createdAt;
  final Value<int> rowid;
  const LocalCalendarsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.nativeCalendarId = const Value.absent(),
    this.accountName = const Value.absent(),
    this.isVisible = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isReadOnly = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCalendarsCompanion.insert({
    required String id,
    required String name,
    required int colorHex,
    required String sourceType,
    this.nativeCalendarId = const Value.absent(),
    this.accountName = const Value.absent(),
    this.isVisible = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isReadOnly = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       colorHex = Value(colorHex),
       sourceType = Value(sourceType),
       createdAt = Value(createdAt);
  static Insertable<LocalCalendarRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? colorHex,
    Expression<String>? sourceType,
    Expression<String>? nativeCalendarId,
    Expression<String>? accountName,
    Expression<bool>? isVisible,
    Expression<bool>? isDefault,
    Expression<bool>? isReadOnly,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (sourceType != null) 'source_type': sourceType,
      if (nativeCalendarId != null) 'native_calendar_id': nativeCalendarId,
      if (accountName != null) 'account_name': accountName,
      if (isVisible != null) 'is_visible': isVisible,
      if (isDefault != null) 'is_default': isDefault,
      if (isReadOnly != null) 'is_read_only': isReadOnly,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCalendarsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? colorHex,
    Value<String>? sourceType,
    Value<String?>? nativeCalendarId,
    Value<String?>? accountName,
    Value<bool>? isVisible,
    Value<bool>? isDefault,
    Value<bool>? isReadOnly,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return LocalCalendarsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      sourceType: sourceType ?? this.sourceType,
      nativeCalendarId: nativeCalendarId ?? this.nativeCalendarId,
      accountName: accountName ?? this.accountName,
      isVisible: isVisible ?? this.isVisible,
      isDefault: isDefault ?? this.isDefault,
      isReadOnly: isReadOnly ?? this.isReadOnly,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (nativeCalendarId.present) {
      map['native_calendar_id'] = Variable<String>(nativeCalendarId.value);
    }
    if (accountName.present) {
      map['account_name'] = Variable<String>(accountName.value);
    }
    if (isVisible.present) {
      map['is_visible'] = Variable<bool>(isVisible.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (isReadOnly.present) {
      map['is_read_only'] = Variable<bool>(isReadOnly.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCalendarsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('sourceType: $sourceType, ')
          ..write('nativeCalendarId: $nativeCalendarId, ')
          ..write('accountName: $accountName, ')
          ..write('isVisible: $isVisible, ')
          ..write('isDefault: $isDefault, ')
          ..write('isReadOnly: $isReadOnly, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calendarIdMeta = const VerificationMeta(
    'calendarId',
  );
  @override
  late final GeneratedColumn<String> calendarId = GeneratedColumn<String>(
    'calendar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_calendars (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nativeEventIdMeta = const VerificationMeta(
    'nativeEventId',
  );
  @override
  late final GeneratedColumn<String> nativeEventId = GeneratedColumn<String>(
    'native_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('defaultEvent'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAllDayMeta = const VerificationMeta(
    'isAllDay',
  );
  @override
  late final GeneratedColumn<bool> isAllDay = GeneratedColumn<bool>(
    'is_all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_all_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<int> startAt = GeneratedColumn<int>(
    'start_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<int> endAt = GeneratedColumn<int>(
    'end_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rruleMeta = const VerificationMeta('rrule');
  @override
  late final GeneratedColumn<String> rrule = GeneratedColumn<String>(
    'rrule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exdatesJsonMeta = const VerificationMeta(
    'exdatesJson',
  );
  @override
  late final GeneratedColumn<String> exdatesJson = GeneratedColumn<String>(
    'exdates_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('medium'),
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attendeesJsonMeta = const VerificationMeta(
    'attendeesJson',
  );
  @override
  late final GeneratedColumn<String> attendeesJson = GeneratedColumn<String>(
    'attendees_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isIgnoredMeta = const VerificationMeta(
    'isIgnored',
  );
  @override
  late final GeneratedColumn<bool> isIgnored = GeneratedColumn<bool>(
    'is_ignored',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_ignored" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    calendarId,
    nativeEventId,
    eventType,
    title,
    emoji,
    description,
    location,
    isAllDay,
    startAt,
    endAt,
    timezoneId,
    rrule,
    exdatesJson,
    priority,
    imagePath,
    attendeesJson,
    isIgnored,
    isDeleted,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('calendar_id')) {
      context.handle(
        _calendarIdMeta,
        calendarId.isAcceptableOrUnknown(data['calendar_id']!, _calendarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_calendarIdMeta);
    }
    if (data.containsKey('native_event_id')) {
      context.handle(
        _nativeEventIdMeta,
        nativeEventId.isAcceptableOrUnknown(
          data['native_event_id']!,
          _nativeEventIdMeta,
        ),
      );
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('is_all_day')) {
      context.handle(
        _isAllDayMeta,
        isAllDay.isAcceptableOrUnknown(data['is_all_day']!, _isAllDayMeta),
      );
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMeta);
    }
    if (data.containsKey('end_at')) {
      context.handle(
        _endAtMeta,
        endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtMeta);
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneIdMeta);
    }
    if (data.containsKey('rrule')) {
      context.handle(
        _rruleMeta,
        rrule.isAcceptableOrUnknown(data['rrule']!, _rruleMeta),
      );
    }
    if (data.containsKey('exdates_json')) {
      context.handle(
        _exdatesJsonMeta,
        exdatesJson.isAcceptableOrUnknown(
          data['exdates_json']!,
          _exdatesJsonMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('attendees_json')) {
      context.handle(
        _attendeesJsonMeta,
        attendeesJson.isAcceptableOrUnknown(
          data['attendees_json']!,
          _attendeesJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_ignored')) {
      context.handle(
        _isIgnoredMeta,
        isIgnored.isAcceptableOrUnknown(data['is_ignored']!, _isIgnoredMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      calendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_id'],
      )!,
      nativeEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_event_id'],
      ),
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      isAllDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_all_day'],
      )!,
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_at'],
      )!,
      endAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_at'],
      )!,
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      )!,
      rrule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rrule'],
      ),
      exdatesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exdates_json'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      attendeesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attendees_json'],
      ),
      isIgnored: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_ignored'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class EventRow extends DataClass implements Insertable<EventRow> {
  /// Local UUID v4 identifier.
  final String id;

  /// Parent calendar reference.
  final String calendarId;

  /// Native OS event identifier when synchronized from a native calendar.
  final String? nativeEventId;

  /// Event category: `defaultEvent`, `birthday`, or `importantDay`.
  final String eventType;

  /// Event title.
  final String title;

  /// Optional emoji/icon chosen in the title field.
  final String? emoji;

  /// Optional free-form description.
  final String? description;

  /// Optional event location / address.
  final String? location;

  /// Whether this event spans the entire day.
  final bool isAllDay;

  /// Start timestamp in epoch milliseconds UTC.
  final int startAt;

  /// End timestamp in epoch milliseconds UTC.
  final int endAt;

  /// IANA timezone identifier (e.g. `Europe/Paris`).
  final String timezoneId;

  /// Optional RFC 5545 recurrence rule (e.g. `FREQ=YEARLY;INTERVAL=1`).
  final String? rrule;

  /// Optional JSON array of excluded occurrence dates (`YYYY-MM-DD`).
  final String? exdatesJson;

  /// Priority level: `low`, `medium`, or `high`.
  final String priority;

  /// Optional relative path to an attached image in app storage.
  final String? imagePath;

  /// Optional JSON array of attendees `[{name, email, status}]`.
  final String? attendeesJson;

  /// Whether the event is declined/ignored.
  final bool isIgnored;

  /// Soft-delete flag used during sync reconciliation.
  final bool isDeleted;

  /// Last update timestamp in epoch milliseconds UTC.
  final int updatedAt;
  const EventRow({
    required this.id,
    required this.calendarId,
    this.nativeEventId,
    required this.eventType,
    required this.title,
    this.emoji,
    this.description,
    this.location,
    required this.isAllDay,
    required this.startAt,
    required this.endAt,
    required this.timezoneId,
    this.rrule,
    this.exdatesJson,
    required this.priority,
    this.imagePath,
    this.attendeesJson,
    required this.isIgnored,
    required this.isDeleted,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['calendar_id'] = Variable<String>(calendarId);
    if (!nullToAbsent || nativeEventId != null) {
      map['native_event_id'] = Variable<String>(nativeEventId);
    }
    map['event_type'] = Variable<String>(eventType);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || emoji != null) {
      map['emoji'] = Variable<String>(emoji);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    map['is_all_day'] = Variable<bool>(isAllDay);
    map['start_at'] = Variable<int>(startAt);
    map['end_at'] = Variable<int>(endAt);
    map['timezone_id'] = Variable<String>(timezoneId);
    if (!nullToAbsent || rrule != null) {
      map['rrule'] = Variable<String>(rrule);
    }
    if (!nullToAbsent || exdatesJson != null) {
      map['exdates_json'] = Variable<String>(exdatesJson);
    }
    map['priority'] = Variable<String>(priority);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || attendeesJson != null) {
      map['attendees_json'] = Variable<String>(attendeesJson);
    }
    map['is_ignored'] = Variable<bool>(isIgnored);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      calendarId: Value(calendarId),
      nativeEventId: nativeEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(nativeEventId),
      eventType: Value(eventType),
      title: Value(title),
      emoji: emoji == null && nullToAbsent
          ? const Value.absent()
          : Value(emoji),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      isAllDay: Value(isAllDay),
      startAt: Value(startAt),
      endAt: Value(endAt),
      timezoneId: Value(timezoneId),
      rrule: rrule == null && nullToAbsent
          ? const Value.absent()
          : Value(rrule),
      exdatesJson: exdatesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(exdatesJson),
      priority: Value(priority),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      attendeesJson: attendeesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(attendeesJson),
      isIgnored: Value(isIgnored),
      isDeleted: Value(isDeleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      id: serializer.fromJson<String>(json['id']),
      calendarId: serializer.fromJson<String>(json['calendarId']),
      nativeEventId: serializer.fromJson<String?>(json['nativeEventId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      title: serializer.fromJson<String>(json['title']),
      emoji: serializer.fromJson<String?>(json['emoji']),
      description: serializer.fromJson<String?>(json['description']),
      location: serializer.fromJson<String?>(json['location']),
      isAllDay: serializer.fromJson<bool>(json['isAllDay']),
      startAt: serializer.fromJson<int>(json['startAt']),
      endAt: serializer.fromJson<int>(json['endAt']),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
      rrule: serializer.fromJson<String?>(json['rrule']),
      exdatesJson: serializer.fromJson<String?>(json['exdatesJson']),
      priority: serializer.fromJson<String>(json['priority']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      attendeesJson: serializer.fromJson<String?>(json['attendeesJson']),
      isIgnored: serializer.fromJson<bool>(json['isIgnored']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'calendarId': serializer.toJson<String>(calendarId),
      'nativeEventId': serializer.toJson<String?>(nativeEventId),
      'eventType': serializer.toJson<String>(eventType),
      'title': serializer.toJson<String>(title),
      'emoji': serializer.toJson<String?>(emoji),
      'description': serializer.toJson<String?>(description),
      'location': serializer.toJson<String?>(location),
      'isAllDay': serializer.toJson<bool>(isAllDay),
      'startAt': serializer.toJson<int>(startAt),
      'endAt': serializer.toJson<int>(endAt),
      'timezoneId': serializer.toJson<String>(timezoneId),
      'rrule': serializer.toJson<String?>(rrule),
      'exdatesJson': serializer.toJson<String?>(exdatesJson),
      'priority': serializer.toJson<String>(priority),
      'imagePath': serializer.toJson<String?>(imagePath),
      'attendeesJson': serializer.toJson<String?>(attendeesJson),
      'isIgnored': serializer.toJson<bool>(isIgnored),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  EventRow copyWith({
    String? id,
    String? calendarId,
    Value<String?> nativeEventId = const Value.absent(),
    String? eventType,
    String? title,
    Value<String?> emoji = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> location = const Value.absent(),
    bool? isAllDay,
    int? startAt,
    int? endAt,
    String? timezoneId,
    Value<String?> rrule = const Value.absent(),
    Value<String?> exdatesJson = const Value.absent(),
    String? priority,
    Value<String?> imagePath = const Value.absent(),
    Value<String?> attendeesJson = const Value.absent(),
    bool? isIgnored,
    bool? isDeleted,
    int? updatedAt,
  }) => EventRow(
    id: id ?? this.id,
    calendarId: calendarId ?? this.calendarId,
    nativeEventId: nativeEventId.present
        ? nativeEventId.value
        : this.nativeEventId,
    eventType: eventType ?? this.eventType,
    title: title ?? this.title,
    emoji: emoji.present ? emoji.value : this.emoji,
    description: description.present ? description.value : this.description,
    location: location.present ? location.value : this.location,
    isAllDay: isAllDay ?? this.isAllDay,
    startAt: startAt ?? this.startAt,
    endAt: endAt ?? this.endAt,
    timezoneId: timezoneId ?? this.timezoneId,
    rrule: rrule.present ? rrule.value : this.rrule,
    exdatesJson: exdatesJson.present ? exdatesJson.value : this.exdatesJson,
    priority: priority ?? this.priority,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    attendeesJson: attendeesJson.present
        ? attendeesJson.value
        : this.attendeesJson,
    isIgnored: isIgnored ?? this.isIgnored,
    isDeleted: isDeleted ?? this.isDeleted,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EventRow copyWithCompanion(EventsCompanion data) {
    return EventRow(
      id: data.id.present ? data.id.value : this.id,
      calendarId: data.calendarId.present
          ? data.calendarId.value
          : this.calendarId,
      nativeEventId: data.nativeEventId.present
          ? data.nativeEventId.value
          : this.nativeEventId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      title: data.title.present ? data.title.value : this.title,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      description: data.description.present
          ? data.description.value
          : this.description,
      location: data.location.present ? data.location.value : this.location,
      isAllDay: data.isAllDay.present ? data.isAllDay.value : this.isAllDay,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
      rrule: data.rrule.present ? data.rrule.value : this.rrule,
      exdatesJson: data.exdatesJson.present
          ? data.exdatesJson.value
          : this.exdatesJson,
      priority: data.priority.present ? data.priority.value : this.priority,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      attendeesJson: data.attendeesJson.present
          ? data.attendeesJson.value
          : this.attendeesJson,
      isIgnored: data.isIgnored.present ? data.isIgnored.value : this.isIgnored,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('id: $id, ')
          ..write('calendarId: $calendarId, ')
          ..write('nativeEventId: $nativeEventId, ')
          ..write('eventType: $eventType, ')
          ..write('title: $title, ')
          ..write('emoji: $emoji, ')
          ..write('description: $description, ')
          ..write('location: $location, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('rrule: $rrule, ')
          ..write('exdatesJson: $exdatesJson, ')
          ..write('priority: $priority, ')
          ..write('imagePath: $imagePath, ')
          ..write('attendeesJson: $attendeesJson, ')
          ..write('isIgnored: $isIgnored, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    calendarId,
    nativeEventId,
    eventType,
    title,
    emoji,
    description,
    location,
    isAllDay,
    startAt,
    endAt,
    timezoneId,
    rrule,
    exdatesJson,
    priority,
    imagePath,
    attendeesJson,
    isIgnored,
    isDeleted,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.id == this.id &&
          other.calendarId == this.calendarId &&
          other.nativeEventId == this.nativeEventId &&
          other.eventType == this.eventType &&
          other.title == this.title &&
          other.emoji == this.emoji &&
          other.description == this.description &&
          other.location == this.location &&
          other.isAllDay == this.isAllDay &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.timezoneId == this.timezoneId &&
          other.rrule == this.rrule &&
          other.exdatesJson == this.exdatesJson &&
          other.priority == this.priority &&
          other.imagePath == this.imagePath &&
          other.attendeesJson == this.attendeesJson &&
          other.isIgnored == this.isIgnored &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class EventsCompanion extends UpdateCompanion<EventRow> {
  final Value<String> id;
  final Value<String> calendarId;
  final Value<String?> nativeEventId;
  final Value<String> eventType;
  final Value<String> title;
  final Value<String?> emoji;
  final Value<String?> description;
  final Value<String?> location;
  final Value<bool> isAllDay;
  final Value<int> startAt;
  final Value<int> endAt;
  final Value<String> timezoneId;
  final Value<String?> rrule;
  final Value<String?> exdatesJson;
  final Value<String> priority;
  final Value<String?> imagePath;
  final Value<String?> attendeesJson;
  final Value<bool> isIgnored;
  final Value<bool> isDeleted;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.calendarId = const Value.absent(),
    this.nativeEventId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.title = const Value.absent(),
    this.emoji = const Value.absent(),
    this.description = const Value.absent(),
    this.location = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.rrule = const Value.absent(),
    this.exdatesJson = const Value.absent(),
    this.priority = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.attendeesJson = const Value.absent(),
    this.isIgnored = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required String id,
    required String calendarId,
    this.nativeEventId = const Value.absent(),
    this.eventType = const Value.absent(),
    required String title,
    this.emoji = const Value.absent(),
    this.description = const Value.absent(),
    this.location = const Value.absent(),
    this.isAllDay = const Value.absent(),
    required int startAt,
    required int endAt,
    required String timezoneId,
    this.rrule = const Value.absent(),
    this.exdatesJson = const Value.absent(),
    this.priority = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.attendeesJson = const Value.absent(),
    this.isIgnored = const Value.absent(),
    this.isDeleted = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       calendarId = Value(calendarId),
       title = Value(title),
       startAt = Value(startAt),
       endAt = Value(endAt),
       timezoneId = Value(timezoneId),
       updatedAt = Value(updatedAt);
  static Insertable<EventRow> custom({
    Expression<String>? id,
    Expression<String>? calendarId,
    Expression<String>? nativeEventId,
    Expression<String>? eventType,
    Expression<String>? title,
    Expression<String>? emoji,
    Expression<String>? description,
    Expression<String>? location,
    Expression<bool>? isAllDay,
    Expression<int>? startAt,
    Expression<int>? endAt,
    Expression<String>? timezoneId,
    Expression<String>? rrule,
    Expression<String>? exdatesJson,
    Expression<String>? priority,
    Expression<String>? imagePath,
    Expression<String>? attendeesJson,
    Expression<bool>? isIgnored,
    Expression<bool>? isDeleted,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (calendarId != null) 'calendar_id': calendarId,
      if (nativeEventId != null) 'native_event_id': nativeEventId,
      if (eventType != null) 'event_type': eventType,
      if (title != null) 'title': title,
      if (emoji != null) 'emoji': emoji,
      if (description != null) 'description': description,
      if (location != null) 'location': location,
      if (isAllDay != null) 'is_all_day': isAllDay,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (rrule != null) 'rrule': rrule,
      if (exdatesJson != null) 'exdates_json': exdatesJson,
      if (priority != null) 'priority': priority,
      if (imagePath != null) 'image_path': imagePath,
      if (attendeesJson != null) 'attendees_json': attendeesJson,
      if (isIgnored != null) 'is_ignored': isIgnored,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith({
    Value<String>? id,
    Value<String>? calendarId,
    Value<String?>? nativeEventId,
    Value<String>? eventType,
    Value<String>? title,
    Value<String?>? emoji,
    Value<String?>? description,
    Value<String?>? location,
    Value<bool>? isAllDay,
    Value<int>? startAt,
    Value<int>? endAt,
    Value<String>? timezoneId,
    Value<String?>? rrule,
    Value<String?>? exdatesJson,
    Value<String>? priority,
    Value<String?>? imagePath,
    Value<String?>? attendeesJson,
    Value<bool>? isIgnored,
    Value<bool>? isDeleted,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      calendarId: calendarId ?? this.calendarId,
      nativeEventId: nativeEventId ?? this.nativeEventId,
      eventType: eventType ?? this.eventType,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      description: description ?? this.description,
      location: location ?? this.location,
      isAllDay: isAllDay ?? this.isAllDay,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      timezoneId: timezoneId ?? this.timezoneId,
      rrule: rrule ?? this.rrule,
      exdatesJson: exdatesJson ?? this.exdatesJson,
      priority: priority ?? this.priority,
      imagePath: imagePath ?? this.imagePath,
      attendeesJson: attendeesJson ?? this.attendeesJson,
      isIgnored: isIgnored ?? this.isIgnored,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (calendarId.present) {
      map['calendar_id'] = Variable<String>(calendarId.value);
    }
    if (nativeEventId.present) {
      map['native_event_id'] = Variable<String>(nativeEventId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (isAllDay.present) {
      map['is_all_day'] = Variable<bool>(isAllDay.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<int>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<int>(endAt.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (rrule.present) {
      map['rrule'] = Variable<String>(rrule.value);
    }
    if (exdatesJson.present) {
      map['exdates_json'] = Variable<String>(exdatesJson.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (attendeesJson.present) {
      map['attendees_json'] = Variable<String>(attendeesJson.value);
    }
    if (isIgnored.present) {
      map['is_ignored'] = Variable<bool>(isIgnored.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('calendarId: $calendarId, ')
          ..write('nativeEventId: $nativeEventId, ')
          ..write('eventType: $eventType, ')
          ..write('title: $title, ')
          ..write('emoji: $emoji, ')
          ..write('description: $description, ')
          ..write('location: $location, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('rrule: $rrule, ')
          ..write('exdatesJson: $exdatesJson, ')
          ..write('priority: $priority, ')
          ..write('imagePath: $imagePath, ')
          ..write('attendeesJson: $attendeesJson, ')
          ..write('isIgnored: $isIgnored, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventExtensionsTable extends EventExtensions
    with TableInfo<$EventExtensionsTable, EventExtensionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventExtensionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nativeKeyMeta = const VerificationMeta(
    'nativeKey',
  );
  @override
  late final GeneratedColumn<String> nativeKey = GeneratedColumn<String>(
    'native_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('defaultEvent'),
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('medium'),
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    nativeKey,
    eventType,
    emoji,
    priority,
    imagePath,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_extensions';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventExtensionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('native_key')) {
      context.handle(
        _nativeKeyMeta,
        nativeKey.isAcceptableOrUnknown(data['native_key']!, _nativeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nativeKeyMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {nativeKey};
  @override
  EventExtensionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventExtensionRow(
      nativeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_key'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EventExtensionsTable createAlias(String alias) {
    return $EventExtensionsTable(attachedDatabase, alias);
  }
}

class EventExtensionRow extends DataClass
    implements Insertable<EventExtensionRow> {
  /// Composite key `<nativeCalendarId>::<nativeEventId>`.
  final String nativeKey;

  /// Event category: `defaultEvent`, `birthday`, or `importantDay`.
  final String eventType;

  /// Optional emoji/icon.
  final String? emoji;

  /// Priority level: `low`, `medium`, or `high`.
  final String priority;

  /// Optional relative path to a locally attached image.
  final String? imagePath;

  /// Last update timestamp in epoch milliseconds UTC.
  final int updatedAt;
  const EventExtensionRow({
    required this.nativeKey,
    required this.eventType,
    this.emoji,
    required this.priority,
    this.imagePath,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['native_key'] = Variable<String>(nativeKey);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || emoji != null) {
      map['emoji'] = Variable<String>(emoji);
    }
    map['priority'] = Variable<String>(priority);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  EventExtensionsCompanion toCompanion(bool nullToAbsent) {
    return EventExtensionsCompanion(
      nativeKey: Value(nativeKey),
      eventType: Value(eventType),
      emoji: emoji == null && nullToAbsent
          ? const Value.absent()
          : Value(emoji),
      priority: Value(priority),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      updatedAt: Value(updatedAt),
    );
  }

  factory EventExtensionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventExtensionRow(
      nativeKey: serializer.fromJson<String>(json['nativeKey']),
      eventType: serializer.fromJson<String>(json['eventType']),
      emoji: serializer.fromJson<String?>(json['emoji']),
      priority: serializer.fromJson<String>(json['priority']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nativeKey': serializer.toJson<String>(nativeKey),
      'eventType': serializer.toJson<String>(eventType),
      'emoji': serializer.toJson<String?>(emoji),
      'priority': serializer.toJson<String>(priority),
      'imagePath': serializer.toJson<String?>(imagePath),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  EventExtensionRow copyWith({
    String? nativeKey,
    String? eventType,
    Value<String?> emoji = const Value.absent(),
    String? priority,
    Value<String?> imagePath = const Value.absent(),
    int? updatedAt,
  }) => EventExtensionRow(
    nativeKey: nativeKey ?? this.nativeKey,
    eventType: eventType ?? this.eventType,
    emoji: emoji.present ? emoji.value : this.emoji,
    priority: priority ?? this.priority,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EventExtensionRow copyWithCompanion(EventExtensionsCompanion data) {
    return EventExtensionRow(
      nativeKey: data.nativeKey.present ? data.nativeKey.value : this.nativeKey,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      priority: data.priority.present ? data.priority.value : this.priority,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventExtensionRow(')
          ..write('nativeKey: $nativeKey, ')
          ..write('eventType: $eventType, ')
          ..write('emoji: $emoji, ')
          ..write('priority: $priority, ')
          ..write('imagePath: $imagePath, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(nativeKey, eventType, emoji, priority, imagePath, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventExtensionRow &&
          other.nativeKey == this.nativeKey &&
          other.eventType == this.eventType &&
          other.emoji == this.emoji &&
          other.priority == this.priority &&
          other.imagePath == this.imagePath &&
          other.updatedAt == this.updatedAt);
}

class EventExtensionsCompanion extends UpdateCompanion<EventExtensionRow> {
  final Value<String> nativeKey;
  final Value<String> eventType;
  final Value<String?> emoji;
  final Value<String> priority;
  final Value<String?> imagePath;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const EventExtensionsCompanion({
    this.nativeKey = const Value.absent(),
    this.eventType = const Value.absent(),
    this.emoji = const Value.absent(),
    this.priority = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventExtensionsCompanion.insert({
    required String nativeKey,
    this.eventType = const Value.absent(),
    this.emoji = const Value.absent(),
    this.priority = const Value.absent(),
    this.imagePath = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : nativeKey = Value(nativeKey),
       updatedAt = Value(updatedAt);
  static Insertable<EventExtensionRow> custom({
    Expression<String>? nativeKey,
    Expression<String>? eventType,
    Expression<String>? emoji,
    Expression<String>? priority,
    Expression<String>? imagePath,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nativeKey != null) 'native_key': nativeKey,
      if (eventType != null) 'event_type': eventType,
      if (emoji != null) 'emoji': emoji,
      if (priority != null) 'priority': priority,
      if (imagePath != null) 'image_path': imagePath,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventExtensionsCompanion copyWith({
    Value<String>? nativeKey,
    Value<String>? eventType,
    Value<String?>? emoji,
    Value<String>? priority,
    Value<String?>? imagePath,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return EventExtensionsCompanion(
      nativeKey: nativeKey ?? this.nativeKey,
      eventType: eventType ?? this.eventType,
      emoji: emoji ?? this.emoji,
      priority: priority ?? this.priority,
      imagePath: imagePath ?? this.imagePath,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nativeKey.present) {
      map['native_key'] = Variable<String>(nativeKey.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventExtensionsCompanion(')
          ..write('nativeKey: $nativeKey, ')
          ..write('eventType: $eventType, ')
          ..write('emoji: $emoji, ')
          ..write('priority: $priority, ')
          ..write('imagePath: $imagePath, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES events (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _minutesBeforeMeta = const VerificationMeta(
    'minutesBefore',
  );
  @override
  late final GeneratedColumn<int> minutesBefore = GeneratedColumn<int>(
    'minutes_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventId,
    minutesBefore,
    notificationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('minutes_before')) {
      context.handle(
        _minutesBeforeMeta,
        minutesBefore.isAcceptableOrUnknown(
          data['minutes_before']!,
          _minutesBeforeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minutesBeforeMeta);
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      minutesBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes_before'],
      )!,
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      )!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  /// UUID v4 identifier.
  final String id;

  /// Associated event (deleted automatically when parent event is deleted).
  final String eventId;

  /// Offset in minutes before event start (`0`, `5`, `10`, `15`, `30`, `60`, `1440`, or custom).
  final int minutesBefore;

  /// Unique integer notification identifier for `flutter_local_notifications`.
  final int notificationId;
  const ReminderRow({
    required this.id,
    required this.eventId,
    required this.minutesBefore,
    required this.notificationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_id'] = Variable<String>(eventId);
    map['minutes_before'] = Variable<int>(minutesBefore);
    map['notification_id'] = Variable<int>(notificationId);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      eventId: Value(eventId),
      minutesBefore: Value(minutesBefore),
      notificationId: Value(notificationId),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      id: serializer.fromJson<String>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      minutesBefore: serializer.fromJson<int>(json['minutesBefore']),
      notificationId: serializer.fromJson<int>(json['notificationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventId': serializer.toJson<String>(eventId),
      'minutesBefore': serializer.toJson<int>(minutesBefore),
      'notificationId': serializer.toJson<int>(notificationId),
    };
  }

  ReminderRow copyWith({
    String? id,
    String? eventId,
    int? minutesBefore,
    int? notificationId,
  }) => ReminderRow(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    minutesBefore: minutesBefore ?? this.minutesBefore,
    notificationId: notificationId ?? this.notificationId,
  );
  ReminderRow copyWithCompanion(RemindersCompanion data) {
    return ReminderRow(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      minutesBefore: data.minutesBefore.present
          ? data.minutesBefore.value
          : this.minutesBefore,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('minutesBefore: $minutesBefore, ')
          ..write('notificationId: $notificationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, eventId, minutesBefore, notificationId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.minutesBefore == this.minutesBefore &&
          other.notificationId == this.notificationId);
}

class RemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<String> id;
  final Value<String> eventId;
  final Value<int> minutesBefore;
  final Value<int> notificationId;
  final Value<int> rowid;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.minutesBefore = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String id,
    required String eventId,
    required int minutesBefore,
    required int notificationId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventId = Value(eventId),
       minutesBefore = Value(minutesBefore),
       notificationId = Value(notificationId);
  static Insertable<ReminderRow> custom({
    Expression<String>? id,
    Expression<String>? eventId,
    Expression<int>? minutesBefore,
    Expression<int>? notificationId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (minutesBefore != null) 'minutes_before': minutesBefore,
      if (notificationId != null) 'notification_id': notificationId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<String>? id,
    Value<String>? eventId,
    Value<int>? minutesBefore,
    Value<int>? notificationId,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      minutesBefore: minutesBefore ?? this.minutesBefore,
      notificationId: notificationId ?? this.notificationId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (minutesBefore.present) {
      map['minutes_before'] = Variable<int>(minutesBefore.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('minutesBefore: $minutesBefore, ')
          ..write('notificationId: $notificationId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskListsTable extends TaskLists
    with TableInfo<$TaskListsTable, TaskListRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconNameMeta = const VerificationMeta(
    'iconName',
  );
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
    'icon_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    colorHex,
    iconName,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskListRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('icon_name')) {
      context.handle(
        _iconNameMeta,
        iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta),
      );
    } else if (isInserting) {
      context.missing(_iconNameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskListRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskListRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
      iconName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TaskListsTable createAlias(String alias) {
    return $TaskListsTable(attachedDatabase, alias);
  }
}

class TaskListRow extends DataClass implements Insertable<TaskListRow> {
  /// UUID v4 identifier (or seeded list identifier).
  final String id;

  /// List display name (e.g. `Personnel`, `Travail`, `Courses`).
  final String name;

  /// ARGB color integer.
  final int colorHex;

  /// Icon identifier name.
  final String iconName;

  /// Manual display sort order in the drawer.
  final int sortOrder;

  /// Creation timestamp in epoch milliseconds UTC.
  final int createdAt;
  const TaskListRow({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.iconName,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<int>(colorHex);
    map['icon_name'] = Variable<String>(iconName);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TaskListsCompanion toCompanion(bool nullToAbsent) {
    return TaskListsCompanion(
      id: Value(id),
      name: Value(name),
      colorHex: Value(colorHex),
      iconName: Value(iconName),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory TaskListRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskListRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
      iconName: serializer.fromJson<String>(json['iconName']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<int>(colorHex),
      'iconName': serializer.toJson<String>(iconName),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  TaskListRow copyWith({
    String? id,
    String? name,
    int? colorHex,
    String? iconName,
    int? sortOrder,
    int? createdAt,
  }) => TaskListRow(
    id: id ?? this.id,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    iconName: iconName ?? this.iconName,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  TaskListRow copyWithCompanion(TaskListsCompanion data) {
    return TaskListRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskListRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('iconName: $iconName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, colorHex, iconName, sortOrder, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskListRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.iconName == this.iconName &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class TaskListsCompanion extends UpdateCompanion<TaskListRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> colorHex;
  final Value<String> iconName;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TaskListsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.iconName = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskListsCompanion.insert({
    required String id,
    required String name,
    required int colorHex,
    required String iconName,
    this.sortOrder = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       colorHex = Value(colorHex),
       iconName = Value(iconName),
       createdAt = Value(createdAt);
  static Insertable<TaskListRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? colorHex,
    Expression<String>? iconName,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (iconName != null) 'icon_name': iconName,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskListsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? colorHex,
    Value<String>? iconName,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return TaskListsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskListsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('iconName: $iconName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, TaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES task_lists (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<int> dueAt = GeneratedColumn<int>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasDueTimeMeta = const VerificationMeta(
    'hasDueTime',
  );
  @override
  late final GeneratedColumn<bool> hasDueTime = GeneratedColumn<bool>(
    'has_due_time',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_due_time" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reminderAtMeta = const VerificationMeta(
    'reminderAt',
  );
  @override
  late final GeneratedColumn<int> reminderAt = GeneratedColumn<int>(
    'reminder_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rruleMeta = const VerificationMeta('rrule');
  @override
  late final GeneratedColumn<String> rrule = GeneratedColumn<String>(
    'rrule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('medium'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    listId,
    title,
    description,
    isCompleted,
    completedAt,
    dueAt,
    hasDueTime,
    reminderAt,
    notificationId,
    rrule,
    priority,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('has_due_time')) {
      context.handle(
        _hasDueTimeMeta,
        hasDueTime.isAcceptableOrUnknown(
          data['has_due_time']!,
          _hasDueTimeMeta,
        ),
      );
    }
    if (data.containsKey('reminder_at')) {
      context.handle(
        _reminderAtMeta,
        reminderAt.isAcceptableOrUnknown(data['reminder_at']!, _reminderAtMeta),
      );
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    }
    if (data.containsKey('rrule')) {
      context.handle(
        _rruleMeta,
        rrule.isAcceptableOrUnknown(data['rrule']!, _rruleMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_at'],
      ),
      hasDueTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_due_time'],
      )!,
      reminderAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_at'],
      ),
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      ),
      rrule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rrule'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class TaskRow extends DataClass implements Insertable<TaskRow> {
  /// UUID v4 identifier.
  final String id;

  /// Optional parent list (set to null if list is deleted).
  final String? listId;

  /// Task title.
  final String title;

  /// Optional task description / plan.
  final String? description;

  /// Completion status.
  final bool isCompleted;

  /// Completion timestamp in epoch milliseconds UTC.
  final int? completedAt;

  /// Optional due date/time in epoch milliseconds UTC (`null` = "No date" group).
  final int? dueAt;

  /// Whether a specific due time was explicitly set.
  final bool hasDueTime;

  /// Optional local reminder timestamp in epoch milliseconds UTC.
  final int? reminderAt;

  /// Optional local notification identifier.
  final int? notificationId;

  /// Optional RFC 5545 recurrence rule for recurring tasks.
  final String? rrule;

  /// Priority level: `low`, `medium`, or `high`.
  final String priority;

  /// Manual sort order.
  final int sortOrder;

  /// Creation timestamp in epoch milliseconds UTC.
  final int createdAt;

  /// Last update timestamp in epoch milliseconds UTC.
  final int updatedAt;
  const TaskRow({
    required this.id,
    this.listId,
    required this.title,
    this.description,
    required this.isCompleted,
    this.completedAt,
    this.dueAt,
    required this.hasDueTime,
    this.reminderAt,
    this.notificationId,
    this.rrule,
    required this.priority,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || listId != null) {
      map['list_id'] = Variable<String>(listId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<int>(dueAt);
    }
    map['has_due_time'] = Variable<bool>(hasDueTime);
    if (!nullToAbsent || reminderAt != null) {
      map['reminder_at'] = Variable<int>(reminderAt);
    }
    if (!nullToAbsent || notificationId != null) {
      map['notification_id'] = Variable<int>(notificationId);
    }
    if (!nullToAbsent || rrule != null) {
      map['rrule'] = Variable<String>(rrule);
    }
    map['priority'] = Variable<String>(priority);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      listId: listId == null && nullToAbsent
          ? const Value.absent()
          : Value(listId),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isCompleted: Value(isCompleted),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      hasDueTime: Value(hasDueTime),
      reminderAt: reminderAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderAt),
      notificationId: notificationId == null && nullToAbsent
          ? const Value.absent()
          : Value(notificationId),
      rrule: rrule == null && nullToAbsent
          ? const Value.absent()
          : Value(rrule),
      priority: Value(priority),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRow(
      id: serializer.fromJson<String>(json['id']),
      listId: serializer.fromJson<String?>(json['listId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      dueAt: serializer.fromJson<int?>(json['dueAt']),
      hasDueTime: serializer.fromJson<bool>(json['hasDueTime']),
      reminderAt: serializer.fromJson<int?>(json['reminderAt']),
      notificationId: serializer.fromJson<int?>(json['notificationId']),
      rrule: serializer.fromJson<String?>(json['rrule']),
      priority: serializer.fromJson<String>(json['priority']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'listId': serializer.toJson<String?>(listId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'completedAt': serializer.toJson<int?>(completedAt),
      'dueAt': serializer.toJson<int?>(dueAt),
      'hasDueTime': serializer.toJson<bool>(hasDueTime),
      'reminderAt': serializer.toJson<int?>(reminderAt),
      'notificationId': serializer.toJson<int?>(notificationId),
      'rrule': serializer.toJson<String?>(rrule),
      'priority': serializer.toJson<String>(priority),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  TaskRow copyWith({
    String? id,
    Value<String?> listId = const Value.absent(),
    String? title,
    Value<String?> description = const Value.absent(),
    bool? isCompleted,
    Value<int?> completedAt = const Value.absent(),
    Value<int?> dueAt = const Value.absent(),
    bool? hasDueTime,
    Value<int?> reminderAt = const Value.absent(),
    Value<int?> notificationId = const Value.absent(),
    Value<String?> rrule = const Value.absent(),
    String? priority,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
  }) => TaskRow(
    id: id ?? this.id,
    listId: listId.present ? listId.value : this.listId,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    isCompleted: isCompleted ?? this.isCompleted,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    hasDueTime: hasDueTime ?? this.hasDueTime,
    reminderAt: reminderAt.present ? reminderAt.value : this.reminderAt,
    notificationId: notificationId.present
        ? notificationId.value
        : this.notificationId,
    rrule: rrule.present ? rrule.value : this.rrule,
    priority: priority ?? this.priority,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TaskRow copyWithCompanion(TasksCompanion data) {
    return TaskRow(
      id: data.id.present ? data.id.value : this.id,
      listId: data.listId.present ? data.listId.value : this.listId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      hasDueTime: data.hasDueTime.present
          ? data.hasDueTime.value
          : this.hasDueTime,
      reminderAt: data.reminderAt.present
          ? data.reminderAt.value
          : this.reminderAt,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      rrule: data.rrule.present ? data.rrule.value : this.rrule,
      priority: data.priority.present ? data.priority.value : this.priority,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRow(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('dueAt: $dueAt, ')
          ..write('hasDueTime: $hasDueTime, ')
          ..write('reminderAt: $reminderAt, ')
          ..write('notificationId: $notificationId, ')
          ..write('rrule: $rrule, ')
          ..write('priority: $priority, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    listId,
    title,
    description,
    isCompleted,
    completedAt,
    dueAt,
    hasDueTime,
    reminderAt,
    notificationId,
    rrule,
    priority,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRow &&
          other.id == this.id &&
          other.listId == this.listId &&
          other.title == this.title &&
          other.description == this.description &&
          other.isCompleted == this.isCompleted &&
          other.completedAt == this.completedAt &&
          other.dueAt == this.dueAt &&
          other.hasDueTime == this.hasDueTime &&
          other.reminderAt == this.reminderAt &&
          other.notificationId == this.notificationId &&
          other.rrule == this.rrule &&
          other.priority == this.priority &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TasksCompanion extends UpdateCompanion<TaskRow> {
  final Value<String> id;
  final Value<String?> listId;
  final Value<String> title;
  final Value<String?> description;
  final Value<bool> isCompleted;
  final Value<int?> completedAt;
  final Value<int?> dueAt;
  final Value<bool> hasDueTime;
  final Value<int?> reminderAt;
  final Value<int?> notificationId;
  final Value<String?> rrule;
  final Value<String> priority;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.listId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.hasDueTime = const Value.absent(),
    this.reminderAt = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.rrule = const Value.absent(),
    this.priority = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    this.listId = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.hasDueTime = const Value.absent(),
    this.reminderAt = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.rrule = const Value.absent(),
    this.priority = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TaskRow> custom({
    Expression<String>? id,
    Expression<String>? listId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<bool>? isCompleted,
    Expression<int>? completedAt,
    Expression<int>? dueAt,
    Expression<bool>? hasDueTime,
    Expression<int>? reminderAt,
    Expression<int>? notificationId,
    Expression<String>? rrule,
    Expression<String>? priority,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (listId != null) 'list_id': listId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (completedAt != null) 'completed_at': completedAt,
      if (dueAt != null) 'due_at': dueAt,
      if (hasDueTime != null) 'has_due_time': hasDueTime,
      if (reminderAt != null) 'reminder_at': reminderAt,
      if (notificationId != null) 'notification_id': notificationId,
      if (rrule != null) 'rrule': rrule,
      if (priority != null) 'priority': priority,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String?>? listId,
    Value<String>? title,
    Value<String?>? description,
    Value<bool>? isCompleted,
    Value<int?>? completedAt,
    Value<int?>? dueAt,
    Value<bool>? hasDueTime,
    Value<int?>? reminderAt,
    Value<int?>? notificationId,
    Value<String?>? rrule,
    Value<String>? priority,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      dueAt: dueAt ?? this.dueAt,
      hasDueTime: hasDueTime ?? this.hasDueTime,
      reminderAt: reminderAt ?? this.reminderAt,
      notificationId: notificationId ?? this.notificationId,
      rrule: rrule ?? this.rrule,
      priority: priority ?? this.priority,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(dueAt.value);
    }
    if (hasDueTime.present) {
      map['has_due_time'] = Variable<bool>(hasDueTime.value);
    }
    if (reminderAt.present) {
      map['reminder_at'] = Variable<int>(reminderAt.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (rrule.present) {
      map['rrule'] = Variable<String>(rrule.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('dueAt: $dueAt, ')
          ..write('hasDueTime: $hasDueTime, ')
          ..write('reminderAt: $reminderAt, ')
          ..write('notificationId: $notificationId, ')
          ..write('rrule: $rrule, ')
          ..write('priority: $priority, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubtasksTable extends Subtasks
    with TableInfo<$SubtasksTable, SubtaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubtasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tasks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    taskId,
    title,
    isCompleted,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subtasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubtaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubtaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubtaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SubtasksTable createAlias(String alias) {
    return $SubtasksTable(attachedDatabase, alias);
  }
}

class SubtaskRow extends DataClass implements Insertable<SubtaskRow> {
  /// UUID v4 identifier.
  final String id;

  /// Parent task (deleted automatically when parent task is deleted).
  final String taskId;

  /// Step title.
  final String title;

  /// Completion state.
  final bool isCompleted;

  /// Display order within the parent task.
  final int sortOrder;
  const SubtaskRow({
    required this.id,
    required this.taskId,
    required this.title,
    required this.isCompleted,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['task_id'] = Variable<String>(taskId);
    map['title'] = Variable<String>(title);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SubtasksCompanion toCompanion(bool nullToAbsent) {
    return SubtasksCompanion(
      id: Value(id),
      taskId: Value(taskId),
      title: Value(title),
      isCompleted: Value(isCompleted),
      sortOrder: Value(sortOrder),
    );
  }

  factory SubtaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubtaskRow(
      id: serializer.fromJson<String>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      title: serializer.fromJson<String>(json['title']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'taskId': serializer.toJson<String>(taskId),
      'title': serializer.toJson<String>(title),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  SubtaskRow copyWith({
    String? id,
    String? taskId,
    String? title,
    bool? isCompleted,
    int? sortOrder,
  }) => SubtaskRow(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    title: title ?? this.title,
    isCompleted: isCompleted ?? this.isCompleted,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  SubtaskRow copyWithCompanion(SubtasksCompanion data) {
    return SubtaskRow(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      title: data.title.present ? data.title.value : this.title,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubtaskRow(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('title: $title, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, taskId, title, isCompleted, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubtaskRow &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.title == this.title &&
          other.isCompleted == this.isCompleted &&
          other.sortOrder == this.sortOrder);
}

class SubtasksCompanion extends UpdateCompanion<SubtaskRow> {
  final Value<String> id;
  final Value<String> taskId;
  final Value<String> title;
  final Value<bool> isCompleted;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const SubtasksCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.title = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubtasksCompanion.insert({
    required String id,
    required String taskId,
    required String title,
    this.isCompleted = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       taskId = Value(taskId),
       title = Value(title);
  static Insertable<SubtaskRow> custom({
    Expression<String>? id,
    Expression<String>? taskId,
    Expression<String>? title,
    Expression<bool>? isCompleted,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (title != null) 'title': title,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubtasksCompanion copyWith({
    Value<String>? id,
    Value<String>? taskId,
    Value<String>? title,
    Value<bool>? isCompleted,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return SubtasksCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubtasksCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('title: $title, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteFoldersTable extends NoteFolders
    with TableInfo<$NoteFoldersTable, NoteFolderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, colorHex, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteFolderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteFolderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteFolderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $NoteFoldersTable createAlias(String alias) {
    return $NoteFoldersTable(attachedDatabase, alias);
  }
}

class NoteFolderRow extends DataClass implements Insertable<NoteFolderRow> {
  /// UUID v4 identifier.
  final String id;

  /// Folder display name.
  final String name;

  /// ARGB color integer.
  final int colorHex;

  /// Display order.
  final int sortOrder;
  const NoteFolderRow({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<int>(colorHex);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  NoteFoldersCompanion toCompanion(bool nullToAbsent) {
    return NoteFoldersCompanion(
      id: Value(id),
      name: Value(name),
      colorHex: Value(colorHex),
      sortOrder: Value(sortOrder),
    );
  }

  factory NoteFolderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteFolderRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<int>(colorHex),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  NoteFolderRow copyWith({
    String? id,
    String? name,
    int? colorHex,
    int? sortOrder,
  }) => NoteFolderRow(
    id: id ?? this.id,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  NoteFolderRow copyWithCompanion(NoteFoldersCompanion data) {
    return NoteFolderRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteFolderRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, colorHex, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteFolderRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.sortOrder == this.sortOrder);
}

class NoteFoldersCompanion extends UpdateCompanion<NoteFolderRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> colorHex;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const NoteFoldersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteFoldersCompanion.insert({
    required String id,
    required String name,
    required int colorHex,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       colorHex = Value(colorHex);
  static Insertable<NoteFolderRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? colorHex,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteFoldersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? colorHex,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return NoteFoldersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteFoldersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteTagsTable extends NoteTags
    with TableInfo<$NoteTagsTable, NoteTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, colorHex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteTagRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
    );
  }

  @override
  $NoteTagsTable createAlias(String alias) {
    return $NoteTagsTable(attachedDatabase, alias);
  }
}

class NoteTagRow extends DataClass implements Insertable<NoteTagRow> {
  /// UUID v4 identifier.
  final String id;

  /// Unique tag label.
  final String name;

  /// ARGB color integer.
  final int colorHex;
  const NoteTagRow({
    required this.id,
    required this.name,
    required this.colorHex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<int>(colorHex);
    return map;
  }

  NoteTagsCompanion toCompanion(bool nullToAbsent) {
    return NoteTagsCompanion(
      id: Value(id),
      name: Value(name),
      colorHex: Value(colorHex),
    );
  }

  factory NoteTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteTagRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<int>(colorHex),
    };
  }

  NoteTagRow copyWith({String? id, String? name, int? colorHex}) => NoteTagRow(
    id: id ?? this.id,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
  );
  NoteTagRow copyWithCompanion(NoteTagsCompanion data) {
    return NoteTagRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteTagRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, colorHex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteTagRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorHex == this.colorHex);
}

class NoteTagsCompanion extends UpdateCompanion<NoteTagRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> colorHex;
  final Value<int> rowid;
  const NoteTagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteTagsCompanion.insert({
    required String id,
    required String name,
    required int colorHex,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       colorHex = Value(colorHex);
  static Insertable<NoteTagRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? colorHex,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteTagsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? colorHex,
    Value<int>? rowid,
  }) {
    return NoteTagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteTagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, NoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES note_folders (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentJsonMeta = const VerificationMeta(
    'contentJson',
  );
  @override
  late final GeneratedColumn<String> contentJson = GeneratedColumn<String>(
    'content_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plainTextMeta = const VerificationMeta(
    'plainText',
  );
  @override
  late final GeneratedColumn<String> plainText = GeneratedColumn<String>(
    'plain_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reminderAtMeta = const VerificationMeta(
    'reminderAt',
  );
  @override
  late final GeneratedColumn<int> reminderAt = GeneratedColumn<int>(
    'reminder_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderRruleMeta = const VerificationMeta(
    'reminderRrule',
  );
  @override
  late final GeneratedColumn<String> reminderRrule = GeneratedColumn<String>(
    'reminder_rrule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _showInCalendarMeta = const VerificationMeta(
    'showInCalendar',
  );
  @override
  late final GeneratedColumn<bool> showInCalendar = GeneratedColumn<bool>(
    'show_in_calendar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_in_calendar" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedEventIdMeta = const VerificationMeta(
    'linkedEventId',
  );
  @override
  late final GeneratedColumn<String> linkedEventId = GeneratedColumn<String>(
    'linked_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES events (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _linkedDateMeta = const VerificationMeta(
    'linkedDate',
  );
  @override
  late final GeneratedColumn<int> linkedDate = GeneratedColumn<int>(
    'linked_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    folderId,
    title,
    contentJson,
    plainText,
    colorHex,
    isPinned,
    reminderAt,
    reminderRrule,
    showInCalendar,
    notificationId,
    linkedEventId,
    linkedDate,
    isArchived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content_json')) {
      context.handle(
        _contentJsonMeta,
        contentJson.isAcceptableOrUnknown(
          data['content_json']!,
          _contentJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentJsonMeta);
    }
    if (data.containsKey('plain_text')) {
      context.handle(
        _plainTextMeta,
        plainText.isAcceptableOrUnknown(data['plain_text']!, _plainTextMeta),
      );
    } else if (isInserting) {
      context.missing(_plainTextMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('reminder_at')) {
      context.handle(
        _reminderAtMeta,
        reminderAt.isAcceptableOrUnknown(data['reminder_at']!, _reminderAtMeta),
      );
    }
    if (data.containsKey('reminder_rrule')) {
      context.handle(
        _reminderRruleMeta,
        reminderRrule.isAcceptableOrUnknown(
          data['reminder_rrule']!,
          _reminderRruleMeta,
        ),
      );
    }
    if (data.containsKey('show_in_calendar')) {
      context.handle(
        _showInCalendarMeta,
        showInCalendar.isAcceptableOrUnknown(
          data['show_in_calendar']!,
          _showInCalendarMeta,
        ),
      );
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    }
    if (data.containsKey('linked_event_id')) {
      context.handle(
        _linkedEventIdMeta,
        linkedEventId.isAcceptableOrUnknown(
          data['linked_event_id']!,
          _linkedEventIdMeta,
        ),
      );
    }
    if (data.containsKey('linked_date')) {
      context.handle(
        _linkedDateMeta,
        linkedDate.isAcceptableOrUnknown(data['linked_date']!, _linkedDateMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      contentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_json'],
      )!,
      plainText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plain_text'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      ),
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      reminderAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_at'],
      ),
      reminderRrule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_rrule'],
      ),
      showInCalendar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_in_calendar'],
      )!,
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      ),
      linkedEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_event_id'],
      ),
      linkedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_date'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class NoteRow extends DataClass implements Insertable<NoteRow> {
  /// UUID v4 identifier.
  final String id;

  /// Optional parent folder (set to null if folder is deleted).
  final String? folderId;

  /// Note title.
  final String title;

  /// Structured JSON document (list of typed `NoteBlock` items).
  final String contentJson;

  /// Plain-text projection maintained on every save for preview and search.
  final String plainText;

  /// Optional accent color in ARGB format.
  final int? colorHex;

  /// Whether the note is pinned at the top of the list.
  final bool isPinned;

  /// Optional reminder timestamp in epoch milliseconds UTC.
  final int? reminderAt;

  /// Optional RFC 5545 recurrence rule for the note reminder.
  final String? reminderRrule;

  /// Whether the note appears in the calendar when a reminder or linked date is set.
  final bool showInCalendar;

  /// Optional local notification identifier.
  final int? notificationId;

  /// Optional link to an event (`events.id`), cleared if the event is deleted.
  final String? linkedEventId;

  /// Optional linked date (epoch ms start of day) without requiring an audible reminder.
  final int? linkedDate;

  /// Soft-archive / trash flag.
  final bool isArchived;

  /// Creation timestamp in epoch milliseconds UTC.
  final int createdAt;

  /// Last update timestamp in epoch milliseconds UTC.
  final int updatedAt;
  const NoteRow({
    required this.id,
    this.folderId,
    required this.title,
    required this.contentJson,
    required this.plainText,
    this.colorHex,
    required this.isPinned,
    this.reminderAt,
    this.reminderRrule,
    required this.showInCalendar,
    this.notificationId,
    this.linkedEventId,
    this.linkedDate,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    map['title'] = Variable<String>(title);
    map['content_json'] = Variable<String>(contentJson);
    map['plain_text'] = Variable<String>(plainText);
    if (!nullToAbsent || colorHex != null) {
      map['color_hex'] = Variable<int>(colorHex);
    }
    map['is_pinned'] = Variable<bool>(isPinned);
    if (!nullToAbsent || reminderAt != null) {
      map['reminder_at'] = Variable<int>(reminderAt);
    }
    if (!nullToAbsent || reminderRrule != null) {
      map['reminder_rrule'] = Variable<String>(reminderRrule);
    }
    map['show_in_calendar'] = Variable<bool>(showInCalendar);
    if (!nullToAbsent || notificationId != null) {
      map['notification_id'] = Variable<int>(notificationId);
    }
    if (!nullToAbsent || linkedEventId != null) {
      map['linked_event_id'] = Variable<String>(linkedEventId);
    }
    if (!nullToAbsent || linkedDate != null) {
      map['linked_date'] = Variable<int>(linkedDate);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      title: Value(title),
      contentJson: Value(contentJson),
      plainText: Value(plainText),
      colorHex: colorHex == null && nullToAbsent
          ? const Value.absent()
          : Value(colorHex),
      isPinned: Value(isPinned),
      reminderAt: reminderAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderAt),
      reminderRrule: reminderRrule == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderRrule),
      showInCalendar: Value(showInCalendar),
      notificationId: notificationId == null && nullToAbsent
          ? const Value.absent()
          : Value(notificationId),
      linkedEventId: linkedEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedEventId),
      linkedDate: linkedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedDate),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRow(
      id: serializer.fromJson<String>(json['id']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      title: serializer.fromJson<String>(json['title']),
      contentJson: serializer.fromJson<String>(json['contentJson']),
      plainText: serializer.fromJson<String>(json['plainText']),
      colorHex: serializer.fromJson<int?>(json['colorHex']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      reminderAt: serializer.fromJson<int?>(json['reminderAt']),
      reminderRrule: serializer.fromJson<String?>(json['reminderRrule']),
      showInCalendar: serializer.fromJson<bool>(json['showInCalendar']),
      notificationId: serializer.fromJson<int?>(json['notificationId']),
      linkedEventId: serializer.fromJson<String?>(json['linkedEventId']),
      linkedDate: serializer.fromJson<int?>(json['linkedDate']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'folderId': serializer.toJson<String?>(folderId),
      'title': serializer.toJson<String>(title),
      'contentJson': serializer.toJson<String>(contentJson),
      'plainText': serializer.toJson<String>(plainText),
      'colorHex': serializer.toJson<int?>(colorHex),
      'isPinned': serializer.toJson<bool>(isPinned),
      'reminderAt': serializer.toJson<int?>(reminderAt),
      'reminderRrule': serializer.toJson<String?>(reminderRrule),
      'showInCalendar': serializer.toJson<bool>(showInCalendar),
      'notificationId': serializer.toJson<int?>(notificationId),
      'linkedEventId': serializer.toJson<String?>(linkedEventId),
      'linkedDate': serializer.toJson<int?>(linkedDate),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  NoteRow copyWith({
    String? id,
    Value<String?> folderId = const Value.absent(),
    String? title,
    String? contentJson,
    String? plainText,
    Value<int?> colorHex = const Value.absent(),
    bool? isPinned,
    Value<int?> reminderAt = const Value.absent(),
    Value<String?> reminderRrule = const Value.absent(),
    bool? showInCalendar,
    Value<int?> notificationId = const Value.absent(),
    Value<String?> linkedEventId = const Value.absent(),
    Value<int?> linkedDate = const Value.absent(),
    bool? isArchived,
    int? createdAt,
    int? updatedAt,
  }) => NoteRow(
    id: id ?? this.id,
    folderId: folderId.present ? folderId.value : this.folderId,
    title: title ?? this.title,
    contentJson: contentJson ?? this.contentJson,
    plainText: plainText ?? this.plainText,
    colorHex: colorHex.present ? colorHex.value : this.colorHex,
    isPinned: isPinned ?? this.isPinned,
    reminderAt: reminderAt.present ? reminderAt.value : this.reminderAt,
    reminderRrule: reminderRrule.present
        ? reminderRrule.value
        : this.reminderRrule,
    showInCalendar: showInCalendar ?? this.showInCalendar,
    notificationId: notificationId.present
        ? notificationId.value
        : this.notificationId,
    linkedEventId: linkedEventId.present
        ? linkedEventId.value
        : this.linkedEventId,
    linkedDate: linkedDate.present ? linkedDate.value : this.linkedDate,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NoteRow copyWithCompanion(NotesCompanion data) {
    return NoteRow(
      id: data.id.present ? data.id.value : this.id,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      title: data.title.present ? data.title.value : this.title,
      contentJson: data.contentJson.present
          ? data.contentJson.value
          : this.contentJson,
      plainText: data.plainText.present ? data.plainText.value : this.plainText,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      reminderAt: data.reminderAt.present
          ? data.reminderAt.value
          : this.reminderAt,
      reminderRrule: data.reminderRrule.present
          ? data.reminderRrule.value
          : this.reminderRrule,
      showInCalendar: data.showInCalendar.present
          ? data.showInCalendar.value
          : this.showInCalendar,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      linkedEventId: data.linkedEventId.present
          ? data.linkedEventId.value
          : this.linkedEventId,
      linkedDate: data.linkedDate.present
          ? data.linkedDate.value
          : this.linkedDate,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRow(')
          ..write('id: $id, ')
          ..write('folderId: $folderId, ')
          ..write('title: $title, ')
          ..write('contentJson: $contentJson, ')
          ..write('plainText: $plainText, ')
          ..write('colorHex: $colorHex, ')
          ..write('isPinned: $isPinned, ')
          ..write('reminderAt: $reminderAt, ')
          ..write('reminderRrule: $reminderRrule, ')
          ..write('showInCalendar: $showInCalendar, ')
          ..write('notificationId: $notificationId, ')
          ..write('linkedEventId: $linkedEventId, ')
          ..write('linkedDate: $linkedDate, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    folderId,
    title,
    contentJson,
    plainText,
    colorHex,
    isPinned,
    reminderAt,
    reminderRrule,
    showInCalendar,
    notificationId,
    linkedEventId,
    linkedDate,
    isArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRow &&
          other.id == this.id &&
          other.folderId == this.folderId &&
          other.title == this.title &&
          other.contentJson == this.contentJson &&
          other.plainText == this.plainText &&
          other.colorHex == this.colorHex &&
          other.isPinned == this.isPinned &&
          other.reminderAt == this.reminderAt &&
          other.reminderRrule == this.reminderRrule &&
          other.showInCalendar == this.showInCalendar &&
          other.notificationId == this.notificationId &&
          other.linkedEventId == this.linkedEventId &&
          other.linkedDate == this.linkedDate &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotesCompanion extends UpdateCompanion<NoteRow> {
  final Value<String> id;
  final Value<String?> folderId;
  final Value<String> title;
  final Value<String> contentJson;
  final Value<String> plainText;
  final Value<int?> colorHex;
  final Value<bool> isPinned;
  final Value<int?> reminderAt;
  final Value<String?> reminderRrule;
  final Value<bool> showInCalendar;
  final Value<int?> notificationId;
  final Value<String?> linkedEventId;
  final Value<int?> linkedDate;
  final Value<bool> isArchived;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.folderId = const Value.absent(),
    this.title = const Value.absent(),
    this.contentJson = const Value.absent(),
    this.plainText = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.reminderAt = const Value.absent(),
    this.reminderRrule = const Value.absent(),
    this.showInCalendar = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.linkedEventId = const Value.absent(),
    this.linkedDate = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String id,
    this.folderId = const Value.absent(),
    required String title,
    required String contentJson,
    required String plainText,
    this.colorHex = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.reminderAt = const Value.absent(),
    this.reminderRrule = const Value.absent(),
    this.showInCalendar = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.linkedEventId = const Value.absent(),
    this.linkedDate = const Value.absent(),
    this.isArchived = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       contentJson = Value(contentJson),
       plainText = Value(plainText),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<NoteRow> custom({
    Expression<String>? id,
    Expression<String>? folderId,
    Expression<String>? title,
    Expression<String>? contentJson,
    Expression<String>? plainText,
    Expression<int>? colorHex,
    Expression<bool>? isPinned,
    Expression<int>? reminderAt,
    Expression<String>? reminderRrule,
    Expression<bool>? showInCalendar,
    Expression<int>? notificationId,
    Expression<String>? linkedEventId,
    Expression<int>? linkedDate,
    Expression<bool>? isArchived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folderId != null) 'folder_id': folderId,
      if (title != null) 'title': title,
      if (contentJson != null) 'content_json': contentJson,
      if (plainText != null) 'plain_text': plainText,
      if (colorHex != null) 'color_hex': colorHex,
      if (isPinned != null) 'is_pinned': isPinned,
      if (reminderAt != null) 'reminder_at': reminderAt,
      if (reminderRrule != null) 'reminder_rrule': reminderRrule,
      if (showInCalendar != null) 'show_in_calendar': showInCalendar,
      if (notificationId != null) 'notification_id': notificationId,
      if (linkedEventId != null) 'linked_event_id': linkedEventId,
      if (linkedDate != null) 'linked_date': linkedDate,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? id,
    Value<String?>? folderId,
    Value<String>? title,
    Value<String>? contentJson,
    Value<String>? plainText,
    Value<int?>? colorHex,
    Value<bool>? isPinned,
    Value<int?>? reminderAt,
    Value<String?>? reminderRrule,
    Value<bool>? showInCalendar,
    Value<int?>? notificationId,
    Value<String?>? linkedEventId,
    Value<int?>? linkedDate,
    Value<bool>? isArchived,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      folderId: folderId ?? this.folderId,
      title: title ?? this.title,
      contentJson: contentJson ?? this.contentJson,
      plainText: plainText ?? this.plainText,
      colorHex: colorHex ?? this.colorHex,
      isPinned: isPinned ?? this.isPinned,
      reminderAt: reminderAt ?? this.reminderAt,
      reminderRrule: reminderRrule ?? this.reminderRrule,
      showInCalendar: showInCalendar ?? this.showInCalendar,
      notificationId: notificationId ?? this.notificationId,
      linkedEventId: linkedEventId ?? this.linkedEventId,
      linkedDate: linkedDate ?? this.linkedDate,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (contentJson.present) {
      map['content_json'] = Variable<String>(contentJson.value);
    }
    if (plainText.present) {
      map['plain_text'] = Variable<String>(plainText.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (reminderAt.present) {
      map['reminder_at'] = Variable<int>(reminderAt.value);
    }
    if (reminderRrule.present) {
      map['reminder_rrule'] = Variable<String>(reminderRrule.value);
    }
    if (showInCalendar.present) {
      map['show_in_calendar'] = Variable<bool>(showInCalendar.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (linkedEventId.present) {
      map['linked_event_id'] = Variable<String>(linkedEventId.value);
    }
    if (linkedDate.present) {
      map['linked_date'] = Variable<int>(linkedDate.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('folderId: $folderId, ')
          ..write('title: $title, ')
          ..write('contentJson: $contentJson, ')
          ..write('plainText: $plainText, ')
          ..write('colorHex: $colorHex, ')
          ..write('isPinned: $isPinned, ')
          ..write('reminderAt: $reminderAt, ')
          ..write('reminderRrule: $reminderRrule, ')
          ..write('showInCalendar: $showInCalendar, ')
          ..write('notificationId: $notificationId, ')
          ..write('linkedEventId: $linkedEventId, ')
          ..write('linkedDate: $linkedDate, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteTagLinksTable extends NoteTagLinks
    with TableInfo<$NoteTagLinksTable, NoteTagLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteTagLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES note_tags (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [noteId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_tag_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteTagLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, tagId};
  @override
  NoteTagLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteTagLinkRow(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $NoteTagLinksTable createAlias(String alias) {
    return $NoteTagLinksTable(attachedDatabase, alias);
  }
}

class NoteTagLinkRow extends DataClass implements Insertable<NoteTagLinkRow> {
  /// Note identifier (cascades on note deletion).
  final String noteId;

  /// Tag identifier (cascades on tag deletion).
  final String tagId;
  const NoteTagLinkRow({required this.noteId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  NoteTagLinksCompanion toCompanion(bool nullToAbsent) {
    return NoteTagLinksCompanion(noteId: Value(noteId), tagId: Value(tagId));
  }

  factory NoteTagLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteTagLinkRow(
      noteId: serializer.fromJson<String>(json['noteId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  NoteTagLinkRow copyWith({String? noteId, String? tagId}) =>
      NoteTagLinkRow(noteId: noteId ?? this.noteId, tagId: tagId ?? this.tagId);
  NoteTagLinkRow copyWithCompanion(NoteTagLinksCompanion data) {
    return NoteTagLinkRow(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteTagLinkRow(')
          ..write('noteId: $noteId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteTagLinkRow &&
          other.noteId == this.noteId &&
          other.tagId == this.tagId);
}

class NoteTagLinksCompanion extends UpdateCompanion<NoteTagLinkRow> {
  final Value<String> noteId;
  final Value<String> tagId;
  final Value<int> rowid;
  const NoteTagLinksCompanion({
    this.noteId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteTagLinksCompanion.insert({
    required String noteId,
    required String tagId,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       tagId = Value(tagId);
  static Insertable<NoteTagLinkRow> custom({
    Expression<String>? noteId,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteTagLinksCompanion copyWith({
    Value<String>? noteId,
    Value<String>? tagId,
    Value<int>? rowid,
  }) {
    return NoteTagLinksCompanion(
      noteId: noteId ?? this.noteId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteTagLinksCompanion(')
          ..write('noteId: $noteId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteAttachmentsTable extends NoteAttachments
    with TableInfo<$NoteAttachmentsTable, NoteAttachmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteAttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    noteId,
    filePath,
    mimeType,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteAttachmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteAttachmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteAttachmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $NoteAttachmentsTable createAlias(String alias) {
    return $NoteAttachmentsTable(attachedDatabase, alias);
  }
}

class NoteAttachmentRow extends DataClass
    implements Insertable<NoteAttachmentRow> {
  /// UUID v4 identifier.
  final String id;

  /// Parent note (cascades on note deletion).
  final String noteId;

  /// Relative path to the locally stored image file.
  final String filePath;

  /// MIME type (e.g. `image/jpeg`, `image/png`).
  final String mimeType;

  /// Display order within the note.
  final int sortOrder;

  /// Creation timestamp in epoch milliseconds UTC.
  final int createdAt;
  const NoteAttachmentRow({
    required this.id,
    required this.noteId,
    required this.filePath,
    required this.mimeType,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['note_id'] = Variable<String>(noteId);
    map['file_path'] = Variable<String>(filePath);
    map['mime_type'] = Variable<String>(mimeType);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  NoteAttachmentsCompanion toCompanion(bool nullToAbsent) {
    return NoteAttachmentsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      filePath: Value(filePath),
      mimeType: Value(mimeType),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory NoteAttachmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteAttachmentRow(
      id: serializer.fromJson<String>(json['id']),
      noteId: serializer.fromJson<String>(json['noteId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noteId': serializer.toJson<String>(noteId),
      'filePath': serializer.toJson<String>(filePath),
      'mimeType': serializer.toJson<String>(mimeType),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  NoteAttachmentRow copyWith({
    String? id,
    String? noteId,
    String? filePath,
    String? mimeType,
    int? sortOrder,
    int? createdAt,
  }) => NoteAttachmentRow(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    filePath: filePath ?? this.filePath,
    mimeType: mimeType ?? this.mimeType,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  NoteAttachmentRow copyWithCompanion(NoteAttachmentsCompanion data) {
    return NoteAttachmentRow(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteAttachmentRow(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('filePath: $filePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, noteId, filePath, mimeType, sortOrder, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteAttachmentRow &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.filePath == this.filePath &&
          other.mimeType == this.mimeType &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class NoteAttachmentsCompanion extends UpdateCompanion<NoteAttachmentRow> {
  final Value<String> id;
  final Value<String> noteId;
  final Value<String> filePath;
  final Value<String> mimeType;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> rowid;
  const NoteAttachmentsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteAttachmentsCompanion.insert({
    required String id,
    required String noteId,
    required String filePath,
    required String mimeType,
    this.sortOrder = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       noteId = Value(noteId),
       filePath = Value(filePath),
       mimeType = Value(mimeType),
       createdAt = Value(createdAt);
  static Insertable<NoteAttachmentRow> custom({
    Expression<String>? id,
    Expression<String>? noteId,
    Expression<String>? filePath,
    Expression<String>? mimeType,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (filePath != null) 'file_path': filePath,
      if (mimeType != null) 'mime_type': mimeType,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteAttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? noteId,
    Value<String>? filePath,
    Value<String>? mimeType,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return NoteAttachmentsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      filePath: filePath ?? this.filePath,
      mimeType: mimeType ?? this.mimeType,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteAttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('filePath: $filePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HolidayCacheTable extends HolidayCache
    with TableInfo<$HolidayCacheTable, HolidayCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HolidayCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('FR'),
  );
  static const VerificationMeta _regionCodeMeta = const VerificationMeta(
    'regionCode',
  );
  @override
  late final GeneratedColumn<String> regionCode = GeneratedColumn<String>(
    'region_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateIsoMeta = const VerificationMeta(
    'dateIso',
  );
  @override
  late final GeneratedColumn<String> dateIso = GeneratedColumn<String>(
    'date_iso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    countryCode,
    regionCode,
    dateIso,
    name,
    year,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'holiday_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<HolidayCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    }
    if (data.containsKey('region_code')) {
      context.handle(
        _regionCodeMeta,
        regionCode.isAcceptableOrUnknown(data['region_code']!, _regionCodeMeta),
      );
    }
    if (data.containsKey('date_iso')) {
      context.handle(
        _dateIsoMeta,
        dateIso.isAcceptableOrUnknown(data['date_iso']!, _dateIsoMeta),
      );
    } else if (isInserting) {
      context.missing(_dateIsoMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HolidayCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HolidayCacheRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      regionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region_code'],
      ),
      dateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_iso'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
    );
  }

  @override
  $HolidayCacheTable createAlias(String alias) {
    return $HolidayCacheTable(attachedDatabase, alias);
  }
}

class HolidayCacheRow extends DataClass implements Insertable<HolidayCacheRow> {
  /// Composite primary key `<countryCode>:<region>:<dateIso>:<slug>`.
  final String id;

  /// ISO 3166-1 alpha-2 country code (default `'FR'`).
  final String countryCode;

  /// Optional regional code (e.g. `'FR-ALSACE'`).
  final String? regionCode;

  /// ISO date string (`YYYY-MM-DD`).
  final String dateIso;

  /// Localized holiday name.
  final String name;

  /// Calendar year.
  final int year;
  const HolidayCacheRow({
    required this.id,
    required this.countryCode,
    this.regionCode,
    required this.dateIso,
    required this.name,
    required this.year,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['country_code'] = Variable<String>(countryCode);
    if (!nullToAbsent || regionCode != null) {
      map['region_code'] = Variable<String>(regionCode);
    }
    map['date_iso'] = Variable<String>(dateIso);
    map['name'] = Variable<String>(name);
    map['year'] = Variable<int>(year);
    return map;
  }

  HolidayCacheCompanion toCompanion(bool nullToAbsent) {
    return HolidayCacheCompanion(
      id: Value(id),
      countryCode: Value(countryCode),
      regionCode: regionCode == null && nullToAbsent
          ? const Value.absent()
          : Value(regionCode),
      dateIso: Value(dateIso),
      name: Value(name),
      year: Value(year),
    );
  }

  factory HolidayCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HolidayCacheRow(
      id: serializer.fromJson<String>(json['id']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      regionCode: serializer.fromJson<String?>(json['regionCode']),
      dateIso: serializer.fromJson<String>(json['dateIso']),
      name: serializer.fromJson<String>(json['name']),
      year: serializer.fromJson<int>(json['year']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'countryCode': serializer.toJson<String>(countryCode),
      'regionCode': serializer.toJson<String?>(regionCode),
      'dateIso': serializer.toJson<String>(dateIso),
      'name': serializer.toJson<String>(name),
      'year': serializer.toJson<int>(year),
    };
  }

  HolidayCacheRow copyWith({
    String? id,
    String? countryCode,
    Value<String?> regionCode = const Value.absent(),
    String? dateIso,
    String? name,
    int? year,
  }) => HolidayCacheRow(
    id: id ?? this.id,
    countryCode: countryCode ?? this.countryCode,
    regionCode: regionCode.present ? regionCode.value : this.regionCode,
    dateIso: dateIso ?? this.dateIso,
    name: name ?? this.name,
    year: year ?? this.year,
  );
  HolidayCacheRow copyWithCompanion(HolidayCacheCompanion data) {
    return HolidayCacheRow(
      id: data.id.present ? data.id.value : this.id,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      regionCode: data.regionCode.present
          ? data.regionCode.value
          : this.regionCode,
      dateIso: data.dateIso.present ? data.dateIso.value : this.dateIso,
      name: data.name.present ? data.name.value : this.name,
      year: data.year.present ? data.year.value : this.year,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HolidayCacheRow(')
          ..write('id: $id, ')
          ..write('countryCode: $countryCode, ')
          ..write('regionCode: $regionCode, ')
          ..write('dateIso: $dateIso, ')
          ..write('name: $name, ')
          ..write('year: $year')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, countryCode, regionCode, dateIso, name, year);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HolidayCacheRow &&
          other.id == this.id &&
          other.countryCode == this.countryCode &&
          other.regionCode == this.regionCode &&
          other.dateIso == this.dateIso &&
          other.name == this.name &&
          other.year == this.year);
}

class HolidayCacheCompanion extends UpdateCompanion<HolidayCacheRow> {
  final Value<String> id;
  final Value<String> countryCode;
  final Value<String?> regionCode;
  final Value<String> dateIso;
  final Value<String> name;
  final Value<int> year;
  final Value<int> rowid;
  const HolidayCacheCompanion({
    this.id = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.regionCode = const Value.absent(),
    this.dateIso = const Value.absent(),
    this.name = const Value.absent(),
    this.year = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HolidayCacheCompanion.insert({
    required String id,
    this.countryCode = const Value.absent(),
    this.regionCode = const Value.absent(),
    required String dateIso,
    required String name,
    required int year,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dateIso = Value(dateIso),
       name = Value(name),
       year = Value(year);
  static Insertable<HolidayCacheRow> custom({
    Expression<String>? id,
    Expression<String>? countryCode,
    Expression<String>? regionCode,
    Expression<String>? dateIso,
    Expression<String>? name,
    Expression<int>? year,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (countryCode != null) 'country_code': countryCode,
      if (regionCode != null) 'region_code': regionCode,
      if (dateIso != null) 'date_iso': dateIso,
      if (name != null) 'name': name,
      if (year != null) 'year': year,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HolidayCacheCompanion copyWith({
    Value<String>? id,
    Value<String>? countryCode,
    Value<String?>? regionCode,
    Value<String>? dateIso,
    Value<String>? name,
    Value<int>? year,
    Value<int>? rowid,
  }) {
    return HolidayCacheCompanion(
      id: id ?? this.id,
      countryCode: countryCode ?? this.countryCode,
      regionCode: regionCode ?? this.regionCode,
      dateIso: dateIso ?? this.dateIso,
      name: name ?? this.name,
      year: year ?? this.year,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (regionCode.present) {
      map['region_code'] = Variable<String>(regionCode.value);
    }
    if (dateIso.present) {
      map['date_iso'] = Variable<String>(dateIso.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HolidayCacheCompanion(')
          ..write('id: $id, ')
          ..write('countryCode: $countryCode, ')
          ..write('regionCode: $regionCode, ')
          ..write('dateIso: $dateIso, ')
          ..write('name: $name, ')
          ..write('year: $year, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeatherCacheTable extends WeatherCache
    with TableInfo<$WeatherCacheTable, WeatherCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeatherCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityNameMeta = const VerificationMeta(
    'cityName',
  );
  @override
  late final GeneratedColumn<String> cityName = GeneratedColumn<String>(
    'city_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _temperatureCMeta = const VerificationMeta(
    'temperatureC',
  );
  @override
  late final GeneratedColumn<double> temperatureC = GeneratedColumn<double>(
    'temperature_c',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weatherCodeMeta = const VerificationMeta(
    'weatherCode',
  );
  @override
  late final GeneratedColumn<int> weatherCode = GeneratedColumn<int>(
    'weather_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tempMinCMeta = const VerificationMeta(
    'tempMinC',
  );
  @override
  late final GeneratedColumn<double> tempMinC = GeneratedColumn<double>(
    'temp_min_c',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tempMaxCMeta = const VerificationMeta(
    'tempMaxC',
  );
  @override
  late final GeneratedColumn<double> tempMaxC = GeneratedColumn<double>(
    'temp_max_c',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    latitude,
    longitude,
    cityName,
    temperatureC,
    weatherCode,
    tempMinC,
    tempMaxC,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weather_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeatherCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('city_name')) {
      context.handle(
        _cityNameMeta,
        cityName.isAcceptableOrUnknown(data['city_name']!, _cityNameMeta),
      );
    } else if (isInserting) {
      context.missing(_cityNameMeta);
    }
    if (data.containsKey('temperature_c')) {
      context.handle(
        _temperatureCMeta,
        temperatureC.isAcceptableOrUnknown(
          data['temperature_c']!,
          _temperatureCMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_temperatureCMeta);
    }
    if (data.containsKey('weather_code')) {
      context.handle(
        _weatherCodeMeta,
        weatherCode.isAcceptableOrUnknown(
          data['weather_code']!,
          _weatherCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weatherCodeMeta);
    }
    if (data.containsKey('temp_min_c')) {
      context.handle(
        _tempMinCMeta,
        tempMinC.isAcceptableOrUnknown(data['temp_min_c']!, _tempMinCMeta),
      );
    } else if (isInserting) {
      context.missing(_tempMinCMeta);
    }
    if (data.containsKey('temp_max_c')) {
      context.handle(
        _tempMaxCMeta,
        tempMaxC.isAcceptableOrUnknown(data['temp_max_c']!, _tempMaxCMeta),
      );
    } else if (isInserting) {
      context.missing(_tempMaxCMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeatherCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeatherCacheRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      cityName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city_name'],
      )!,
      temperatureC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature_c'],
      )!,
      weatherCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weather_code'],
      )!,
      tempMinC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temp_min_c'],
      )!,
      tempMaxC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temp_max_c'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $WeatherCacheTable createAlias(String alias) {
    return $WeatherCacheTable(attachedDatabase, alias);
  }
}

class WeatherCacheRow extends DataClass implements Insertable<WeatherCacheRow> {
  /// Singleton primary key (`1`).
  final int id;

  /// Cached latitude.
  final double latitude;

  /// Cached longitude.
  final double longitude;

  /// Display city name.
  final String cityName;

  /// Current temperature in degrees Celsius.
  final double temperatureC;

  /// WMO weather interpretation code from Open-Meteo.
  final int weatherCode;

  /// Daily minimum temperature in degrees Celsius.
  final double tempMinC;

  /// Daily maximum temperature in degrees Celsius.
  final double tempMaxC;

  /// Timestamp when weather was fetched in epoch milliseconds UTC.
  final int fetchedAt;
  const WeatherCacheRow({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.temperatureC,
    required this.weatherCode,
    required this.tempMinC,
    required this.tempMaxC,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['city_name'] = Variable<String>(cityName);
    map['temperature_c'] = Variable<double>(temperatureC);
    map['weather_code'] = Variable<int>(weatherCode);
    map['temp_min_c'] = Variable<double>(tempMinC);
    map['temp_max_c'] = Variable<double>(tempMaxC);
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  WeatherCacheCompanion toCompanion(bool nullToAbsent) {
    return WeatherCacheCompanion(
      id: Value(id),
      latitude: Value(latitude),
      longitude: Value(longitude),
      cityName: Value(cityName),
      temperatureC: Value(temperatureC),
      weatherCode: Value(weatherCode),
      tempMinC: Value(tempMinC),
      tempMaxC: Value(tempMaxC),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory WeatherCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeatherCacheRow(
      id: serializer.fromJson<int>(json['id']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      cityName: serializer.fromJson<String>(json['cityName']),
      temperatureC: serializer.fromJson<double>(json['temperatureC']),
      weatherCode: serializer.fromJson<int>(json['weatherCode']),
      tempMinC: serializer.fromJson<double>(json['tempMinC']),
      tempMaxC: serializer.fromJson<double>(json['tempMaxC']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'cityName': serializer.toJson<String>(cityName),
      'temperatureC': serializer.toJson<double>(temperatureC),
      'weatherCode': serializer.toJson<int>(weatherCode),
      'tempMinC': serializer.toJson<double>(tempMinC),
      'tempMaxC': serializer.toJson<double>(tempMaxC),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  WeatherCacheRow copyWith({
    int? id,
    double? latitude,
    double? longitude,
    String? cityName,
    double? temperatureC,
    int? weatherCode,
    double? tempMinC,
    double? tempMaxC,
    int? fetchedAt,
  }) => WeatherCacheRow(
    id: id ?? this.id,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    cityName: cityName ?? this.cityName,
    temperatureC: temperatureC ?? this.temperatureC,
    weatherCode: weatherCode ?? this.weatherCode,
    tempMinC: tempMinC ?? this.tempMinC,
    tempMaxC: tempMaxC ?? this.tempMaxC,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  WeatherCacheRow copyWithCompanion(WeatherCacheCompanion data) {
    return WeatherCacheRow(
      id: data.id.present ? data.id.value : this.id,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      cityName: data.cityName.present ? data.cityName.value : this.cityName,
      temperatureC: data.temperatureC.present
          ? data.temperatureC.value
          : this.temperatureC,
      weatherCode: data.weatherCode.present
          ? data.weatherCode.value
          : this.weatherCode,
      tempMinC: data.tempMinC.present ? data.tempMinC.value : this.tempMinC,
      tempMaxC: data.tempMaxC.present ? data.tempMaxC.value : this.tempMaxC,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeatherCacheRow(')
          ..write('id: $id, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('cityName: $cityName, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('weatherCode: $weatherCode, ')
          ..write('tempMinC: $tempMinC, ')
          ..write('tempMaxC: $tempMaxC, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    latitude,
    longitude,
    cityName,
    temperatureC,
    weatherCode,
    tempMinC,
    tempMaxC,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeatherCacheRow &&
          other.id == this.id &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.cityName == this.cityName &&
          other.temperatureC == this.temperatureC &&
          other.weatherCode == this.weatherCode &&
          other.tempMinC == this.tempMinC &&
          other.tempMaxC == this.tempMaxC &&
          other.fetchedAt == this.fetchedAt);
}

class WeatherCacheCompanion extends UpdateCompanion<WeatherCacheRow> {
  final Value<int> id;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> cityName;
  final Value<double> temperatureC;
  final Value<int> weatherCode;
  final Value<double> tempMinC;
  final Value<double> tempMaxC;
  final Value<int> fetchedAt;
  const WeatherCacheCompanion({
    this.id = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.cityName = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.weatherCode = const Value.absent(),
    this.tempMinC = const Value.absent(),
    this.tempMaxC = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  WeatherCacheCompanion.insert({
    this.id = const Value.absent(),
    required double latitude,
    required double longitude,
    required String cityName,
    required double temperatureC,
    required int weatherCode,
    required double tempMinC,
    required double tempMaxC,
    required int fetchedAt,
  }) : latitude = Value(latitude),
       longitude = Value(longitude),
       cityName = Value(cityName),
       temperatureC = Value(temperatureC),
       weatherCode = Value(weatherCode),
       tempMinC = Value(tempMinC),
       tempMaxC = Value(tempMaxC),
       fetchedAt = Value(fetchedAt);
  static Insertable<WeatherCacheRow> custom({
    Expression<int>? id,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? cityName,
    Expression<double>? temperatureC,
    Expression<int>? weatherCode,
    Expression<double>? tempMinC,
    Expression<double>? tempMaxC,
    Expression<int>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (cityName != null) 'city_name': cityName,
      if (temperatureC != null) 'temperature_c': temperatureC,
      if (weatherCode != null) 'weather_code': weatherCode,
      if (tempMinC != null) 'temp_min_c': tempMinC,
      if (tempMaxC != null) 'temp_max_c': tempMaxC,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  WeatherCacheCompanion copyWith({
    Value<int>? id,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String>? cityName,
    Value<double>? temperatureC,
    Value<int>? weatherCode,
    Value<double>? tempMinC,
    Value<double>? tempMaxC,
    Value<int>? fetchedAt,
  }) {
    return WeatherCacheCompanion(
      id: id ?? this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityName: cityName ?? this.cityName,
      temperatureC: temperatureC ?? this.temperatureC,
      weatherCode: weatherCode ?? this.weatherCode,
      tempMinC: tempMinC ?? this.tempMinC,
      tempMaxC: tempMaxC ?? this.tempMaxC,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (cityName.present) {
      map['city_name'] = Variable<String>(cityName.value);
    }
    if (temperatureC.present) {
      map['temperature_c'] = Variable<double>(temperatureC.value);
    }
    if (weatherCode.present) {
      map['weather_code'] = Variable<int>(weatherCode.value);
    }
    if (tempMinC.present) {
      map['temp_min_c'] = Variable<double>(tempMinC.value);
    }
    if (tempMaxC.present) {
      map['temp_max_c'] = Variable<double>(tempMaxC.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeatherCacheCompanion(')
          ..write('id: $id, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('cityName: $cityName, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('weatherCode: $weatherCode, ')
          ..write('tempMinC: $tempMinC, ')
          ..write('tempMaxC: $tempMaxC, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _localeCodeMeta = const VerificationMeta(
    'localeCode',
  );
  @override
  late final GeneratedColumn<String> localeCode = GeneratedColumn<String>(
    'locale_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fr'),
  );
  static const VerificationMeta _firstDayOfWeekMeta = const VerificationMeta(
    'firstDayOfWeek',
  );
  @override
  late final GeneratedColumn<int> firstDayOfWeek = GeneratedColumn<int>(
    'first_day_of_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _weekendDaysJsonMeta = const VerificationMeta(
    'weekendDaysJson',
  );
  @override
  late final GeneratedColumn<String> weekendDaysJson = GeneratedColumn<String>(
    'weekend_days_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[6,7]'),
  );
  static const VerificationMeta _showWeekNumbersMeta = const VerificationMeta(
    'showWeekNumbers',
  );
  @override
  late final GeneratedColumn<bool> showWeekNumbers = GeneratedColumn<bool>(
    'show_week_numbers',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_week_numbers" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _showImportantDatesInMonthMeta =
      const VerificationMeta('showImportantDatesInMonth');
  @override
  late final GeneratedColumn<bool> showImportantDatesInMonth =
      GeneratedColumn<bool>(
        'show_important_dates_in_month',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("show_important_dates_in_month" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _lockTimezoneMeta = const VerificationMeta(
    'lockTimezone',
  );
  @override
  late final GeneratedColumn<bool> lockTimezone = GeneratedColumn<bool>(
    'lock_timezone',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("lock_timezone" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lockedTimezoneIdMeta = const VerificationMeta(
    'lockedTimezoneId',
  );
  @override
  late final GeneratedColumn<String> lockedTimezoneId = GeneratedColumn<String>(
    'locked_timezone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultReminderMinutesMeta =
      const VerificationMeta('defaultReminderMinutes');
  @override
  late final GeneratedColumn<int> defaultReminderMinutes = GeneratedColumn<int>(
    'default_reminder_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _allDayReminderMinutesMeta =
      const VerificationMeta('allDayReminderMinutes');
  @override
  late final GeneratedColumn<int> allDayReminderMinutes = GeneratedColumn<int>(
    'all_day_reminder_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(540),
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _contactsSyncEnabledMeta =
      const VerificationMeta('contactsSyncEnabled');
  @override
  late final GeneratedColumn<bool> contactsSyncEnabled = GeneratedColumn<bool>(
    'contacts_sync_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("contacts_sync_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _holidayCountryCodeMeta =
      const VerificationMeta('holidayCountryCode');
  @override
  late final GeneratedColumn<String> holidayCountryCode =
      GeneratedColumn<String>(
        'holiday_country_code',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('FR'),
      );
  static const VerificationMeta _holidaysEnabledMeta = const VerificationMeta(
    'holidaysEnabled',
  );
  @override
  late final GeneratedColumn<bool> holidaysEnabled = GeneratedColumn<bool>(
    'holidays_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("holidays_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showIgnoredEventsMeta = const VerificationMeta(
    'showIgnoredEvents',
  );
  @override
  late final GeneratedColumn<bool> showIgnoredEvents = GeneratedColumn<bool>(
    'show_ignored_events',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_ignored_events" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showTasksInCalendarMeta =
      const VerificationMeta('showTasksInCalendar');
  @override
  late final GeneratedColumn<bool> showTasksInCalendar = GeneratedColumn<bool>(
    'show_tasks_in_calendar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_tasks_in_calendar" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showNotesInCalendarMeta =
      const VerificationMeta('showNotesInCalendar');
  @override
  late final GeneratedColumn<bool> showNotesInCalendar = GeneratedColumn<bool>(
    'show_notes_in_calendar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_notes_in_calendar" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _weatherUseGpsMeta = const VerificationMeta(
    'weatherUseGps',
  );
  @override
  late final GeneratedColumn<bool> weatherUseGps = GeneratedColumn<bool>(
    'weather_use_gps',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("weather_use_gps" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _weatherManualCityMeta = const VerificationMeta(
    'weatherManualCity',
  );
  @override
  late final GeneratedColumn<String> weatherManualCity =
      GeneratedColumn<String>(
        'weather_manual_city',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _weatherManualLatMeta = const VerificationMeta(
    'weatherManualLat',
  );
  @override
  late final GeneratedColumn<double> weatherManualLat = GeneratedColumn<double>(
    'weather_manual_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weatherManualLonMeta = const VerificationMeta(
    'weatherManualLon',
  );
  @override
  late final GeneratedColumn<double> weatherManualLon = GeneratedColumn<double>(
    'weather_manual_lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weatherUnitMeta = const VerificationMeta(
    'weatherUnit',
  );
  @override
  late final GeneratedColumn<String> weatherUnit = GeneratedColumn<String>(
    'weather_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('celsius'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeMode,
    localeCode,
    firstDayOfWeek,
    weekendDaysJson,
    showWeekNumbers,
    showImportantDatesInMonth,
    lockTimezone,
    lockedTimezoneId,
    defaultReminderMinutes,
    allDayReminderMinutes,
    notificationsEnabled,
    contactsSyncEnabled,
    holidayCountryCode,
    holidaysEnabled,
    showIgnoredEvents,
    showTasksInCalendar,
    showNotesInCalendar,
    weatherUseGps,
    weatherManualCity,
    weatherManualLat,
    weatherManualLon,
    weatherUnit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('locale_code')) {
      context.handle(
        _localeCodeMeta,
        localeCode.isAcceptableOrUnknown(data['locale_code']!, _localeCodeMeta),
      );
    }
    if (data.containsKey('first_day_of_week')) {
      context.handle(
        _firstDayOfWeekMeta,
        firstDayOfWeek.isAcceptableOrUnknown(
          data['first_day_of_week']!,
          _firstDayOfWeekMeta,
        ),
      );
    }
    if (data.containsKey('weekend_days_json')) {
      context.handle(
        _weekendDaysJsonMeta,
        weekendDaysJson.isAcceptableOrUnknown(
          data['weekend_days_json']!,
          _weekendDaysJsonMeta,
        ),
      );
    }
    if (data.containsKey('show_week_numbers')) {
      context.handle(
        _showWeekNumbersMeta,
        showWeekNumbers.isAcceptableOrUnknown(
          data['show_week_numbers']!,
          _showWeekNumbersMeta,
        ),
      );
    }
    if (data.containsKey('show_important_dates_in_month')) {
      context.handle(
        _showImportantDatesInMonthMeta,
        showImportantDatesInMonth.isAcceptableOrUnknown(
          data['show_important_dates_in_month']!,
          _showImportantDatesInMonthMeta,
        ),
      );
    }
    if (data.containsKey('lock_timezone')) {
      context.handle(
        _lockTimezoneMeta,
        lockTimezone.isAcceptableOrUnknown(
          data['lock_timezone']!,
          _lockTimezoneMeta,
        ),
      );
    }
    if (data.containsKey('locked_timezone_id')) {
      context.handle(
        _lockedTimezoneIdMeta,
        lockedTimezoneId.isAcceptableOrUnknown(
          data['locked_timezone_id']!,
          _lockedTimezoneIdMeta,
        ),
      );
    }
    if (data.containsKey('default_reminder_minutes')) {
      context.handle(
        _defaultReminderMinutesMeta,
        defaultReminderMinutes.isAcceptableOrUnknown(
          data['default_reminder_minutes']!,
          _defaultReminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('all_day_reminder_minutes')) {
      context.handle(
        _allDayReminderMinutesMeta,
        allDayReminderMinutes.isAcceptableOrUnknown(
          data['all_day_reminder_minutes']!,
          _allDayReminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('contacts_sync_enabled')) {
      context.handle(
        _contactsSyncEnabledMeta,
        contactsSyncEnabled.isAcceptableOrUnknown(
          data['contacts_sync_enabled']!,
          _contactsSyncEnabledMeta,
        ),
      );
    }
    if (data.containsKey('holiday_country_code')) {
      context.handle(
        _holidayCountryCodeMeta,
        holidayCountryCode.isAcceptableOrUnknown(
          data['holiday_country_code']!,
          _holidayCountryCodeMeta,
        ),
      );
    }
    if (data.containsKey('holidays_enabled')) {
      context.handle(
        _holidaysEnabledMeta,
        holidaysEnabled.isAcceptableOrUnknown(
          data['holidays_enabled']!,
          _holidaysEnabledMeta,
        ),
      );
    }
    if (data.containsKey('show_ignored_events')) {
      context.handle(
        _showIgnoredEventsMeta,
        showIgnoredEvents.isAcceptableOrUnknown(
          data['show_ignored_events']!,
          _showIgnoredEventsMeta,
        ),
      );
    }
    if (data.containsKey('show_tasks_in_calendar')) {
      context.handle(
        _showTasksInCalendarMeta,
        showTasksInCalendar.isAcceptableOrUnknown(
          data['show_tasks_in_calendar']!,
          _showTasksInCalendarMeta,
        ),
      );
    }
    if (data.containsKey('show_notes_in_calendar')) {
      context.handle(
        _showNotesInCalendarMeta,
        showNotesInCalendar.isAcceptableOrUnknown(
          data['show_notes_in_calendar']!,
          _showNotesInCalendarMeta,
        ),
      );
    }
    if (data.containsKey('weather_use_gps')) {
      context.handle(
        _weatherUseGpsMeta,
        weatherUseGps.isAcceptableOrUnknown(
          data['weather_use_gps']!,
          _weatherUseGpsMeta,
        ),
      );
    }
    if (data.containsKey('weather_manual_city')) {
      context.handle(
        _weatherManualCityMeta,
        weatherManualCity.isAcceptableOrUnknown(
          data['weather_manual_city']!,
          _weatherManualCityMeta,
        ),
      );
    }
    if (data.containsKey('weather_manual_lat')) {
      context.handle(
        _weatherManualLatMeta,
        weatherManualLat.isAcceptableOrUnknown(
          data['weather_manual_lat']!,
          _weatherManualLatMeta,
        ),
      );
    }
    if (data.containsKey('weather_manual_lon')) {
      context.handle(
        _weatherManualLonMeta,
        weatherManualLon.isAcceptableOrUnknown(
          data['weather_manual_lon']!,
          _weatherManualLonMeta,
        ),
      );
    }
    if (data.containsKey('weather_unit')) {
      context.handle(
        _weatherUnitMeta,
        weatherUnit.isAcceptableOrUnknown(
          data['weather_unit']!,
          _weatherUnitMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      localeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale_code'],
      )!,
      firstDayOfWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_day_of_week'],
      )!,
      weekendDaysJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekend_days_json'],
      )!,
      showWeekNumbers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_week_numbers'],
      )!,
      showImportantDatesInMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_important_dates_in_month'],
      )!,
      lockTimezone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}lock_timezone'],
      )!,
      lockedTimezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locked_timezone_id'],
      ),
      defaultReminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_reminder_minutes'],
      )!,
      allDayReminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}all_day_reminder_minutes'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      contactsSyncEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}contacts_sync_enabled'],
      )!,
      holidayCountryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}holiday_country_code'],
      )!,
      holidaysEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}holidays_enabled'],
      )!,
      showIgnoredEvents: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_ignored_events'],
      )!,
      showTasksInCalendar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_tasks_in_calendar'],
      )!,
      showNotesInCalendar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_notes_in_calendar'],
      )!,
      weatherUseGps: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}weather_use_gps'],
      )!,
      weatherManualCity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weather_manual_city'],
      ),
      weatherManualLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weather_manual_lat'],
      ),
      weatherManualLon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weather_manual_lon'],
      ),
      weatherUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weather_unit'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  /// Singleton primary key (`1`).
  final int id;

  /// Theme mode: `system`, `light`, or `dark`.
  final String themeMode;

  /// UI locale code: `fr` or `en`.
  final String localeCode;

  /// First day of week (`1` = Monday, `6` = Saturday, `7` = Sunday).
  final int firstDayOfWeek;

  /// JSON array of ISO weekday integers considered weekend days (default `[6,7]`).
  final String weekendDaysJson;

  /// Whether ISO week numbers are displayed in month view.
  final bool showWeekNumbers;

  /// Whether important dates and holidays are highlighted in month view.
  final bool showImportantDatesInMonth;

  /// Whether events are displayed in a locked timezone instead of local device timezone.
  final bool lockTimezone;

  /// Optional locked IANA timezone identifier.
  final String? lockedTimezoneId;

  /// Default reminder offset in minutes for timed events.
  final int defaultReminderMinutes;

  /// Default reminder offset in minutes for all-day events (`540` = 09:00 same day).
  final int allDayReminderMinutes;

  /// Global local notifications toggle.
  final bool notificationsEnabled;

  /// Contacts birthdays and attendee enrichment toggle.
  final bool contactsSyncEnabled;

  /// Country code for national holidays (default `'FR'`).
  final String holidayCountryCode;

  /// Whether public holidays are displayed.
  final bool holidaysEnabled;

  /// Whether ignored/declined events remain visible.
  final bool showIgnoredEvents;

  /// Whether due tasks are shown in calendar views.
  final bool showTasksInCalendar;

  /// Whether notes with reminders/linked dates are shown in calendar views.
  final bool showNotesInCalendar;

  /// Whether weather uses GPS location (`true`) or a manual city (`false`).
  final bool weatherUseGps;

  /// Optional manual weather city name.
  final String? weatherManualCity;

  /// Optional manual weather latitude.
  final double? weatherManualLat;

  /// Optional manual weather longitude.
  final double? weatherManualLon;

  /// Temperature unit: `celsius` or `fahrenheit`.
  final String weatherUnit;
  const AppSettingsRow({
    required this.id,
    required this.themeMode,
    required this.localeCode,
    required this.firstDayOfWeek,
    required this.weekendDaysJson,
    required this.showWeekNumbers,
    required this.showImportantDatesInMonth,
    required this.lockTimezone,
    this.lockedTimezoneId,
    required this.defaultReminderMinutes,
    required this.allDayReminderMinutes,
    required this.notificationsEnabled,
    required this.contactsSyncEnabled,
    required this.holidayCountryCode,
    required this.holidaysEnabled,
    required this.showIgnoredEvents,
    required this.showTasksInCalendar,
    required this.showNotesInCalendar,
    required this.weatherUseGps,
    this.weatherManualCity,
    this.weatherManualLat,
    this.weatherManualLon,
    required this.weatherUnit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme_mode'] = Variable<String>(themeMode);
    map['locale_code'] = Variable<String>(localeCode);
    map['first_day_of_week'] = Variable<int>(firstDayOfWeek);
    map['weekend_days_json'] = Variable<String>(weekendDaysJson);
    map['show_week_numbers'] = Variable<bool>(showWeekNumbers);
    map['show_important_dates_in_month'] = Variable<bool>(
      showImportantDatesInMonth,
    );
    map['lock_timezone'] = Variable<bool>(lockTimezone);
    if (!nullToAbsent || lockedTimezoneId != null) {
      map['locked_timezone_id'] = Variable<String>(lockedTimezoneId);
    }
    map['default_reminder_minutes'] = Variable<int>(defaultReminderMinutes);
    map['all_day_reminder_minutes'] = Variable<int>(allDayReminderMinutes);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['contacts_sync_enabled'] = Variable<bool>(contactsSyncEnabled);
    map['holiday_country_code'] = Variable<String>(holidayCountryCode);
    map['holidays_enabled'] = Variable<bool>(holidaysEnabled);
    map['show_ignored_events'] = Variable<bool>(showIgnoredEvents);
    map['show_tasks_in_calendar'] = Variable<bool>(showTasksInCalendar);
    map['show_notes_in_calendar'] = Variable<bool>(showNotesInCalendar);
    map['weather_use_gps'] = Variable<bool>(weatherUseGps);
    if (!nullToAbsent || weatherManualCity != null) {
      map['weather_manual_city'] = Variable<String>(weatherManualCity);
    }
    if (!nullToAbsent || weatherManualLat != null) {
      map['weather_manual_lat'] = Variable<double>(weatherManualLat);
    }
    if (!nullToAbsent || weatherManualLon != null) {
      map['weather_manual_lon'] = Variable<double>(weatherManualLon);
    }
    map['weather_unit'] = Variable<String>(weatherUnit);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      localeCode: Value(localeCode),
      firstDayOfWeek: Value(firstDayOfWeek),
      weekendDaysJson: Value(weekendDaysJson),
      showWeekNumbers: Value(showWeekNumbers),
      showImportantDatesInMonth: Value(showImportantDatesInMonth),
      lockTimezone: Value(lockTimezone),
      lockedTimezoneId: lockedTimezoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(lockedTimezoneId),
      defaultReminderMinutes: Value(defaultReminderMinutes),
      allDayReminderMinutes: Value(allDayReminderMinutes),
      notificationsEnabled: Value(notificationsEnabled),
      contactsSyncEnabled: Value(contactsSyncEnabled),
      holidayCountryCode: Value(holidayCountryCode),
      holidaysEnabled: Value(holidaysEnabled),
      showIgnoredEvents: Value(showIgnoredEvents),
      showTasksInCalendar: Value(showTasksInCalendar),
      showNotesInCalendar: Value(showNotesInCalendar),
      weatherUseGps: Value(weatherUseGps),
      weatherManualCity: weatherManualCity == null && nullToAbsent
          ? const Value.absent()
          : Value(weatherManualCity),
      weatherManualLat: weatherManualLat == null && nullToAbsent
          ? const Value.absent()
          : Value(weatherManualLat),
      weatherManualLon: weatherManualLon == null && nullToAbsent
          ? const Value.absent()
          : Value(weatherManualLon),
      weatherUnit: Value(weatherUnit),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      localeCode: serializer.fromJson<String>(json['localeCode']),
      firstDayOfWeek: serializer.fromJson<int>(json['firstDayOfWeek']),
      weekendDaysJson: serializer.fromJson<String>(json['weekendDaysJson']),
      showWeekNumbers: serializer.fromJson<bool>(json['showWeekNumbers']),
      showImportantDatesInMonth: serializer.fromJson<bool>(
        json['showImportantDatesInMonth'],
      ),
      lockTimezone: serializer.fromJson<bool>(json['lockTimezone']),
      lockedTimezoneId: serializer.fromJson<String?>(json['lockedTimezoneId']),
      defaultReminderMinutes: serializer.fromJson<int>(
        json['defaultReminderMinutes'],
      ),
      allDayReminderMinutes: serializer.fromJson<int>(
        json['allDayReminderMinutes'],
      ),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      contactsSyncEnabled: serializer.fromJson<bool>(
        json['contactsSyncEnabled'],
      ),
      holidayCountryCode: serializer.fromJson<String>(
        json['holidayCountryCode'],
      ),
      holidaysEnabled: serializer.fromJson<bool>(json['holidaysEnabled']),
      showIgnoredEvents: serializer.fromJson<bool>(json['showIgnoredEvents']),
      showTasksInCalendar: serializer.fromJson<bool>(
        json['showTasksInCalendar'],
      ),
      showNotesInCalendar: serializer.fromJson<bool>(
        json['showNotesInCalendar'],
      ),
      weatherUseGps: serializer.fromJson<bool>(json['weatherUseGps']),
      weatherManualCity: serializer.fromJson<String?>(
        json['weatherManualCity'],
      ),
      weatherManualLat: serializer.fromJson<double?>(json['weatherManualLat']),
      weatherManualLon: serializer.fromJson<double?>(json['weatherManualLon']),
      weatherUnit: serializer.fromJson<String>(json['weatherUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeMode': serializer.toJson<String>(themeMode),
      'localeCode': serializer.toJson<String>(localeCode),
      'firstDayOfWeek': serializer.toJson<int>(firstDayOfWeek),
      'weekendDaysJson': serializer.toJson<String>(weekendDaysJson),
      'showWeekNumbers': serializer.toJson<bool>(showWeekNumbers),
      'showImportantDatesInMonth': serializer.toJson<bool>(
        showImportantDatesInMonth,
      ),
      'lockTimezone': serializer.toJson<bool>(lockTimezone),
      'lockedTimezoneId': serializer.toJson<String?>(lockedTimezoneId),
      'defaultReminderMinutes': serializer.toJson<int>(defaultReminderMinutes),
      'allDayReminderMinutes': serializer.toJson<int>(allDayReminderMinutes),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'contactsSyncEnabled': serializer.toJson<bool>(contactsSyncEnabled),
      'holidayCountryCode': serializer.toJson<String>(holidayCountryCode),
      'holidaysEnabled': serializer.toJson<bool>(holidaysEnabled),
      'showIgnoredEvents': serializer.toJson<bool>(showIgnoredEvents),
      'showTasksInCalendar': serializer.toJson<bool>(showTasksInCalendar),
      'showNotesInCalendar': serializer.toJson<bool>(showNotesInCalendar),
      'weatherUseGps': serializer.toJson<bool>(weatherUseGps),
      'weatherManualCity': serializer.toJson<String?>(weatherManualCity),
      'weatherManualLat': serializer.toJson<double?>(weatherManualLat),
      'weatherManualLon': serializer.toJson<double?>(weatherManualLon),
      'weatherUnit': serializer.toJson<String>(weatherUnit),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    String? themeMode,
    String? localeCode,
    int? firstDayOfWeek,
    String? weekendDaysJson,
    bool? showWeekNumbers,
    bool? showImportantDatesInMonth,
    bool? lockTimezone,
    Value<String?> lockedTimezoneId = const Value.absent(),
    int? defaultReminderMinutes,
    int? allDayReminderMinutes,
    bool? notificationsEnabled,
    bool? contactsSyncEnabled,
    String? holidayCountryCode,
    bool? holidaysEnabled,
    bool? showIgnoredEvents,
    bool? showTasksInCalendar,
    bool? showNotesInCalendar,
    bool? weatherUseGps,
    Value<String?> weatherManualCity = const Value.absent(),
    Value<double?> weatherManualLat = const Value.absent(),
    Value<double?> weatherManualLon = const Value.absent(),
    String? weatherUnit,
  }) => AppSettingsRow(
    id: id ?? this.id,
    themeMode: themeMode ?? this.themeMode,
    localeCode: localeCode ?? this.localeCode,
    firstDayOfWeek: firstDayOfWeek ?? this.firstDayOfWeek,
    weekendDaysJson: weekendDaysJson ?? this.weekendDaysJson,
    showWeekNumbers: showWeekNumbers ?? this.showWeekNumbers,
    showImportantDatesInMonth:
        showImportantDatesInMonth ?? this.showImportantDatesInMonth,
    lockTimezone: lockTimezone ?? this.lockTimezone,
    lockedTimezoneId: lockedTimezoneId.present
        ? lockedTimezoneId.value
        : this.lockedTimezoneId,
    defaultReminderMinutes:
        defaultReminderMinutes ?? this.defaultReminderMinutes,
    allDayReminderMinutes: allDayReminderMinutes ?? this.allDayReminderMinutes,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    contactsSyncEnabled: contactsSyncEnabled ?? this.contactsSyncEnabled,
    holidayCountryCode: holidayCountryCode ?? this.holidayCountryCode,
    holidaysEnabled: holidaysEnabled ?? this.holidaysEnabled,
    showIgnoredEvents: showIgnoredEvents ?? this.showIgnoredEvents,
    showTasksInCalendar: showTasksInCalendar ?? this.showTasksInCalendar,
    showNotesInCalendar: showNotesInCalendar ?? this.showNotesInCalendar,
    weatherUseGps: weatherUseGps ?? this.weatherUseGps,
    weatherManualCity: weatherManualCity.present
        ? weatherManualCity.value
        : this.weatherManualCity,
    weatherManualLat: weatherManualLat.present
        ? weatherManualLat.value
        : this.weatherManualLat,
    weatherManualLon: weatherManualLon.present
        ? weatherManualLon.value
        : this.weatherManualLon,
    weatherUnit: weatherUnit ?? this.weatherUnit,
  );
  AppSettingsRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      localeCode: data.localeCode.present
          ? data.localeCode.value
          : this.localeCode,
      firstDayOfWeek: data.firstDayOfWeek.present
          ? data.firstDayOfWeek.value
          : this.firstDayOfWeek,
      weekendDaysJson: data.weekendDaysJson.present
          ? data.weekendDaysJson.value
          : this.weekendDaysJson,
      showWeekNumbers: data.showWeekNumbers.present
          ? data.showWeekNumbers.value
          : this.showWeekNumbers,
      showImportantDatesInMonth: data.showImportantDatesInMonth.present
          ? data.showImportantDatesInMonth.value
          : this.showImportantDatesInMonth,
      lockTimezone: data.lockTimezone.present
          ? data.lockTimezone.value
          : this.lockTimezone,
      lockedTimezoneId: data.lockedTimezoneId.present
          ? data.lockedTimezoneId.value
          : this.lockedTimezoneId,
      defaultReminderMinutes: data.defaultReminderMinutes.present
          ? data.defaultReminderMinutes.value
          : this.defaultReminderMinutes,
      allDayReminderMinutes: data.allDayReminderMinutes.present
          ? data.allDayReminderMinutes.value
          : this.allDayReminderMinutes,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      contactsSyncEnabled: data.contactsSyncEnabled.present
          ? data.contactsSyncEnabled.value
          : this.contactsSyncEnabled,
      holidayCountryCode: data.holidayCountryCode.present
          ? data.holidayCountryCode.value
          : this.holidayCountryCode,
      holidaysEnabled: data.holidaysEnabled.present
          ? data.holidaysEnabled.value
          : this.holidaysEnabled,
      showIgnoredEvents: data.showIgnoredEvents.present
          ? data.showIgnoredEvents.value
          : this.showIgnoredEvents,
      showTasksInCalendar: data.showTasksInCalendar.present
          ? data.showTasksInCalendar.value
          : this.showTasksInCalendar,
      showNotesInCalendar: data.showNotesInCalendar.present
          ? data.showNotesInCalendar.value
          : this.showNotesInCalendar,
      weatherUseGps: data.weatherUseGps.present
          ? data.weatherUseGps.value
          : this.weatherUseGps,
      weatherManualCity: data.weatherManualCity.present
          ? data.weatherManualCity.value
          : this.weatherManualCity,
      weatherManualLat: data.weatherManualLat.present
          ? data.weatherManualLat.value
          : this.weatherManualLat,
      weatherManualLon: data.weatherManualLon.present
          ? data.weatherManualLon.value
          : this.weatherManualLon,
      weatherUnit: data.weatherUnit.present
          ? data.weatherUnit.value
          : this.weatherUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('localeCode: $localeCode, ')
          ..write('firstDayOfWeek: $firstDayOfWeek, ')
          ..write('weekendDaysJson: $weekendDaysJson, ')
          ..write('showWeekNumbers: $showWeekNumbers, ')
          ..write('showImportantDatesInMonth: $showImportantDatesInMonth, ')
          ..write('lockTimezone: $lockTimezone, ')
          ..write('lockedTimezoneId: $lockedTimezoneId, ')
          ..write('defaultReminderMinutes: $defaultReminderMinutes, ')
          ..write('allDayReminderMinutes: $allDayReminderMinutes, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('contactsSyncEnabled: $contactsSyncEnabled, ')
          ..write('holidayCountryCode: $holidayCountryCode, ')
          ..write('holidaysEnabled: $holidaysEnabled, ')
          ..write('showIgnoredEvents: $showIgnoredEvents, ')
          ..write('showTasksInCalendar: $showTasksInCalendar, ')
          ..write('showNotesInCalendar: $showNotesInCalendar, ')
          ..write('weatherUseGps: $weatherUseGps, ')
          ..write('weatherManualCity: $weatherManualCity, ')
          ..write('weatherManualLat: $weatherManualLat, ')
          ..write('weatherManualLon: $weatherManualLon, ')
          ..write('weatherUnit: $weatherUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    themeMode,
    localeCode,
    firstDayOfWeek,
    weekendDaysJson,
    showWeekNumbers,
    showImportantDatesInMonth,
    lockTimezone,
    lockedTimezoneId,
    defaultReminderMinutes,
    allDayReminderMinutes,
    notificationsEnabled,
    contactsSyncEnabled,
    holidayCountryCode,
    holidaysEnabled,
    showIgnoredEvents,
    showTasksInCalendar,
    showNotesInCalendar,
    weatherUseGps,
    weatherManualCity,
    weatherManualLat,
    weatherManualLon,
    weatherUnit,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.themeMode == this.themeMode &&
          other.localeCode == this.localeCode &&
          other.firstDayOfWeek == this.firstDayOfWeek &&
          other.weekendDaysJson == this.weekendDaysJson &&
          other.showWeekNumbers == this.showWeekNumbers &&
          other.showImportantDatesInMonth == this.showImportantDatesInMonth &&
          other.lockTimezone == this.lockTimezone &&
          other.lockedTimezoneId == this.lockedTimezoneId &&
          other.defaultReminderMinutes == this.defaultReminderMinutes &&
          other.allDayReminderMinutes == this.allDayReminderMinutes &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.contactsSyncEnabled == this.contactsSyncEnabled &&
          other.holidayCountryCode == this.holidayCountryCode &&
          other.holidaysEnabled == this.holidaysEnabled &&
          other.showIgnoredEvents == this.showIgnoredEvents &&
          other.showTasksInCalendar == this.showTasksInCalendar &&
          other.showNotesInCalendar == this.showNotesInCalendar &&
          other.weatherUseGps == this.weatherUseGps &&
          other.weatherManualCity == this.weatherManualCity &&
          other.weatherManualLat == this.weatherManualLat &&
          other.weatherManualLon == this.weatherManualLon &&
          other.weatherUnit == this.weatherUnit);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> themeMode;
  final Value<String> localeCode;
  final Value<int> firstDayOfWeek;
  final Value<String> weekendDaysJson;
  final Value<bool> showWeekNumbers;
  final Value<bool> showImportantDatesInMonth;
  final Value<bool> lockTimezone;
  final Value<String?> lockedTimezoneId;
  final Value<int> defaultReminderMinutes;
  final Value<int> allDayReminderMinutes;
  final Value<bool> notificationsEnabled;
  final Value<bool> contactsSyncEnabled;
  final Value<String> holidayCountryCode;
  final Value<bool> holidaysEnabled;
  final Value<bool> showIgnoredEvents;
  final Value<bool> showTasksInCalendar;
  final Value<bool> showNotesInCalendar;
  final Value<bool> weatherUseGps;
  final Value<String?> weatherManualCity;
  final Value<double?> weatherManualLat;
  final Value<double?> weatherManualLon;
  final Value<String> weatherUnit;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.localeCode = const Value.absent(),
    this.firstDayOfWeek = const Value.absent(),
    this.weekendDaysJson = const Value.absent(),
    this.showWeekNumbers = const Value.absent(),
    this.showImportantDatesInMonth = const Value.absent(),
    this.lockTimezone = const Value.absent(),
    this.lockedTimezoneId = const Value.absent(),
    this.defaultReminderMinutes = const Value.absent(),
    this.allDayReminderMinutes = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.contactsSyncEnabled = const Value.absent(),
    this.holidayCountryCode = const Value.absent(),
    this.holidaysEnabled = const Value.absent(),
    this.showIgnoredEvents = const Value.absent(),
    this.showTasksInCalendar = const Value.absent(),
    this.showNotesInCalendar = const Value.absent(),
    this.weatherUseGps = const Value.absent(),
    this.weatherManualCity = const Value.absent(),
    this.weatherManualLat = const Value.absent(),
    this.weatherManualLon = const Value.absent(),
    this.weatherUnit = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.localeCode = const Value.absent(),
    this.firstDayOfWeek = const Value.absent(),
    this.weekendDaysJson = const Value.absent(),
    this.showWeekNumbers = const Value.absent(),
    this.showImportantDatesInMonth = const Value.absent(),
    this.lockTimezone = const Value.absent(),
    this.lockedTimezoneId = const Value.absent(),
    this.defaultReminderMinutes = const Value.absent(),
    this.allDayReminderMinutes = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.contactsSyncEnabled = const Value.absent(),
    this.holidayCountryCode = const Value.absent(),
    this.holidaysEnabled = const Value.absent(),
    this.showIgnoredEvents = const Value.absent(),
    this.showTasksInCalendar = const Value.absent(),
    this.showNotesInCalendar = const Value.absent(),
    this.weatherUseGps = const Value.absent(),
    this.weatherManualCity = const Value.absent(),
    this.weatherManualLat = const Value.absent(),
    this.weatherManualLon = const Value.absent(),
    this.weatherUnit = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? themeMode,
    Expression<String>? localeCode,
    Expression<int>? firstDayOfWeek,
    Expression<String>? weekendDaysJson,
    Expression<bool>? showWeekNumbers,
    Expression<bool>? showImportantDatesInMonth,
    Expression<bool>? lockTimezone,
    Expression<String>? lockedTimezoneId,
    Expression<int>? defaultReminderMinutes,
    Expression<int>? allDayReminderMinutes,
    Expression<bool>? notificationsEnabled,
    Expression<bool>? contactsSyncEnabled,
    Expression<String>? holidayCountryCode,
    Expression<bool>? holidaysEnabled,
    Expression<bool>? showIgnoredEvents,
    Expression<bool>? showTasksInCalendar,
    Expression<bool>? showNotesInCalendar,
    Expression<bool>? weatherUseGps,
    Expression<String>? weatherManualCity,
    Expression<double>? weatherManualLat,
    Expression<double>? weatherManualLon,
    Expression<String>? weatherUnit,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeMode != null) 'theme_mode': themeMode,
      if (localeCode != null) 'locale_code': localeCode,
      if (firstDayOfWeek != null) 'first_day_of_week': firstDayOfWeek,
      if (weekendDaysJson != null) 'weekend_days_json': weekendDaysJson,
      if (showWeekNumbers != null) 'show_week_numbers': showWeekNumbers,
      if (showImportantDatesInMonth != null)
        'show_important_dates_in_month': showImportantDatesInMonth,
      if (lockTimezone != null) 'lock_timezone': lockTimezone,
      if (lockedTimezoneId != null) 'locked_timezone_id': lockedTimezoneId,
      if (defaultReminderMinutes != null)
        'default_reminder_minutes': defaultReminderMinutes,
      if (allDayReminderMinutes != null)
        'all_day_reminder_minutes': allDayReminderMinutes,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (contactsSyncEnabled != null)
        'contacts_sync_enabled': contactsSyncEnabled,
      if (holidayCountryCode != null)
        'holiday_country_code': holidayCountryCode,
      if (holidaysEnabled != null) 'holidays_enabled': holidaysEnabled,
      if (showIgnoredEvents != null) 'show_ignored_events': showIgnoredEvents,
      if (showTasksInCalendar != null)
        'show_tasks_in_calendar': showTasksInCalendar,
      if (showNotesInCalendar != null)
        'show_notes_in_calendar': showNotesInCalendar,
      if (weatherUseGps != null) 'weather_use_gps': weatherUseGps,
      if (weatherManualCity != null) 'weather_manual_city': weatherManualCity,
      if (weatherManualLat != null) 'weather_manual_lat': weatherManualLat,
      if (weatherManualLon != null) 'weather_manual_lon': weatherManualLon,
      if (weatherUnit != null) 'weather_unit': weatherUnit,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? themeMode,
    Value<String>? localeCode,
    Value<int>? firstDayOfWeek,
    Value<String>? weekendDaysJson,
    Value<bool>? showWeekNumbers,
    Value<bool>? showImportantDatesInMonth,
    Value<bool>? lockTimezone,
    Value<String?>? lockedTimezoneId,
    Value<int>? defaultReminderMinutes,
    Value<int>? allDayReminderMinutes,
    Value<bool>? notificationsEnabled,
    Value<bool>? contactsSyncEnabled,
    Value<String>? holidayCountryCode,
    Value<bool>? holidaysEnabled,
    Value<bool>? showIgnoredEvents,
    Value<bool>? showTasksInCalendar,
    Value<bool>? showNotesInCalendar,
    Value<bool>? weatherUseGps,
    Value<String?>? weatherManualCity,
    Value<double?>? weatherManualLat,
    Value<double?>? weatherManualLon,
    Value<String>? weatherUnit,
  }) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      firstDayOfWeek: firstDayOfWeek ?? this.firstDayOfWeek,
      weekendDaysJson: weekendDaysJson ?? this.weekendDaysJson,
      showWeekNumbers: showWeekNumbers ?? this.showWeekNumbers,
      showImportantDatesInMonth:
          showImportantDatesInMonth ?? this.showImportantDatesInMonth,
      lockTimezone: lockTimezone ?? this.lockTimezone,
      lockedTimezoneId: lockedTimezoneId ?? this.lockedTimezoneId,
      defaultReminderMinutes:
          defaultReminderMinutes ?? this.defaultReminderMinutes,
      allDayReminderMinutes:
          allDayReminderMinutes ?? this.allDayReminderMinutes,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      contactsSyncEnabled: contactsSyncEnabled ?? this.contactsSyncEnabled,
      holidayCountryCode: holidayCountryCode ?? this.holidayCountryCode,
      holidaysEnabled: holidaysEnabled ?? this.holidaysEnabled,
      showIgnoredEvents: showIgnoredEvents ?? this.showIgnoredEvents,
      showTasksInCalendar: showTasksInCalendar ?? this.showTasksInCalendar,
      showNotesInCalendar: showNotesInCalendar ?? this.showNotesInCalendar,
      weatherUseGps: weatherUseGps ?? this.weatherUseGps,
      weatherManualCity: weatherManualCity ?? this.weatherManualCity,
      weatherManualLat: weatherManualLat ?? this.weatherManualLat,
      weatherManualLon: weatherManualLon ?? this.weatherManualLon,
      weatherUnit: weatherUnit ?? this.weatherUnit,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (localeCode.present) {
      map['locale_code'] = Variable<String>(localeCode.value);
    }
    if (firstDayOfWeek.present) {
      map['first_day_of_week'] = Variable<int>(firstDayOfWeek.value);
    }
    if (weekendDaysJson.present) {
      map['weekend_days_json'] = Variable<String>(weekendDaysJson.value);
    }
    if (showWeekNumbers.present) {
      map['show_week_numbers'] = Variable<bool>(showWeekNumbers.value);
    }
    if (showImportantDatesInMonth.present) {
      map['show_important_dates_in_month'] = Variable<bool>(
        showImportantDatesInMonth.value,
      );
    }
    if (lockTimezone.present) {
      map['lock_timezone'] = Variable<bool>(lockTimezone.value);
    }
    if (lockedTimezoneId.present) {
      map['locked_timezone_id'] = Variable<String>(lockedTimezoneId.value);
    }
    if (defaultReminderMinutes.present) {
      map['default_reminder_minutes'] = Variable<int>(
        defaultReminderMinutes.value,
      );
    }
    if (allDayReminderMinutes.present) {
      map['all_day_reminder_minutes'] = Variable<int>(
        allDayReminderMinutes.value,
      );
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (contactsSyncEnabled.present) {
      map['contacts_sync_enabled'] = Variable<bool>(contactsSyncEnabled.value);
    }
    if (holidayCountryCode.present) {
      map['holiday_country_code'] = Variable<String>(holidayCountryCode.value);
    }
    if (holidaysEnabled.present) {
      map['holidays_enabled'] = Variable<bool>(holidaysEnabled.value);
    }
    if (showIgnoredEvents.present) {
      map['show_ignored_events'] = Variable<bool>(showIgnoredEvents.value);
    }
    if (showTasksInCalendar.present) {
      map['show_tasks_in_calendar'] = Variable<bool>(showTasksInCalendar.value);
    }
    if (showNotesInCalendar.present) {
      map['show_notes_in_calendar'] = Variable<bool>(showNotesInCalendar.value);
    }
    if (weatherUseGps.present) {
      map['weather_use_gps'] = Variable<bool>(weatherUseGps.value);
    }
    if (weatherManualCity.present) {
      map['weather_manual_city'] = Variable<String>(weatherManualCity.value);
    }
    if (weatherManualLat.present) {
      map['weather_manual_lat'] = Variable<double>(weatherManualLat.value);
    }
    if (weatherManualLon.present) {
      map['weather_manual_lon'] = Variable<double>(weatherManualLon.value);
    }
    if (weatherUnit.present) {
      map['weather_unit'] = Variable<String>(weatherUnit.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('localeCode: $localeCode, ')
          ..write('firstDayOfWeek: $firstDayOfWeek, ')
          ..write('weekendDaysJson: $weekendDaysJson, ')
          ..write('showWeekNumbers: $showWeekNumbers, ')
          ..write('showImportantDatesInMonth: $showImportantDatesInMonth, ')
          ..write('lockTimezone: $lockTimezone, ')
          ..write('lockedTimezoneId: $lockedTimezoneId, ')
          ..write('defaultReminderMinutes: $defaultReminderMinutes, ')
          ..write('allDayReminderMinutes: $allDayReminderMinutes, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('contactsSyncEnabled: $contactsSyncEnabled, ')
          ..write('holidayCountryCode: $holidayCountryCode, ')
          ..write('holidaysEnabled: $holidaysEnabled, ')
          ..write('showIgnoredEvents: $showIgnoredEvents, ')
          ..write('showTasksInCalendar: $showTasksInCalendar, ')
          ..write('showNotesInCalendar: $showNotesInCalendar, ')
          ..write('weatherUseGps: $weatherUseGps, ')
          ..write('weatherManualCity: $weatherManualCity, ')
          ..write('weatherManualLat: $weatherManualLat, ')
          ..write('weatherManualLon: $weatherManualLon, ')
          ..write('weatherUnit: $weatherUnit')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalCalendarsTable localCalendars = $LocalCalendarsTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $EventExtensionsTable eventExtensions = $EventExtensionsTable(
    this,
  );
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $TaskListsTable taskLists = $TaskListsTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $SubtasksTable subtasks = $SubtasksTable(this);
  late final $NoteFoldersTable noteFolders = $NoteFoldersTable(this);
  late final $NoteTagsTable noteTags = $NoteTagsTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $NoteTagLinksTable noteTagLinks = $NoteTagLinksTable(this);
  late final $NoteAttachmentsTable noteAttachments = $NoteAttachmentsTable(
    this,
  );
  late final $HolidayCacheTable holidayCache = $HolidayCacheTable(this);
  late final $WeatherCacheTable weatherCache = $WeatherCacheTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final Index idxEventsNativeEventId = Index(
    'idx_events_native_event_id',
    'CREATE INDEX idx_events_native_event_id ON events (native_event_id)',
  );
  late final Index idxEventsStartAt = Index(
    'idx_events_start_at',
    'CREATE INDEX idx_events_start_at ON events (start_at)',
  );
  late final Index idxEventsEndAt = Index(
    'idx_events_end_at',
    'CREATE INDEX idx_events_end_at ON events (end_at)',
  );
  late final Index idxTasksIsCompleted = Index(
    'idx_tasks_is_completed',
    'CREATE INDEX idx_tasks_is_completed ON tasks (is_completed)',
  );
  late final Index idxTasksDueAt = Index(
    'idx_tasks_due_at',
    'CREATE INDEX idx_tasks_due_at ON tasks (due_at)',
  );
  late final Index idxNotesIsPinned = Index(
    'idx_notes_is_pinned',
    'CREATE INDEX idx_notes_is_pinned ON notes (is_pinned)',
  );
  late final Index idxNotesReminderAt = Index(
    'idx_notes_reminder_at',
    'CREATE INDEX idx_notes_reminder_at ON notes (reminder_at)',
  );
  late final Index idxNotesUpdatedAt = Index(
    'idx_notes_updated_at',
    'CREATE INDEX idx_notes_updated_at ON notes (updated_at)',
  );
  late final Index idxHolidayCacheDateIso = Index(
    'idx_holiday_cache_date_iso',
    'CREATE INDEX idx_holiday_cache_date_iso ON holiday_cache (date_iso)',
  );
  late final CalendarDao calendarDao = CalendarDao(this as AppDatabase);
  late final TaskDao taskDao = TaskDao(this as AppDatabase);
  late final NoteDao noteDao = NoteDao(this as AppDatabase);
  late final CacheDao cacheDao = CacheDao(this as AppDatabase);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localCalendars,
    events,
    eventExtensions,
    reminders,
    taskLists,
    tasks,
    subtasks,
    noteFolders,
    noteTags,
    notes,
    noteTagLinks,
    noteAttachments,
    holidayCache,
    weatherCache,
    appSettingsTable,
    idxEventsNativeEventId,
    idxEventsStartAt,
    idxEventsEndAt,
    idxTasksIsCompleted,
    idxTasksDueAt,
    idxNotesIsPinned,
    idxNotesReminderAt,
    idxNotesUpdatedAt,
    idxHolidayCacheDateIso,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'local_calendars',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'task_lists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tasks', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tasks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('subtasks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'note_folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_tag_links', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'note_tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_tag_links', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_attachments', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$LocalCalendarsTableCreateCompanionBuilder =
    LocalCalendarsCompanion Function({
      required String id,
      required String name,
      required int colorHex,
      required String sourceType,
      Value<String?> nativeCalendarId,
      Value<String?> accountName,
      Value<bool> isVisible,
      Value<bool> isDefault,
      Value<bool> isReadOnly,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$LocalCalendarsTableUpdateCompanionBuilder =
    LocalCalendarsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> colorHex,
      Value<String> sourceType,
      Value<String?> nativeCalendarId,
      Value<String?> accountName,
      Value<bool> isVisible,
      Value<bool> isDefault,
      Value<bool> isReadOnly,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$LocalCalendarsTableReferences
    extends
        BaseReferences<_$AppDatabase, $LocalCalendarsTable, LocalCalendarRow> {
  $$LocalCalendarsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$EventsTable, List<EventRow>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: 'local_calendars__id__events__calendar_id',
  );

  $$EventsTableProcessedTableManager get eventsRefs {
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.calendarId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalCalendarsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCalendarsTable> {
  $$LocalCalendarsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeCalendarId => $composableBuilder(
    column: $table.nativeCalendarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountName => $composableBuilder(
    column: $table.accountName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVisible => $composableBuilder(
    column: $table.isVisible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReadOnly => $composableBuilder(
    column: $table.isReadOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> eventsRefs(
    Expression<bool> Function($$EventsTableFilterComposer f) f,
  ) {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.calendarId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalCalendarsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCalendarsTable> {
  $$LocalCalendarsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeCalendarId => $composableBuilder(
    column: $table.nativeCalendarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountName => $composableBuilder(
    column: $table.accountName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVisible => $composableBuilder(
    column: $table.isVisible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReadOnly => $composableBuilder(
    column: $table.isReadOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalCalendarsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCalendarsTable> {
  $$LocalCalendarsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nativeCalendarId => $composableBuilder(
    column: $table.nativeCalendarId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountName => $composableBuilder(
    column: $table.accountName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isVisible =>
      $composableBuilder(column: $table.isVisible, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<bool> get isReadOnly => $composableBuilder(
    column: $table.isReadOnly,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($$EventsTableAnnotationComposer a) f,
  ) {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.calendarId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalCalendarsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalCalendarsTable,
          LocalCalendarRow,
          $$LocalCalendarsTableFilterComposer,
          $$LocalCalendarsTableOrderingComposer,
          $$LocalCalendarsTableAnnotationComposer,
          $$LocalCalendarsTableCreateCompanionBuilder,
          $$LocalCalendarsTableUpdateCompanionBuilder,
          (LocalCalendarRow, $$LocalCalendarsTableReferences),
          LocalCalendarRow,
          PrefetchHooks Function({bool eventsRefs})
        > {
  $$LocalCalendarsTableTableManager(
    _$AppDatabase db,
    $LocalCalendarsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCalendarsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCalendarsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalCalendarsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String?> nativeCalendarId = const Value.absent(),
                Value<String?> accountName = const Value.absent(),
                Value<bool> isVisible = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isReadOnly = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCalendarsCompanion(
                id: id,
                name: name,
                colorHex: colorHex,
                sourceType: sourceType,
                nativeCalendarId: nativeCalendarId,
                accountName: accountName,
                isVisible: isVisible,
                isDefault: isDefault,
                isReadOnly: isReadOnly,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int colorHex,
                required String sourceType,
                Value<String?> nativeCalendarId = const Value.absent(),
                Value<String?> accountName = const Value.absent(),
                Value<bool> isVisible = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isReadOnly = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalCalendarsCompanion.insert(
                id: id,
                name: name,
                colorHex: colorHex,
                sourceType: sourceType,
                nativeCalendarId: nativeCalendarId,
                accountName: accountName,
                isVisible: isVisible,
                isDefault: isDefault,
                isReadOnly: isReadOnly,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalCalendarsTable, LocalCalendarRow>(table),
                  $$LocalCalendarsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (eventsRefs) db.events],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (eventsRefs)
                    await $_getPrefetchedDataByColumns<
                      LocalCalendarRow,
                      $LocalCalendarsTable,
                      EventRow,
                      $EventsTable
                    >(
                      currentTable: table,
                      referencedTable: $$LocalCalendarsTableReferences
                          ._eventsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LocalCalendarsTableReferences(
                            db,
                            table,
                            p0,
                          ).eventsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'calendar_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LocalCalendarsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalCalendarsTable,
      LocalCalendarRow,
      $$LocalCalendarsTableFilterComposer,
      $$LocalCalendarsTableOrderingComposer,
      $$LocalCalendarsTableAnnotationComposer,
      $$LocalCalendarsTableCreateCompanionBuilder,
      $$LocalCalendarsTableUpdateCompanionBuilder,
      (LocalCalendarRow, $$LocalCalendarsTableReferences),
      LocalCalendarRow,
      PrefetchHooks Function({bool eventsRefs})
    >;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  required String id,
  required String calendarId,
  Value<String?> nativeEventId,
  Value<String> eventType,
  required String title,
  Value<String?> emoji,
  Value<String?> description,
  Value<String?> location,
  Value<bool> isAllDay,
  required int startAt,
  required int endAt,
  required String timezoneId,
  Value<String?> rrule,
  Value<String?> exdatesJson,
  Value<String> priority,
  Value<String?> imagePath,
  Value<String?> attendeesJson,
  Value<bool> isIgnored,
  Value<bool> isDeleted,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<String> id,
  Value<String> calendarId,
  Value<String?> nativeEventId,
  Value<String> eventType,
  Value<String> title,
  Value<String?> emoji,
  Value<String?> description,
  Value<String?> location,
  Value<bool> isAllDay,
  Value<int> startAt,
  Value<int> endAt,
  Value<String> timezoneId,
  Value<String?> rrule,
  Value<String?> exdatesJson,
  Value<String> priority,
  Value<String?> imagePath,
  Value<String?> attendeesJson,
  Value<bool> isIgnored,
  Value<bool> isDeleted,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$EventsTableReferences
    extends BaseReferences<_$AppDatabase, $EventsTable, EventRow> {
  $$EventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LocalCalendarsTable _calendarIdTable(_$AppDatabase db) =>
      db.localCalendars.createAlias('events__calendar_id__local_calendars__id');

  $$LocalCalendarsTableProcessedTableManager get calendarId {
    final $_column = $_itemColumn<String>('calendar_id')!;

    final manager = $$LocalCalendarsTableTableManager(
      $_db,
      $_db.localCalendars,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_calendarIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<ReminderRow>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'events__id__reminders__event_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<NoteRow>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'events__id__notes__linked_event_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.linkedEventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeEventId => $composableBuilder(
    column: $table.nativeEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exdatesJson => $composableBuilder(
    column: $table.exdatesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attendeesJson => $composableBuilder(
    column: $table.attendeesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isIgnored => $composableBuilder(
    column: $table.isIgnored,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalCalendarsTableFilterComposer get calendarId {
    final $$LocalCalendarsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.calendarId,
      referencedTable: $db.localCalendars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalCalendarsTableFilterComposer(
            $db: $db,
            $table: $db.localCalendars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.linkedEventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeEventId => $composableBuilder(
    column: $table.nativeEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exdatesJson => $composableBuilder(
    column: $table.exdatesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attendeesJson => $composableBuilder(
    column: $table.attendeesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isIgnored => $composableBuilder(
    column: $table.isIgnored,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalCalendarsTableOrderingComposer get calendarId {
    final $$LocalCalendarsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.calendarId,
      referencedTable: $db.localCalendars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalCalendarsTableOrderingComposer(
            $db: $db,
            $table: $db.localCalendars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nativeEventId => $composableBuilder(
    column: $table.nativeEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<bool> get isAllDay =>
      $composableBuilder(column: $table.isAllDay, builder: (column) => column);

  GeneratedColumn<int> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<int> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rrule =>
      $composableBuilder(column: $table.rrule, builder: (column) => column);

  GeneratedColumn<String> get exdatesJson => $composableBuilder(
    column: $table.exdatesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get attendeesJson => $composableBuilder(
    column: $table.attendeesJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isIgnored =>
      $composableBuilder(column: $table.isIgnored, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$LocalCalendarsTableAnnotationComposer get calendarId {
    final $$LocalCalendarsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.calendarId,
      referencedTable: $db.localCalendars,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalCalendarsTableAnnotationComposer(
            $db: $db,
            $table: $db.localCalendars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.linkedEventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          EventRow,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (EventRow, $$EventsTableReferences),
          EventRow,
          PrefetchHooks Function({
            bool calendarId,
            bool remindersRefs,
            bool notesRefs,
          })
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> calendarId = const Value.absent(),
                Value<String?> nativeEventId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<int> startAt = const Value.absent(),
                Value<int> endAt = const Value.absent(),
                Value<String> timezoneId = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String?> exdatesJson = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> attendeesJson = const Value.absent(),
                Value<bool> isIgnored = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                calendarId: calendarId,
                nativeEventId: nativeEventId,
                eventType: eventType,
                title: title,
                emoji: emoji,
                description: description,
                location: location,
                isAllDay: isAllDay,
                startAt: startAt,
                endAt: endAt,
                timezoneId: timezoneId,
                rrule: rrule,
                exdatesJson: exdatesJson,
                priority: priority,
                imagePath: imagePath,
                attendeesJson: attendeesJson,
                isIgnored: isIgnored,
                isDeleted: isDeleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String calendarId,
                Value<String?> nativeEventId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                required String title,
                Value<String?> emoji = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                required int startAt,
                required int endAt,
                required String timezoneId,
                Value<String?> rrule = const Value.absent(),
                Value<String?> exdatesJson = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> attendeesJson = const Value.absent(),
                Value<bool> isIgnored = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                calendarId: calendarId,
                nativeEventId: nativeEventId,
                eventType: eventType,
                title: title,
                emoji: emoji,
                description: description,
                location: location,
                isAllDay: isAllDay,
                startAt: startAt,
                endAt: endAt,
                timezoneId: timezoneId,
                rrule: rrule,
                exdatesJson: exdatesJson,
                priority: priority,
                imagePath: imagePath,
                attendeesJson: attendeesJson,
                isIgnored: isIgnored,
                isDeleted: isDeleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventsTable, EventRow>(table),
                  $$EventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({calendarId = false, remindersRefs = false, notesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (remindersRefs) db.reminders,
                    if (notesRefs) db.notes,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (calendarId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.calendarId,
                            referencedTable: $$EventsTableReferences
                                ._calendarIdTable(db),
                            referencedColumn: $$EventsTableReferences
                                ._calendarIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          EventRow,
                          $EventsTable,
                          ReminderRow,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$EventsTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EventsTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          EventRow,
                          $EventsTable,
                          NoteRow,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$EventsTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EventsTableReferences(db, table, p0).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'linked_event_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      EventRow,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (EventRow, $$EventsTableReferences),
      EventRow,
      PrefetchHooks Function({
        bool calendarId,
        bool remindersRefs,
        bool notesRefs,
      })
    >;
typedef $$EventExtensionsTableCreateCompanionBuilder =
    EventExtensionsCompanion Function({
      required String nativeKey,
      Value<String> eventType,
      Value<String?> emoji,
      Value<String> priority,
      Value<String?> imagePath,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$EventExtensionsTableUpdateCompanionBuilder =
    EventExtensionsCompanion Function({
      Value<String> nativeKey,
      Value<String> eventType,
      Value<String?> emoji,
      Value<String> priority,
      Value<String?> imagePath,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$EventExtensionsTableFilterComposer
    extends Composer<_$AppDatabase, $EventExtensionsTable> {
  $$EventExtensionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nativeKey => $composableBuilder(
    column: $table.nativeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventExtensionsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventExtensionsTable> {
  $$EventExtensionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nativeKey => $composableBuilder(
    column: $table.nativeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventExtensionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventExtensionsTable> {
  $$EventExtensionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nativeKey =>
      $composableBuilder(column: $table.nativeKey, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EventExtensionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventExtensionsTable,
          EventExtensionRow,
          $$EventExtensionsTableFilterComposer,
          $$EventExtensionsTableOrderingComposer,
          $$EventExtensionsTableAnnotationComposer,
          $$EventExtensionsTableCreateCompanionBuilder,
          $$EventExtensionsTableUpdateCompanionBuilder,
          (
            EventExtensionRow,
            BaseReferences<
              _$AppDatabase,
              $EventExtensionsTable,
              EventExtensionRow
            >,
          ),
          EventExtensionRow,
          PrefetchHooks Function()
        > {
  $$EventExtensionsTableTableManager(
    _$AppDatabase db,
    $EventExtensionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventExtensionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventExtensionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventExtensionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> nativeKey = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventExtensionsCompanion(
                nativeKey: nativeKey,
                eventType: eventType,
                emoji: emoji,
                priority: priority,
                imagePath: imagePath,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String nativeKey,
                Value<String> eventType = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => EventExtensionsCompanion.insert(
                nativeKey: nativeKey,
                eventType: eventType,
                emoji: emoji,
                priority: priority,
                imagePath: imagePath,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventExtensionsTable, EventExtensionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EventExtensionsTable,
                    EventExtensionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventExtensionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventExtensionsTable,
      EventExtensionRow,
      $$EventExtensionsTableFilterComposer,
      $$EventExtensionsTableOrderingComposer,
      $$EventExtensionsTableAnnotationComposer,
      $$EventExtensionsTableCreateCompanionBuilder,
      $$EventExtensionsTableUpdateCompanionBuilder,
      (
        EventExtensionRow,
        BaseReferences<_$AppDatabase, $EventExtensionsTable, EventExtensionRow>,
      ),
      EventExtensionRow,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  required String id,
  required String eventId,
  required int minutesBefore,
  required int notificationId,
  Value<int> rowid,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<String> id,
  Value<String> eventId,
  Value<int> minutesBefore,
  Value<int> notificationId,
  Value<int> rowid,
});

final class $$RemindersTableReferences
    extends BaseReferences<_$AppDatabase, $RemindersTable, ReminderRow> {
  $$RemindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EventsTable _eventIdTable(_$AppDatabase db) =>
      db.events.createAlias('reminders__event_id__events__id');

  $$EventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutesBefore => $composableBuilder(
    column: $table.minutesBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  $$EventsTableFilterComposer get eventId {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutesBefore => $composableBuilder(
    column: $table.minutesBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  $$EventsTableOrderingComposer get eventId {
    final $$EventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableOrderingComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get minutesBefore => $composableBuilder(
    column: $table.minutesBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  $$EventsTableAnnotationComposer get eventId {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          ReminderRow,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (ReminderRow, $$RemindersTableReferences),
          ReminderRow,
          PrefetchHooks Function({bool eventId})
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<int> minutesBefore = const Value.absent(),
                Value<int> notificationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                eventId: eventId,
                minutesBefore: minutesBefore,
                notificationId: notificationId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventId,
                required int minutesBefore,
                required int notificationId,
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                eventId: eventId,
                minutesBefore: minutesBefore,
                notificationId: notificationId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, ReminderRow>(table),
                  $$RemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eventId,
                        referencedTable: $$RemindersTableReferences
                            ._eventIdTable(db),
                        referencedColumn: $$RemindersTableReferences
                            ._eventIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      ReminderRow,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (ReminderRow, $$RemindersTableReferences),
      ReminderRow,
      PrefetchHooks Function({bool eventId})
    >;
typedef $$TaskListsTableCreateCompanionBuilder = TaskListsCompanion Function({
  required String id,
  required String name,
  required int colorHex,
  required String iconName,
  Value<int> sortOrder,
  required int createdAt,
  Value<int> rowid,
});
typedef $$TaskListsTableUpdateCompanionBuilder = TaskListsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> colorHex,
  Value<String> iconName,
  Value<int> sortOrder,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$TaskListsTableReferences
    extends BaseReferences<_$AppDatabase, $TaskListsTable, TaskListRow> {
  $$TaskListsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TasksTable, List<TaskRow>> _tasksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tasks,
    aliasName: 'task_lists__id__tasks__list_id',
  );

  $$TasksTableProcessedTableManager get tasksRefs {
    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TaskListsTableFilterComposer
    extends Composer<_$AppDatabase, $TaskListsTable> {
  $$TaskListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tasksRefs(
    Expression<bool> Function($$TasksTableFilterComposer f) f,
  ) {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TaskListsTableOrderingComposer
    extends Composer<_$AppDatabase, $TaskListsTable> {
  $$TaskListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaskListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaskListsTable> {
  $$TaskListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> tasksRefs<T extends Object>(
    Expression<T> Function($$TasksTableAnnotationComposer a) f,
  ) {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TaskListsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaskListsTable,
          TaskListRow,
          $$TaskListsTableFilterComposer,
          $$TaskListsTableOrderingComposer,
          $$TaskListsTableAnnotationComposer,
          $$TaskListsTableCreateCompanionBuilder,
          $$TaskListsTableUpdateCompanionBuilder,
          (TaskListRow, $$TaskListsTableReferences),
          TaskListRow,
          PrefetchHooks Function({bool tasksRefs})
        > {
  $$TaskListsTableTableManager(_$AppDatabase db, $TaskListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
                Value<String> iconName = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskListsCompanion(
                id: id,
                name: name,
                colorHex: colorHex,
                iconName: iconName,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int colorHex,
                required String iconName,
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TaskListsCompanion.insert(
                id: id,
                name: name,
                colorHex: colorHex,
                iconName: iconName,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskListsTable, TaskListRow>(table),
                  $$TaskListsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tasksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tasksRefs) db.tasks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tasksRefs)
                    await $_getPrefetchedDataByColumns<
                      TaskListRow,
                      $TaskListsTable,
                      TaskRow,
                      $TasksTable
                    >(
                      currentTable: table,
                      referencedTable: $$TaskListsTableReferences
                          ._tasksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TaskListsTableReferences(db, table, p0).tasksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'list_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TaskListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaskListsTable,
      TaskListRow,
      $$TaskListsTableFilterComposer,
      $$TaskListsTableOrderingComposer,
      $$TaskListsTableAnnotationComposer,
      $$TaskListsTableCreateCompanionBuilder,
      $$TaskListsTableUpdateCompanionBuilder,
      (TaskListRow, $$TaskListsTableReferences),
      TaskListRow,
      PrefetchHooks Function({bool tasksRefs})
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  Value<String?> listId,
  required String title,
  Value<String?> description,
  Value<bool> isCompleted,
  Value<int?> completedAt,
  Value<int?> dueAt,
  Value<bool> hasDueTime,
  Value<int?> reminderAt,
  Value<int?> notificationId,
  Value<String?> rrule,
  Value<String> priority,
  Value<int> sortOrder,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<String?> listId,
  Value<String> title,
  Value<String?> description,
  Value<bool> isCompleted,
  Value<int?> completedAt,
  Value<int?> dueAt,
  Value<bool> hasDueTime,
  Value<int?> reminderAt,
  Value<int?> notificationId,
  Value<String?> rrule,
  Value<String> priority,
  Value<int> sortOrder,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$TasksTableReferences
    extends BaseReferences<_$AppDatabase, $TasksTable, TaskRow> {
  $$TasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TaskListsTable _listIdTable(_$AppDatabase db) =>
      db.taskLists.createAlias('tasks__list_id__task_lists__id');

  $$TaskListsTableProcessedTableManager? get listId {
    final $_column = $_itemColumn<String>('list_id');
    if ($_column == null) return null;
    final manager = $$TaskListsTableTableManager(
      $_db,
      $_db.taskLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SubtasksTable, List<SubtaskRow>>
  _subtasksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subtasks,
    aliasName: 'tasks__id__subtasks__task_id',
  );

  $$SubtasksTableProcessedTableManager get subtasksRefs {
    final manager = $$SubtasksTableTableManager(
      $_db,
      $_db.subtasks,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subtasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasDueTime => $composableBuilder(
    column: $table.hasDueTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderAt => $composableBuilder(
    column: $table.reminderAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TaskListsTableFilterComposer get listId {
    final $$TaskListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableFilterComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> subtasksRefs(
    Expression<bool> Function($$SubtasksTableFilterComposer f) f,
  ) {
    final $$SubtasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtasks,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtasksTableFilterComposer(
            $db: $db,
            $table: $db.subtasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasDueTime => $composableBuilder(
    column: $table.hasDueTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderAt => $composableBuilder(
    column: $table.reminderAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TaskListsTableOrderingComposer get listId {
    final $$TaskListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableOrderingComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<bool> get hasDueTime => $composableBuilder(
    column: $table.hasDueTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderAt => $composableBuilder(
    column: $table.reminderAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rrule =>
      $composableBuilder(column: $table.rrule, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$TaskListsTableAnnotationComposer get listId {
    final $$TaskListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableAnnotationComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> subtasksRefs<T extends Object>(
    Expression<T> Function($$SubtasksTableAnnotationComposer a) f,
  ) {
    final $$SubtasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtasks,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtasksTableAnnotationComposer(
            $db: $db,
            $table: $db.subtasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasksTable,
          TaskRow,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (TaskRow, $$TasksTableReferences),
          TaskRow,
          PrefetchHooks Function({bool listId, bool subtasksRefs})
        > {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> listId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<bool> hasDueTime = const Value.absent(),
                Value<int?> reminderAt = const Value.absent(),
                Value<int?> notificationId = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                listId: listId,
                title: title,
                description: description,
                isCompleted: isCompleted,
                completedAt: completedAt,
                dueAt: dueAt,
                hasDueTime: hasDueTime,
                reminderAt: reminderAt,
                notificationId: notificationId,
                rrule: rrule,
                priority: priority,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> listId = const Value.absent(),
                required String title,
                Value<String?> description = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<bool> hasDueTime = const Value.absent(),
                Value<int?> reminderAt = const Value.absent(),
                Value<int?> notificationId = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                listId: listId,
                title: title,
                description: description,
                isCompleted: isCompleted,
                completedAt: completedAt,
                dueAt: dueAt,
                hasDueTime: hasDueTime,
                reminderAt: reminderAt,
                notificationId: notificationId,
                rrule: rrule,
                priority: priority,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, TaskRow>(table),
                  $$TasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listId = false, subtasksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (subtasksRefs) db.subtasks],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listId,
                        referencedTable: $$TasksTableReferences._listIdTable(
                          db,
                        ),
                        referencedColumn: $$TasksTableReferences
                            ._listIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (subtasksRefs)
                    await $_getPrefetchedDataByColumns<
                      TaskRow,
                      $TasksTable,
                      SubtaskRow,
                      $SubtasksTable
                    >(
                      currentTable: table,
                      referencedTable: $$TasksTableReferences
                          ._subtasksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TasksTableReferences(db, table, p0).subtasksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'task_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasksTable,
      TaskRow,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (TaskRow, $$TasksTableReferences),
      TaskRow,
      PrefetchHooks Function({bool listId, bool subtasksRefs})
    >;
typedef $$SubtasksTableCreateCompanionBuilder = SubtasksCompanion Function({
  required String id,
  required String taskId,
  required String title,
  Value<bool> isCompleted,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$SubtasksTableUpdateCompanionBuilder = SubtasksCompanion Function({
  Value<String> id,
  Value<String> taskId,
  Value<String> title,
  Value<bool> isCompleted,
  Value<int> sortOrder,
  Value<int> rowid,
});

final class $$SubtasksTableReferences
    extends BaseReferences<_$AppDatabase, $SubtasksTable, SubtaskRow> {
  $$SubtasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TasksTable _taskIdTable(_$AppDatabase db) =>
      db.tasks.createAlias('subtasks__task_id__tasks__id');

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SubtasksTableFilterComposer
    extends Composer<_$AppDatabase, $SubtasksTable> {
  $$SubtasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubtasksTableOrderingComposer
    extends Composer<_$AppDatabase, $SubtasksTable> {
  $$SubtasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubtasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubtasksTable> {
  $$SubtasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubtasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubtasksTable,
          SubtaskRow,
          $$SubtasksTableFilterComposer,
          $$SubtasksTableOrderingComposer,
          $$SubtasksTableAnnotationComposer,
          $$SubtasksTableCreateCompanionBuilder,
          $$SubtasksTableUpdateCompanionBuilder,
          (SubtaskRow, $$SubtasksTableReferences),
          SubtaskRow,
          PrefetchHooks Function({bool taskId})
        > {
  $$SubtasksTableTableManager(_$AppDatabase db, $SubtasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubtasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubtasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubtasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubtasksCompanion(
                id: id,
                taskId: taskId,
                title: title,
                isCompleted: isCompleted,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String taskId,
                required String title,
                Value<bool> isCompleted = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubtasksCompanion.insert(
                id: id,
                taskId: taskId,
                title: title,
                isCompleted: isCompleted,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubtasksTable, SubtaskRow>(table),
                  $$SubtasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({taskId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$SubtasksTableReferences._taskIdTable(
                          db,
                        ),
                        referencedColumn: $$SubtasksTableReferences
                            ._taskIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SubtasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubtasksTable,
      SubtaskRow,
      $$SubtasksTableFilterComposer,
      $$SubtasksTableOrderingComposer,
      $$SubtasksTableAnnotationComposer,
      $$SubtasksTableCreateCompanionBuilder,
      $$SubtasksTableUpdateCompanionBuilder,
      (SubtaskRow, $$SubtasksTableReferences),
      SubtaskRow,
      PrefetchHooks Function({bool taskId})
    >;
typedef $$NoteFoldersTableCreateCompanionBuilder =
    NoteFoldersCompanion Function({
      required String id,
      required String name,
      required int colorHex,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$NoteFoldersTableUpdateCompanionBuilder =
    NoteFoldersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> colorHex,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$NoteFoldersTableReferences
    extends BaseReferences<_$AppDatabase, $NoteFoldersTable, NoteFolderRow> {
  $$NoteFoldersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NotesTable, List<NoteRow>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'note_folders__id__notes__folder_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NoteFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $NoteFoldersTable> {
  $$NoteFoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NoteFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteFoldersTable> {
  $$NoteFoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteFoldersTable> {
  $$NoteFoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NoteFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteFoldersTable,
          NoteFolderRow,
          $$NoteFoldersTableFilterComposer,
          $$NoteFoldersTableOrderingComposer,
          $$NoteFoldersTableAnnotationComposer,
          $$NoteFoldersTableCreateCompanionBuilder,
          $$NoteFoldersTableUpdateCompanionBuilder,
          (NoteFolderRow, $$NoteFoldersTableReferences),
          NoteFolderRow,
          PrefetchHooks Function({bool notesRefs})
        > {
  $$NoteFoldersTableTableManager(_$AppDatabase db, $NoteFoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteFoldersCompanion(
                id: id,
                name: name,
                colorHex: colorHex,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int colorHex,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteFoldersCompanion.insert(
                id: id,
                name: name,
                colorHex: colorHex,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteFoldersTable, NoteFolderRow>(table),
                  $$NoteFoldersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({notesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (notesRefs) db.notes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (notesRefs)
                    await $_getPrefetchedDataByColumns<
                      NoteFolderRow,
                      $NoteFoldersTable,
                      NoteRow,
                      $NotesTable
                    >(
                      currentTable: table,
                      referencedTable: $$NoteFoldersTableReferences
                          ._notesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$NoteFoldersTableReferences(db, table, p0).notesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'folder_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$NoteFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteFoldersTable,
      NoteFolderRow,
      $$NoteFoldersTableFilterComposer,
      $$NoteFoldersTableOrderingComposer,
      $$NoteFoldersTableAnnotationComposer,
      $$NoteFoldersTableCreateCompanionBuilder,
      $$NoteFoldersTableUpdateCompanionBuilder,
      (NoteFolderRow, $$NoteFoldersTableReferences),
      NoteFolderRow,
      PrefetchHooks Function({bool notesRefs})
    >;
typedef $$NoteTagsTableCreateCompanionBuilder = NoteTagsCompanion Function({
  required String id,
  required String name,
  required int colorHex,
  Value<int> rowid,
});
typedef $$NoteTagsTableUpdateCompanionBuilder = NoteTagsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> colorHex,
  Value<int> rowid,
});

final class $$NoteTagsTableReferences
    extends BaseReferences<_$AppDatabase, $NoteTagsTable, NoteTagRow> {
  $$NoteTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NoteTagLinksTable, List<NoteTagLinkRow>>
  _noteTagLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteTagLinks,
    aliasName: 'note_tags__id__note_tag_links__tag_id',
  );

  $$NoteTagLinksTableProcessedTableManager get noteTagLinksRefs {
    final manager = $$NoteTagLinksTableTableManager(
      $_db,
      $_db.noteTagLinks,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteTagLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NoteTagsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteTagsTable> {
  $$NoteTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> noteTagLinksRefs(
    Expression<bool> Function($$NoteTagLinksTableFilterComposer f) f,
  ) {
    final $$NoteTagLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTagLinks,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagLinksTableFilterComposer(
            $db: $db,
            $table: $db.noteTagLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NoteTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteTagsTable> {
  $$NoteTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteTagsTable> {
  $$NoteTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  Expression<T> noteTagLinksRefs<T extends Object>(
    Expression<T> Function($$NoteTagLinksTableAnnotationComposer a) f,
  ) {
    final $$NoteTagLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTagLinks,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.noteTagLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NoteTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteTagsTable,
          NoteTagRow,
          $$NoteTagsTableFilterComposer,
          $$NoteTagsTableOrderingComposer,
          $$NoteTagsTableAnnotationComposer,
          $$NoteTagsTableCreateCompanionBuilder,
          $$NoteTagsTableUpdateCompanionBuilder,
          (NoteTagRow, $$NoteTagsTableReferences),
          NoteTagRow,
          PrefetchHooks Function({bool noteTagLinksRefs})
        > {
  $$NoteTagsTableTableManager(_$AppDatabase db, $NoteTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteTagsCompanion(
                id: id,
                name: name,
                colorHex: colorHex,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int colorHex,
                Value<int> rowid = const Value.absent(),
              }) => NoteTagsCompanion.insert(
                id: id,
                name: name,
                colorHex: colorHex,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteTagsTable, NoteTagRow>(table),
                  $$NoteTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteTagLinksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (noteTagLinksRefs) db.noteTagLinks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (noteTagLinksRefs)
                    await $_getPrefetchedDataByColumns<
                      NoteTagRow,
                      $NoteTagsTable,
                      NoteTagLinkRow,
                      $NoteTagLinksTable
                    >(
                      currentTable: table,
                      referencedTable: $$NoteTagsTableReferences
                          ._noteTagLinksRefsTable(db),
                      managerFromTypedResult: (p0) => $$NoteTagsTableReferences(
                        db,
                        table,
                        p0,
                      ).noteTagLinksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'tag_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$NoteTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteTagsTable,
      NoteTagRow,
      $$NoteTagsTableFilterComposer,
      $$NoteTagsTableOrderingComposer,
      $$NoteTagsTableAnnotationComposer,
      $$NoteTagsTableCreateCompanionBuilder,
      $$NoteTagsTableUpdateCompanionBuilder,
      (NoteTagRow, $$NoteTagsTableReferences),
      NoteTagRow,
      PrefetchHooks Function({bool noteTagLinksRefs})
    >;
typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  required String id,
  Value<String?> folderId,
  required String title,
  required String contentJson,
  required String plainText,
  Value<int?> colorHex,
  Value<bool> isPinned,
  Value<int?> reminderAt,
  Value<String?> reminderRrule,
  Value<bool> showInCalendar,
  Value<int?> notificationId,
  Value<String?> linkedEventId,
  Value<int?> linkedDate,
  Value<bool> isArchived,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<String> id,
  Value<String?> folderId,
  Value<String> title,
  Value<String> contentJson,
  Value<String> plainText,
  Value<int?> colorHex,
  Value<bool> isPinned,
  Value<int?> reminderAt,
  Value<String?> reminderRrule,
  Value<bool> showInCalendar,
  Value<int?> notificationId,
  Value<String?> linkedEventId,
  Value<int?> linkedDate,
  Value<bool> isArchived,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$NotesTableReferences
    extends BaseReferences<_$AppDatabase, $NotesTable, NoteRow> {
  $$NotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NoteFoldersTable _folderIdTable(_$AppDatabase db) =>
      db.noteFolders.createAlias('notes__folder_id__note_folders__id');

  $$NoteFoldersTableProcessedTableManager? get folderId {
    final $_column = $_itemColumn<String>('folder_id');
    if ($_column == null) return null;
    final manager = $$NoteFoldersTableTableManager(
      $_db,
      $_db.noteFolders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EventsTable _linkedEventIdTable(_$AppDatabase db) =>
      db.events.createAlias('notes__linked_event_id__events__id');

  $$EventsTableProcessedTableManager? get linkedEventId {
    final $_column = $_itemColumn<String>('linked_event_id');
    if ($_column == null) return null;
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkedEventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$NoteTagLinksTable, List<NoteTagLinkRow>>
  _noteTagLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteTagLinks,
    aliasName: 'notes__id__note_tag_links__note_id',
  );

  $$NoteTagLinksTableProcessedTableManager get noteTagLinksRefs {
    final manager = $$NoteTagLinksTableTableManager(
      $_db,
      $_db.noteTagLinks,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteTagLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NoteAttachmentsTable, List<NoteAttachmentRow>>
  _noteAttachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteAttachments,
    aliasName: 'notes__id__note_attachments__note_id',
  );

  $$NoteAttachmentsTableProcessedTableManager get noteAttachmentsRefs {
    final manager = $$NoteAttachmentsTableTableManager(
      $_db,
      $_db.noteAttachments,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _noteAttachmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plainText => $composableBuilder(
    column: $table.plainText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderAt => $composableBuilder(
    column: $table.reminderAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderRrule => $composableBuilder(
    column: $table.reminderRrule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showInCalendar => $composableBuilder(
    column: $table.showInCalendar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get linkedDate => $composableBuilder(
    column: $table.linkedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NoteFoldersTableFilterComposer get folderId {
    final $$NoteFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.noteFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteFoldersTableFilterComposer(
            $db: $db,
            $table: $db.noteFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableFilterComposer get linkedEventId {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedEventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> noteTagLinksRefs(
    Expression<bool> Function($$NoteTagLinksTableFilterComposer f) f,
  ) {
    final $$NoteTagLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTagLinks,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagLinksTableFilterComposer(
            $db: $db,
            $table: $db.noteTagLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> noteAttachmentsRefs(
    Expression<bool> Function($$NoteAttachmentsTableFilterComposer f) f,
  ) {
    final $$NoteAttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteAttachments,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteAttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.noteAttachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plainText => $composableBuilder(
    column: $table.plainText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderAt => $composableBuilder(
    column: $table.reminderAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderRrule => $composableBuilder(
    column: $table.reminderRrule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showInCalendar => $composableBuilder(
    column: $table.showInCalendar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get linkedDate => $composableBuilder(
    column: $table.linkedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NoteFoldersTableOrderingComposer get folderId {
    final $$NoteFoldersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.noteFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteFoldersTableOrderingComposer(
            $db: $db,
            $table: $db.noteFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableOrderingComposer get linkedEventId {
    final $$EventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedEventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableOrderingComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plainText =>
      $composableBuilder(column: $table.plainText, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<int> get reminderAt => $composableBuilder(
    column: $table.reminderAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderRrule => $composableBuilder(
    column: $table.reminderRrule,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showInCalendar => $composableBuilder(
    column: $table.showInCalendar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get linkedDate => $composableBuilder(
    column: $table.linkedDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$NoteFoldersTableAnnotationComposer get folderId {
    final $$NoteFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.noteFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.noteFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableAnnotationComposer get linkedEventId {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedEventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> noteTagLinksRefs<T extends Object>(
    Expression<T> Function($$NoteTagLinksTableAnnotationComposer a) f,
  ) {
    final $$NoteTagLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTagLinks,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.noteTagLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> noteAttachmentsRefs<T extends Object>(
    Expression<T> Function($$NoteAttachmentsTableAnnotationComposer a) f,
  ) {
    final $$NoteAttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteAttachments,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteAttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteAttachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          NoteRow,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (NoteRow, $$NotesTableReferences),
          NoteRow,
          PrefetchHooks Function({
            bool folderId,
            bool linkedEventId,
            bool noteTagLinksRefs,
            bool noteAttachmentsRefs,
          })
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> contentJson = const Value.absent(),
                Value<String> plainText = const Value.absent(),
                Value<int?> colorHex = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<int?> reminderAt = const Value.absent(),
                Value<String?> reminderRrule = const Value.absent(),
                Value<bool> showInCalendar = const Value.absent(),
                Value<int?> notificationId = const Value.absent(),
                Value<String?> linkedEventId = const Value.absent(),
                Value<int?> linkedDate = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                folderId: folderId,
                title: title,
                contentJson: contentJson,
                plainText: plainText,
                colorHex: colorHex,
                isPinned: isPinned,
                reminderAt: reminderAt,
                reminderRrule: reminderRrule,
                showInCalendar: showInCalendar,
                notificationId: notificationId,
                linkedEventId: linkedEventId,
                linkedDate: linkedDate,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> folderId = const Value.absent(),
                required String title,
                required String contentJson,
                required String plainText,
                Value<int?> colorHex = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<int?> reminderAt = const Value.absent(),
                Value<String?> reminderRrule = const Value.absent(),
                Value<bool> showInCalendar = const Value.absent(),
                Value<int?> notificationId = const Value.absent(),
                Value<String?> linkedEventId = const Value.absent(),
                Value<int?> linkedDate = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                folderId: folderId,
                title: title,
                contentJson: contentJson,
                plainText: plainText,
                colorHex: colorHex,
                isPinned: isPinned,
                reminderAt: reminderAt,
                reminderRrule: reminderRrule,
                showInCalendar: showInCalendar,
                notificationId: notificationId,
                linkedEventId: linkedEventId,
                linkedDate: linkedDate,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, NoteRow>(table),
                  $$NotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                folderId = false,
                linkedEventId = false,
                noteTagLinksRefs = false,
                noteAttachmentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (noteTagLinksRefs) db.noteTagLinks,
                    if (noteAttachmentsRefs) db.noteAttachments,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (folderId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.folderId,
                            referencedTable: $$NotesTableReferences
                                ._folderIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._folderIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (linkedEventId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.linkedEventId,
                            referencedTable: $$NotesTableReferences
                                ._linkedEventIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._linkedEventIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (noteTagLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          NoteRow,
                          $NotesTable,
                          NoteTagLinkRow,
                          $NoteTagLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$NotesTableReferences
                              ._noteTagLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotesTableReferences(
                                db,
                                table,
                                p0,
                              ).noteTagLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                      if (noteAttachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          NoteRow,
                          $NotesTable,
                          NoteAttachmentRow,
                          $NoteAttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NotesTableReferences
                              ._noteAttachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotesTableReferences(
                                db,
                                table,
                                p0,
                              ).noteAttachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      NoteRow,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (NoteRow, $$NotesTableReferences),
      NoteRow,
      PrefetchHooks Function({
        bool folderId,
        bool linkedEventId,
        bool noteTagLinksRefs,
        bool noteAttachmentsRefs,
      })
    >;
typedef $$NoteTagLinksTableCreateCompanionBuilder =
    NoteTagLinksCompanion Function({
      required String noteId,
      required String tagId,
      Value<int> rowid,
    });
typedef $$NoteTagLinksTableUpdateCompanionBuilder =
    NoteTagLinksCompanion Function({
      Value<String> noteId,
      Value<String> tagId,
      Value<int> rowid,
    });

final class $$NoteTagLinksTableReferences
    extends BaseReferences<_$AppDatabase, $NoteTagLinksTable, NoteTagLinkRow> {
  $$NoteTagLinksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NotesTable _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('note_tag_links__note_id__notes__id');

  $$NotesTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<String>('note_id')!;

    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $NoteTagsTable _tagIdTable(_$AppDatabase db) =>
      db.noteTags.createAlias('note_tag_links__tag_id__note_tags__id');

  $$NoteTagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<String>('tag_id')!;

    final manager = $$NoteTagsTableTableManager(
      $_db,
      $_db.noteTags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteTagLinksTableFilterComposer
    extends Composer<_$AppDatabase, $NoteTagLinksTable> {
  $$NoteTagLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$NotesTableFilterComposer get noteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$NoteTagsTableFilterComposer get tagId {
    final $$NoteTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.noteTags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagsTableFilterComposer(
            $db: $db,
            $table: $db.noteTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteTagLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteTagLinksTable> {
  $$NoteTagLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$NotesTableOrderingComposer get noteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$NoteTagsTableOrderingComposer get tagId {
    final $$NoteTagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.noteTags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagsTableOrderingComposer(
            $db: $db,
            $table: $db.noteTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteTagLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteTagLinksTable> {
  $$NoteTagLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$NotesTableAnnotationComposer get noteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$NoteTagsTableAnnotationComposer get tagId {
    final $$NoteTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.noteTags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteTagLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteTagLinksTable,
          NoteTagLinkRow,
          $$NoteTagLinksTableFilterComposer,
          $$NoteTagLinksTableOrderingComposer,
          $$NoteTagLinksTableAnnotationComposer,
          $$NoteTagLinksTableCreateCompanionBuilder,
          $$NoteTagLinksTableUpdateCompanionBuilder,
          (NoteTagLinkRow, $$NoteTagLinksTableReferences),
          NoteTagLinkRow,
          PrefetchHooks Function({bool noteId, bool tagId})
        > {
  $$NoteTagLinksTableTableManager(_$AppDatabase db, $NoteTagLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteTagLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteTagLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteTagLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> noteId = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteTagLinksCompanion(
                noteId: noteId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noteId,
                required String tagId,
                Value<int> rowid = const Value.absent(),
              }) => NoteTagLinksCompanion.insert(
                noteId: noteId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteTagLinksTable, NoteTagLinkRow>(table),
                  $$NoteTagLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (noteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noteId,
                        referencedTable: $$NoteTagLinksTableReferences
                            ._noteIdTable(db),
                        referencedColumn: $$NoteTagLinksTableReferences
                            ._noteIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$NoteTagLinksTableReferences
                            ._tagIdTable(db),
                        referencedColumn: $$NoteTagLinksTableReferences
                            ._tagIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NoteTagLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteTagLinksTable,
      NoteTagLinkRow,
      $$NoteTagLinksTableFilterComposer,
      $$NoteTagLinksTableOrderingComposer,
      $$NoteTagLinksTableAnnotationComposer,
      $$NoteTagLinksTableCreateCompanionBuilder,
      $$NoteTagLinksTableUpdateCompanionBuilder,
      (NoteTagLinkRow, $$NoteTagLinksTableReferences),
      NoteTagLinkRow,
      PrefetchHooks Function({bool noteId, bool tagId})
    >;
typedef $$NoteAttachmentsTableCreateCompanionBuilder =
    NoteAttachmentsCompanion Function({
      required String id,
      required String noteId,
      required String filePath,
      required String mimeType,
      Value<int> sortOrder,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$NoteAttachmentsTableUpdateCompanionBuilder =
    NoteAttachmentsCompanion Function({
      Value<String> id,
      Value<String> noteId,
      Value<String> filePath,
      Value<String> mimeType,
      Value<int> sortOrder,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$NoteAttachmentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $NoteAttachmentsTable,
          NoteAttachmentRow
        > {
  $$NoteAttachmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $NotesTable _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('note_attachments__note_id__notes__id');

  $$NotesTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<String>('note_id')!;

    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteAttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteAttachmentsTable> {
  $$NoteAttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NotesTableFilterComposer get noteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteAttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteAttachmentsTable> {
  $$NoteAttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NotesTableOrderingComposer get noteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteAttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteAttachmentsTable> {
  $$NoteAttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$NotesTableAnnotationComposer get noteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteAttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteAttachmentsTable,
          NoteAttachmentRow,
          $$NoteAttachmentsTableFilterComposer,
          $$NoteAttachmentsTableOrderingComposer,
          $$NoteAttachmentsTableAnnotationComposer,
          $$NoteAttachmentsTableCreateCompanionBuilder,
          $$NoteAttachmentsTableUpdateCompanionBuilder,
          (NoteAttachmentRow, $$NoteAttachmentsTableReferences),
          NoteAttachmentRow,
          PrefetchHooks Function({bool noteId})
        > {
  $$NoteAttachmentsTableTableManager(
    _$AppDatabase db,
    $NoteAttachmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteAttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteAttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteAttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteAttachmentsCompanion(
                id: id,
                noteId: noteId,
                filePath: filePath,
                mimeType: mimeType,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String noteId,
                required String filePath,
                required String mimeType,
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteAttachmentsCompanion.insert(
                id: id,
                noteId: noteId,
                filePath: filePath,
                mimeType: mimeType,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteAttachmentsTable, NoteAttachmentRow>(table),
                  $$NoteAttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (noteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noteId,
                        referencedTable: $$NoteAttachmentsTableReferences
                            ._noteIdTable(db),
                        referencedColumn: $$NoteAttachmentsTableReferences
                            ._noteIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NoteAttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteAttachmentsTable,
      NoteAttachmentRow,
      $$NoteAttachmentsTableFilterComposer,
      $$NoteAttachmentsTableOrderingComposer,
      $$NoteAttachmentsTableAnnotationComposer,
      $$NoteAttachmentsTableCreateCompanionBuilder,
      $$NoteAttachmentsTableUpdateCompanionBuilder,
      (NoteAttachmentRow, $$NoteAttachmentsTableReferences),
      NoteAttachmentRow,
      PrefetchHooks Function({bool noteId})
    >;
typedef $$HolidayCacheTableCreateCompanionBuilder =
    HolidayCacheCompanion Function({
      required String id,
      Value<String> countryCode,
      Value<String?> regionCode,
      required String dateIso,
      required String name,
      required int year,
      Value<int> rowid,
    });
typedef $$HolidayCacheTableUpdateCompanionBuilder =
    HolidayCacheCompanion Function({
      Value<String> id,
      Value<String> countryCode,
      Value<String?> regionCode,
      Value<String> dateIso,
      Value<String> name,
      Value<int> year,
      Value<int> rowid,
    });

class $$HolidayCacheTableFilterComposer
    extends Composer<_$AppDatabase, $HolidayCacheTable> {
  $$HolidayCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regionCode => $composableBuilder(
    column: $table.regionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateIso => $composableBuilder(
    column: $table.dateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HolidayCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $HolidayCacheTable> {
  $$HolidayCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regionCode => $composableBuilder(
    column: $table.regionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateIso => $composableBuilder(
    column: $table.dateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HolidayCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $HolidayCacheTable> {
  $$HolidayCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get regionCode => $composableBuilder(
    column: $table.regionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dateIso =>
      $composableBuilder(column: $table.dateIso, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);
}

class $$HolidayCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HolidayCacheTable,
          HolidayCacheRow,
          $$HolidayCacheTableFilterComposer,
          $$HolidayCacheTableOrderingComposer,
          $$HolidayCacheTableAnnotationComposer,
          $$HolidayCacheTableCreateCompanionBuilder,
          $$HolidayCacheTableUpdateCompanionBuilder,
          (
            HolidayCacheRow,
            BaseReferences<_$AppDatabase, $HolidayCacheTable, HolidayCacheRow>,
          ),
          HolidayCacheRow,
          PrefetchHooks Function()
        > {
  $$HolidayCacheTableTableManager(_$AppDatabase db, $HolidayCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HolidayCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HolidayCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HolidayCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<String?> regionCode = const Value.absent(),
                Value<String> dateIso = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HolidayCacheCompanion(
                id: id,
                countryCode: countryCode,
                regionCode: regionCode,
                dateIso: dateIso,
                name: name,
                year: year,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> countryCode = const Value.absent(),
                Value<String?> regionCode = const Value.absent(),
                required String dateIso,
                required String name,
                required int year,
                Value<int> rowid = const Value.absent(),
              }) => HolidayCacheCompanion.insert(
                id: id,
                countryCode: countryCode,
                regionCode: regionCode,
                dateIso: dateIso,
                name: name,
                year: year,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HolidayCacheTable, HolidayCacheRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HolidayCacheTable,
                    HolidayCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HolidayCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HolidayCacheTable,
      HolidayCacheRow,
      $$HolidayCacheTableFilterComposer,
      $$HolidayCacheTableOrderingComposer,
      $$HolidayCacheTableAnnotationComposer,
      $$HolidayCacheTableCreateCompanionBuilder,
      $$HolidayCacheTableUpdateCompanionBuilder,
      (
        HolidayCacheRow,
        BaseReferences<_$AppDatabase, $HolidayCacheTable, HolidayCacheRow>,
      ),
      HolidayCacheRow,
      PrefetchHooks Function()
    >;
typedef $$WeatherCacheTableCreateCompanionBuilder =
    WeatherCacheCompanion Function({
      Value<int> id,
      required double latitude,
      required double longitude,
      required String cityName,
      required double temperatureC,
      required int weatherCode,
      required double tempMinC,
      required double tempMaxC,
      required int fetchedAt,
    });
typedef $$WeatherCacheTableUpdateCompanionBuilder =
    WeatherCacheCompanion Function({
      Value<int> id,
      Value<double> latitude,
      Value<double> longitude,
      Value<String> cityName,
      Value<double> temperatureC,
      Value<int> weatherCode,
      Value<double> tempMinC,
      Value<double> tempMaxC,
      Value<int> fetchedAt,
    });

class $$WeatherCacheTableFilterComposer
    extends Composer<_$AppDatabase, $WeatherCacheTable> {
  $$WeatherCacheTableFilterComposer({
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

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cityName => $composableBuilder(
    column: $table.cityName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weatherCode => $composableBuilder(
    column: $table.weatherCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tempMinC => $composableBuilder(
    column: $table.tempMinC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tempMaxC => $composableBuilder(
    column: $table.tempMaxC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeatherCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $WeatherCacheTable> {
  $$WeatherCacheTableOrderingComposer({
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

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cityName => $composableBuilder(
    column: $table.cityName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weatherCode => $composableBuilder(
    column: $table.weatherCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tempMinC => $composableBuilder(
    column: $table.tempMinC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tempMaxC => $composableBuilder(
    column: $table.tempMaxC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeatherCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeatherCacheTable> {
  $$WeatherCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get cityName =>
      $composableBuilder(column: $table.cityName, builder: (column) => column);

  GeneratedColumn<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weatherCode => $composableBuilder(
    column: $table.weatherCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get tempMinC =>
      $composableBuilder(column: $table.tempMinC, builder: (column) => column);

  GeneratedColumn<double> get tempMaxC =>
      $composableBuilder(column: $table.tempMaxC, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$WeatherCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeatherCacheTable,
          WeatherCacheRow,
          $$WeatherCacheTableFilterComposer,
          $$WeatherCacheTableOrderingComposer,
          $$WeatherCacheTableAnnotationComposer,
          $$WeatherCacheTableCreateCompanionBuilder,
          $$WeatherCacheTableUpdateCompanionBuilder,
          (
            WeatherCacheRow,
            BaseReferences<_$AppDatabase, $WeatherCacheTable, WeatherCacheRow>,
          ),
          WeatherCacheRow,
          PrefetchHooks Function()
        > {
  $$WeatherCacheTableTableManager(_$AppDatabase db, $WeatherCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeatherCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeatherCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeatherCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String> cityName = const Value.absent(),
                Value<double> temperatureC = const Value.absent(),
                Value<int> weatherCode = const Value.absent(),
                Value<double> tempMinC = const Value.absent(),
                Value<double> tempMaxC = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
              }) => WeatherCacheCompanion(
                id: id,
                latitude: latitude,
                longitude: longitude,
                cityName: cityName,
                temperatureC: temperatureC,
                weatherCode: weatherCode,
                tempMinC: tempMinC,
                tempMaxC: tempMaxC,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double latitude,
                required double longitude,
                required String cityName,
                required double temperatureC,
                required int weatherCode,
                required double tempMinC,
                required double tempMaxC,
                required int fetchedAt,
              }) => WeatherCacheCompanion.insert(
                id: id,
                latitude: latitude,
                longitude: longitude,
                cityName: cityName,
                temperatureC: temperatureC,
                weatherCode: weatherCode,
                tempMinC: tempMinC,
                tempMaxC: tempMaxC,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeatherCacheTable, WeatherCacheRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WeatherCacheTable,
                    WeatherCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeatherCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeatherCacheTable,
      WeatherCacheRow,
      $$WeatherCacheTableFilterComposer,
      $$WeatherCacheTableOrderingComposer,
      $$WeatherCacheTableAnnotationComposer,
      $$WeatherCacheTableCreateCompanionBuilder,
      $$WeatherCacheTableUpdateCompanionBuilder,
      (
        WeatherCacheRow,
        BaseReferences<_$AppDatabase, $WeatherCacheTable, WeatherCacheRow>,
      ),
      WeatherCacheRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<String> themeMode,
      Value<String> localeCode,
      Value<int> firstDayOfWeek,
      Value<String> weekendDaysJson,
      Value<bool> showWeekNumbers,
      Value<bool> showImportantDatesInMonth,
      Value<bool> lockTimezone,
      Value<String?> lockedTimezoneId,
      Value<int> defaultReminderMinutes,
      Value<int> allDayReminderMinutes,
      Value<bool> notificationsEnabled,
      Value<bool> contactsSyncEnabled,
      Value<String> holidayCountryCode,
      Value<bool> holidaysEnabled,
      Value<bool> showIgnoredEvents,
      Value<bool> showTasksInCalendar,
      Value<bool> showNotesInCalendar,
      Value<bool> weatherUseGps,
      Value<String?> weatherManualCity,
      Value<double?> weatherManualLat,
      Value<double?> weatherManualLon,
      Value<String> weatherUnit,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<String> themeMode,
      Value<String> localeCode,
      Value<int> firstDayOfWeek,
      Value<String> weekendDaysJson,
      Value<bool> showWeekNumbers,
      Value<bool> showImportantDatesInMonth,
      Value<bool> lockTimezone,
      Value<String?> lockedTimezoneId,
      Value<int> defaultReminderMinutes,
      Value<int> allDayReminderMinutes,
      Value<bool> notificationsEnabled,
      Value<bool> contactsSyncEnabled,
      Value<String> holidayCountryCode,
      Value<bool> holidaysEnabled,
      Value<bool> showIgnoredEvents,
      Value<bool> showTasksInCalendar,
      Value<bool> showNotesInCalendar,
      Value<bool> weatherUseGps,
      Value<String?> weatherManualCity,
      Value<double?> weatherManualLat,
      Value<double?> weatherManualLon,
      Value<String> weatherUnit,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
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

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstDayOfWeek => $composableBuilder(
    column: $table.firstDayOfWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekendDaysJson => $composableBuilder(
    column: $table.weekendDaysJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showWeekNumbers => $composableBuilder(
    column: $table.showWeekNumbers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showImportantDatesInMonth => $composableBuilder(
    column: $table.showImportantDatesInMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lockTimezone => $composableBuilder(
    column: $table.lockTimezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lockedTimezoneId => $composableBuilder(
    column: $table.lockedTimezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultReminderMinutes => $composableBuilder(
    column: $table.defaultReminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get allDayReminderMinutes => $composableBuilder(
    column: $table.allDayReminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get contactsSyncEnabled => $composableBuilder(
    column: $table.contactsSyncEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get holidayCountryCode => $composableBuilder(
    column: $table.holidayCountryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get holidaysEnabled => $composableBuilder(
    column: $table.holidaysEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showIgnoredEvents => $composableBuilder(
    column: $table.showIgnoredEvents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showTasksInCalendar => $composableBuilder(
    column: $table.showTasksInCalendar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showNotesInCalendar => $composableBuilder(
    column: $table.showNotesInCalendar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weatherUseGps => $composableBuilder(
    column: $table.weatherUseGps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weatherManualCity => $composableBuilder(
    column: $table.weatherManualCity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weatherManualLat => $composableBuilder(
    column: $table.weatherManualLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weatherManualLon => $composableBuilder(
    column: $table.weatherManualLon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weatherUnit => $composableBuilder(
    column: $table.weatherUnit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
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

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstDayOfWeek => $composableBuilder(
    column: $table.firstDayOfWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekendDaysJson => $composableBuilder(
    column: $table.weekendDaysJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showWeekNumbers => $composableBuilder(
    column: $table.showWeekNumbers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showImportantDatesInMonth => $composableBuilder(
    column: $table.showImportantDatesInMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lockTimezone => $composableBuilder(
    column: $table.lockTimezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lockedTimezoneId => $composableBuilder(
    column: $table.lockedTimezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultReminderMinutes => $composableBuilder(
    column: $table.defaultReminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get allDayReminderMinutes => $composableBuilder(
    column: $table.allDayReminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get contactsSyncEnabled => $composableBuilder(
    column: $table.contactsSyncEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get holidayCountryCode => $composableBuilder(
    column: $table.holidayCountryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get holidaysEnabled => $composableBuilder(
    column: $table.holidaysEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showIgnoredEvents => $composableBuilder(
    column: $table.showIgnoredEvents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showTasksInCalendar => $composableBuilder(
    column: $table.showTasksInCalendar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showNotesInCalendar => $composableBuilder(
    column: $table.showNotesInCalendar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weatherUseGps => $composableBuilder(
    column: $table.weatherUseGps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weatherManualCity => $composableBuilder(
    column: $table.weatherManualCity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weatherManualLat => $composableBuilder(
    column: $table.weatherManualLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weatherManualLon => $composableBuilder(
    column: $table.weatherManualLon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weatherUnit => $composableBuilder(
    column: $table.weatherUnit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstDayOfWeek => $composableBuilder(
    column: $table.firstDayOfWeek,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weekendDaysJson => $composableBuilder(
    column: $table.weekendDaysJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showWeekNumbers => $composableBuilder(
    column: $table.showWeekNumbers,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showImportantDatesInMonth => $composableBuilder(
    column: $table.showImportantDatesInMonth,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lockTimezone => $composableBuilder(
    column: $table.lockTimezone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lockedTimezoneId => $composableBuilder(
    column: $table.lockedTimezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultReminderMinutes => $composableBuilder(
    column: $table.defaultReminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get allDayReminderMinutes => $composableBuilder(
    column: $table.allDayReminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get contactsSyncEnabled => $composableBuilder(
    column: $table.contactsSyncEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get holidayCountryCode => $composableBuilder(
    column: $table.holidayCountryCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get holidaysEnabled => $composableBuilder(
    column: $table.holidaysEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showIgnoredEvents => $composableBuilder(
    column: $table.showIgnoredEvents,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showTasksInCalendar => $composableBuilder(
    column: $table.showTasksInCalendar,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showNotesInCalendar => $composableBuilder(
    column: $table.showNotesInCalendar,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get weatherUseGps => $composableBuilder(
    column: $table.weatherUseGps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weatherManualCity => $composableBuilder(
    column: $table.weatherManualCity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weatherManualLat => $composableBuilder(
    column: $table.weatherManualLat,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weatherManualLon => $composableBuilder(
    column: $table.weatherManualLon,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weatherUnit => $composableBuilder(
    column: $table.weatherUnit,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsRow,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingsRow
            >,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> localeCode = const Value.absent(),
                Value<int> firstDayOfWeek = const Value.absent(),
                Value<String> weekendDaysJson = const Value.absent(),
                Value<bool> showWeekNumbers = const Value.absent(),
                Value<bool> showImportantDatesInMonth = const Value.absent(),
                Value<bool> lockTimezone = const Value.absent(),
                Value<String?> lockedTimezoneId = const Value.absent(),
                Value<int> defaultReminderMinutes = const Value.absent(),
                Value<int> allDayReminderMinutes = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<bool> contactsSyncEnabled = const Value.absent(),
                Value<String> holidayCountryCode = const Value.absent(),
                Value<bool> holidaysEnabled = const Value.absent(),
                Value<bool> showIgnoredEvents = const Value.absent(),
                Value<bool> showTasksInCalendar = const Value.absent(),
                Value<bool> showNotesInCalendar = const Value.absent(),
                Value<bool> weatherUseGps = const Value.absent(),
                Value<String?> weatherManualCity = const Value.absent(),
                Value<double?> weatherManualLat = const Value.absent(),
                Value<double?> weatherManualLon = const Value.absent(),
                Value<String> weatherUnit = const Value.absent(),
              }) => AppSettingsTableCompanion(
                id: id,
                themeMode: themeMode,
                localeCode: localeCode,
                firstDayOfWeek: firstDayOfWeek,
                weekendDaysJson: weekendDaysJson,
                showWeekNumbers: showWeekNumbers,
                showImportantDatesInMonth: showImportantDatesInMonth,
                lockTimezone: lockTimezone,
                lockedTimezoneId: lockedTimezoneId,
                defaultReminderMinutes: defaultReminderMinutes,
                allDayReminderMinutes: allDayReminderMinutes,
                notificationsEnabled: notificationsEnabled,
                contactsSyncEnabled: contactsSyncEnabled,
                holidayCountryCode: holidayCountryCode,
                holidaysEnabled: holidaysEnabled,
                showIgnoredEvents: showIgnoredEvents,
                showTasksInCalendar: showTasksInCalendar,
                showNotesInCalendar: showNotesInCalendar,
                weatherUseGps: weatherUseGps,
                weatherManualCity: weatherManualCity,
                weatherManualLat: weatherManualLat,
                weatherManualLon: weatherManualLon,
                weatherUnit: weatherUnit,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> localeCode = const Value.absent(),
                Value<int> firstDayOfWeek = const Value.absent(),
                Value<String> weekendDaysJson = const Value.absent(),
                Value<bool> showWeekNumbers = const Value.absent(),
                Value<bool> showImportantDatesInMonth = const Value.absent(),
                Value<bool> lockTimezone = const Value.absent(),
                Value<String?> lockedTimezoneId = const Value.absent(),
                Value<int> defaultReminderMinutes = const Value.absent(),
                Value<int> allDayReminderMinutes = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<bool> contactsSyncEnabled = const Value.absent(),
                Value<String> holidayCountryCode = const Value.absent(),
                Value<bool> holidaysEnabled = const Value.absent(),
                Value<bool> showIgnoredEvents = const Value.absent(),
                Value<bool> showTasksInCalendar = const Value.absent(),
                Value<bool> showNotesInCalendar = const Value.absent(),
                Value<bool> weatherUseGps = const Value.absent(),
                Value<String?> weatherManualCity = const Value.absent(),
                Value<double?> weatherManualLat = const Value.absent(),
                Value<double?> weatherManualLon = const Value.absent(),
                Value<String> weatherUnit = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                id: id,
                themeMode: themeMode,
                localeCode: localeCode,
                firstDayOfWeek: firstDayOfWeek,
                weekendDaysJson: weekendDaysJson,
                showWeekNumbers: showWeekNumbers,
                showImportantDatesInMonth: showImportantDatesInMonth,
                lockTimezone: lockTimezone,
                lockedTimezoneId: lockedTimezoneId,
                defaultReminderMinutes: defaultReminderMinutes,
                allDayReminderMinutes: allDayReminderMinutes,
                notificationsEnabled: notificationsEnabled,
                contactsSyncEnabled: contactsSyncEnabled,
                holidayCountryCode: holidayCountryCode,
                holidaysEnabled: holidaysEnabled,
                showIgnoredEvents: showIgnoredEvents,
                showTasksInCalendar: showTasksInCalendar,
                showNotesInCalendar: showNotesInCalendar,
                weatherUseGps: weatherUseGps,
                weatherManualCity: weatherManualCity,
                weatherManualLat: weatherManualLat,
                weatherManualLon: weatherManualLon,
                weatherUnit: weatherUnit,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTableTable,
                    AppSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsRow,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalCalendarsTableTableManager get localCalendars =>
      $$LocalCalendarsTableTableManager(_db, _db.localCalendars);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$EventExtensionsTableTableManager get eventExtensions =>
      $$EventExtensionsTableTableManager(_db, _db.eventExtensions);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$TaskListsTableTableManager get taskLists =>
      $$TaskListsTableTableManager(_db, _db.taskLists);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$SubtasksTableTableManager get subtasks =>
      $$SubtasksTableTableManager(_db, _db.subtasks);
  $$NoteFoldersTableTableManager get noteFolders =>
      $$NoteFoldersTableTableManager(_db, _db.noteFolders);
  $$NoteTagsTableTableManager get noteTags =>
      $$NoteTagsTableTableManager(_db, _db.noteTags);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$NoteTagLinksTableTableManager get noteTagLinks =>
      $$NoteTagLinksTableTableManager(_db, _db.noteTagLinks);
  $$NoteAttachmentsTableTableManager get noteAttachments =>
      $$NoteAttachmentsTableTableManager(_db, _db.noteAttachments);
  $$HolidayCacheTableTableManager get holidayCache =>
      $$HolidayCacheTableTableManager(_db, _db.holidayCache);
  $$WeatherCacheTableTableManager get weatherCache =>
      $$WeatherCacheTableTableManager(_db, _db.weatherCache);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}
