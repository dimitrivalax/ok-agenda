// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/daos/cache_dao.dart';
import 'package:ok_agenda/core/database/daos/calendar_dao.dart';
import 'package:ok_agenda/core/database/daos/note_dao.dart';
import 'package:ok_agenda/core/database/daos/settings_dao.dart';
import 'package:ok_agenda/core/database/daos/task_dao.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/database/tables/tables.dart';

part 'app_database.g.dart';

/// Local SQLite database powered by Drift for Ok-Agenda.
@DriftDatabase(
  tables: [
    LocalCalendars,
    Events,
    EventExtensions,
    Reminders,
    TaskLists,
    Tasks,
    Subtasks,
    NoteFolders,
    NoteTags,
    Notes,
    NoteTagLinks,
    NoteAttachments,
    HolidayCache,
    WeatherCache,
    AppSettingsTable,
  ],
  daos: [CalendarDao, TaskDao, NoteDao, CacheDao, SettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(
    super.e, {
    this.seedDefaultTaskLists = true,
    this.clock = const SystemClock(),
  });

  /// Opens the persistent on-device SQLite database (`ok_agenda.sqlite`).
  factory AppDatabase.open({
    bool seedDefaultTaskLists = true,
    Clock clock = const SystemClock(),
  }) {
    return AppDatabase(
      driftDatabase(name: 'ok_agenda'),
      seedDefaultTaskLists: seedDefaultTaskLists,
      clock: clock,
    );
  }

  /// Opens an isolated in-memory SQLite database for deterministic tests.
  factory AppDatabase.memory({
    bool seedDefaultTaskLists = true,
    Clock clock = const SystemClock(),
  }) {
    return AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
      seedDefaultTaskLists: seedDefaultTaskLists,
      clock: clock,
    );
  }

  /// Whether default task lists (`Personnel`, `Travail`, `Courses`) are seeded on create.
  final bool seedDefaultTaskLists;

  /// Time source used for default seed timestamps.
  final Clock clock;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedDefaults();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _seedDefaults() async {
    final nowMs = clock.now().toUtc().millisecondsSinceEpoch;

    await into(localCalendars).insert(
      LocalCalendarsCompanion.insert(
        id: DatabaseDefaults.defaultCalendarId,
        name: DatabaseDefaults.defaultCalendarName,
        colorHex: DatabaseDefaults.defaultCalendarColorHex,
        sourceType: DatabaseDefaults.sourceTypeLocal,
        isVisible: const Value(true),
        isDefault: const Value(true),
        isReadOnly: const Value(false),
        createdAt: nowMs,
      ),
      mode: InsertMode.insertOrIgnore,
    );

    await into(appSettingsTable).insert(
      const AppSettingsTableCompanion(
        id: Value(DatabaseDefaults.singletonRowId),
      ),
      mode: InsertMode.insertOrIgnore,
    );

    if (!seedDefaultTaskLists) {
      return;
    }

    await batch((b) {
      b.insertAll(taskLists, [
        TaskListsCompanion.insert(
          id: DatabaseDefaults.defaultTaskListPersonalId,
          name: DatabaseDefaults.defaultTaskListPersonalName,
          colorHex: DatabaseDefaults.defaultTaskListPersonalColorHex,
          iconName: 'person',
          sortOrder: const Value(0),
          createdAt: nowMs,
        ),
        TaskListsCompanion.insert(
          id: DatabaseDefaults.defaultTaskListWorkId,
          name: DatabaseDefaults.defaultTaskListWorkName,
          colorHex: DatabaseDefaults.defaultTaskListWorkColorHex,
          iconName: 'work',
          sortOrder: const Value(1),
          createdAt: nowMs,
        ),
        TaskListsCompanion.insert(
          id: DatabaseDefaults.defaultTaskListShoppingId,
          name: DatabaseDefaults.defaultTaskListShoppingName,
          colorHex: DatabaseDefaults.defaultTaskListShoppingColorHex,
          iconName: 'shopping_cart',
          sortOrder: const Value(2),
          createdAt: nowMs,
        ),
      ], mode: InsertMode.insertOrIgnore);
    });
  }
}
