// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/database/tables/tables.dart';

part 'cache_dao.g.dart';

/// Reactive DAO for offline holiday cache and singleton weather cache.
@DriftAccessor(tables: [HolidayCache, WeatherCache])
class CacheDao extends DatabaseAccessor<AppDatabase> with _$CacheDaoMixin {
  CacheDao(super.db);

  // ---------------------------------------------------------------------------
  // Holiday cache
  // ---------------------------------------------------------------------------

  Stream<List<HolidayCacheRow>> watchHolidaysForYear(
    int year, {
    String countryCode = 'FR',
    String? regionCode,
  }) {
    return (select(holidayCache)
          ..where((t) {
            Expression<bool> predicate =
                t.year.equals(year) & t.countryCode.equals(countryCode);
            if (regionCode == null) {
              predicate = predicate & t.regionCode.isNull();
            } else {
              predicate =
                  predicate &
                  (t.regionCode.isNull() | t.regionCode.equals(regionCode));
            }
            return predicate;
          })
          ..orderBy([(t) => OrderingTerm(expression: t.dateIso)]))
        .watch();
  }

  Stream<List<HolidayCacheRow>> watchHolidaysInDateRange(
    String startDateIso,
    String endDateIso, {
    String countryCode = 'FR',
    String? regionCode,
  }) {
    return (select(holidayCache)
          ..where((t) {
            Expression<bool> predicate =
                t.countryCode.equals(countryCode) &
                t.dateIso.isBiggerOrEqualValue(startDateIso) &
                t.dateIso.isSmallerOrEqualValue(endDateIso);
            if (regionCode == null) {
              predicate = predicate & t.regionCode.isNull();
            } else {
              predicate =
                  predicate &
                  (t.regionCode.isNull() | t.regionCode.equals(regionCode));
            }
            return predicate;
          })
          ..orderBy([(t) => OrderingTerm(expression: t.dateIso)]))
        .watch();
  }

  Future<void> upsertHoliday(HolidayCacheCompanion entry) {
    return into(holidayCache).insertOnConflictUpdate(entry);
  }

  Future<void> replaceHolidaysForYear(
    int year,
    String countryCode,
    List<HolidayCacheCompanion> entries,
  ) {
    return transaction(() async {
      await (delete(holidayCache)..where(
            (t) => t.year.equals(year) & t.countryCode.equals(countryCode),
          ))
          .go();
      if (entries.isNotEmpty) {
        await batch((b) {
          b.insertAllOnConflictUpdate(holidayCache, entries);
        });
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Weather cache (singleton id = 1)
  // ---------------------------------------------------------------------------

  Stream<WeatherCacheRow?> watchWeatherCache() {
    return (select(weatherCache)
          ..where((t) => t.id.equals(DatabaseDefaults.singletonRowId)))
        .watch()
        .map((rows) => rows.isEmpty ? null : rows.single);
  }

  Future<WeatherCacheRow?> getWeatherCache() {
    return (select(weatherCache)
          ..where((t) => t.id.equals(DatabaseDefaults.singletonRowId)))
        .getSingleOrNull();
  }

  Future<void> upsertWeatherCache(WeatherCacheCompanion entry) {
    return into(weatherCache).insertOnConflictUpdate(
      entry.copyWith(id: const Value(DatabaseDefaults.singletonRowId)),
    );
  }

  Future<int> clearWeatherCache() {
    return (delete(
      weatherCache,
    )..where((t) => t.id.equals(DatabaseDefaults.singletonRowId))).go();
  }
}
