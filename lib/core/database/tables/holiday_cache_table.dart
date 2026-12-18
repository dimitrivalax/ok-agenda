// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';

/// Local cache of national and regional public holidays (`holiday_cache`).
@DataClassName('HolidayCacheRow')
@TableIndex(name: 'idx_holiday_cache_date_iso', columns: {#dateIso})
class HolidayCache extends Table {
  @override
  String get tableName => 'holiday_cache';

  /// Composite primary key `<countryCode>:<region>:<dateIso>:<slug>`.
  TextColumn get id => text()();

  /// ISO 3166-1 alpha-2 country code (default `'FR'`).
  TextColumn get countryCode => text().withDefault(const Constant('FR'))();

  /// Optional regional code (e.g. `'FR-ALSACE'`).
  TextColumn get regionCode => text().nullable()();

  /// ISO date string (`YYYY-MM-DD`).
  TextColumn get dateIso => text()();

  /// Localized holiday name.
  TextColumn get name => text()();

  /// Calendar year.
  IntColumn get year => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
