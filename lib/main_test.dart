// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

// ignore: depend_on_referenced_packages — dev-only E2E/MCP entry point.
import 'package:flutter_driver/driver_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/features/my_day/data/my_day_providers.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';

/// Dedicated entry point for Flutter Driver / MCP interactive exploration and E2E tests.
void main() {
  enableFlutterDriverExtension();
  WidgetsFlutterBinding.ensureInitialized();

  final fixedClock = FixedClock(DateTime(2026, 12, 18, 8, 30));

  runApp(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(fixedClock),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.memory(
            seedDefaultTaskLists: false,
            clock: fixedClock,
          );
          ref.onDispose(() {
            unawaited(db.close());
          });
          return db;
        }),
        weatherRepositoryProvider.overrideWithValue(
          _DeterministicTestWeatherRepository(clock: fixedClock),
        ),
      ],
      child: const OkAgendaApp(),
    ),
  );
}

final class _DeterministicTestWeatherRepository implements WeatherRepository {
  _DeterministicTestWeatherRepository({required this.clock});

  final Clock clock;

  @override
  Future<void> clearCache() async {}

  @override
  Future<WeatherSnapshot?> getCachedWeather() async => _buildSnapshot();

  @override
  Future<WeatherState> getWeather({
    required AppSettings settings,
    bool forceRefresh = false,
    bool requestGpsPermission = false,
  }) async {
    return WeatherLoaded(snapshot: _buildSnapshot(settings: settings));
  }

  @override
  Future<List<GeocodingCity>> searchCities(
    String query, {
    String language = 'fr',
  }) async {
    return const <GeocodingCity>[
      GeocodingCity(
        name: 'Paris',
        latitude: 48.8566,
        longitude: 2.3522,
        country: 'France',
        countryCode: 'FR',
        admin1: 'Île-de-France',
      ),
      GeocodingCity(
        name: 'Lyon',
        latitude: 45.7640,
        longitude: 4.8357,
        country: 'France',
        countryCode: 'FR',
        admin1: 'Auvergne-Rhône-Alpes',
      ),
    ];
  }

  WeatherSnapshot _buildSnapshot({AppSettings? settings}) {
    final now = clock.now();
    return WeatherSnapshot(
      latitude: settings?.weatherManualLat ?? 48.8566,
      longitude: settings?.weatherManualLon ?? 2.3522,
      cityName: settings?.weatherManualCity ?? 'Paris',
      temperatureC: 12,
      apparentTemperatureC: 10,
      weatherCode: 2,
      tempMinC: 7,
      tempMaxC: 14,
      fetchedAt: now.toUtc(),
      tomorrowForecast: DailyWeatherForecast(
        date: DateTime(now.year, now.month, now.day + 1),
        weatherCode: 61,
        tempMinC: 6,
        tempMaxC: 13,
      ),
    );
  }
}
