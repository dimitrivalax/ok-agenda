// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';

/// Singleton cache row (`id = 1`) for Open-Meteo weather snapshots (`weather_cache`).
@DataClassName('WeatherCacheRow')
class WeatherCache extends Table {
  @override
  String get tableName => 'weather_cache';

  /// Singleton primary key (`1`).
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Cached latitude.
  RealColumn get latitude => real()();

  /// Cached longitude.
  RealColumn get longitude => real()();

  /// Display city name.
  TextColumn get cityName => text()();

  /// Current temperature in degrees Celsius.
  RealColumn get temperatureC => real()();

  /// WMO weather interpretation code from Open-Meteo.
  IntColumn get weatherCode => integer()();

  /// Daily minimum temperature in degrees Celsius.
  RealColumn get tempMinC => real()();

  /// Daily maximum temperature in degrees Celsius.
  RealColumn get tempMaxC => real()();

  /// Timestamp when weather was fetched in epoch milliseconds UTC.
  IntColumn get fetchedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
