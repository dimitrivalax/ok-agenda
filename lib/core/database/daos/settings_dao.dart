// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/database/tables/tables.dart';

part 'settings_dao.g.dart';

/// Reactive DAO for the singleton `app_settings` row (`id = 1`).
@DriftAccessor(tables: [AppSettingsTable])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Future<void> ensureSettingsRow() {
    return into(appSettingsTable).insert(
      const AppSettingsTableCompanion(
        id: Value(DatabaseDefaults.singletonRowId),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Stream<AppSettingsRow> watchSettings() {
    return (select(appSettingsTable)
          ..where((t) => t.id.equals(DatabaseDefaults.singletonRowId)))
        .watchSingle();
  }

  Future<AppSettingsRow> getSettings() async {
    await ensureSettingsRow();
    return (select(
      appSettingsTable,
    )..where((t) => t.id.equals(DatabaseDefaults.singletonRowId))).getSingle();
  }

  Future<void> upsertSettings(AppSettingsTableCompanion entry) {
    return into(appSettingsTable).insertOnConflictUpdate(
      entry.copyWith(id: const Value(DatabaseDefaults.singletonRowId)),
    );
  }

  Future<void> resetSettings() {
    return transaction(() async {
      await (delete(
        appSettingsTable,
      )..where((t) => t.id.equals(DatabaseDefaults.singletonRowId))).go();
      await ensureSettingsRow();
    });
  }
}
