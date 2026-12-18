// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/features/my_day/data/open_meteo_service.dart';
import 'package:ok_agenda/features/my_day/data/weather_repository_impl.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';

final class _FakeOpenMeteoService extends OpenMeteoService {
  _FakeOpenMeteoService({required this.onFetch});

  int fetchCount = 0;
  Future<OpenMeteoForecastDto> Function(double lat, double lon) onFetch;

  @override
  Future<OpenMeteoForecastDto> fetchForecast({
    required double latitude,
    required double longitude,
  }) async {
    fetchCount++;
    return onFetch(latitude, longitude);
  }
}

final class _FakeLocationGateway implements LocationGateway {
  _FakeLocationGateway(this.result);

  LocationResult result;
  bool lastRequestPermission = false;

  @override
  Future<LocationResult> getCurrentPosition({
    bool requestPermission = false,
  }) async {
    lastRequestPermission = requestPermission;
    return result;
  }
}

OpenMeteoForecastDto _sampleDto({
  double lat = 48.8566,
  double lon = 2.3522,
  double temp = 12.0,
  int code = 2,
  String timezone = 'Europe/Paris',
}) {
  return OpenMeteoForecastDto(
    latitude: lat,
    longitude: lon,
    timezone: timezone,
    currentTemperatureC: temp,
    apparentTemperatureC: temp - 1.5,
    currentWeatherCode: code,
    daily: <DailyWeatherForecast>[
      DailyWeatherForecast(
        date: DateTime(2026, 12, 18),
        weatherCode: code,
        tempMinC: 7.0,
        tempMaxC: 14.0,
      ),
      DailyWeatherForecast(
        date: DateTime(2026, 12, 19),
        weatherCode: 61,
        tempMinC: 5.0,
        tempMaxC: 11.0,
      ),
    ],
  );
}

void main() {
  late FixedClock clock;
  late AppDatabase db;
  late _FakeOpenMeteoService service;
  late _FakeLocationGateway location;
  late WeatherRepositoryImpl repository;

  setUp(() {
    clock = FixedClock(DateTime(2026, 12, 18, 9, 0));
    db = AppDatabase.memory(seedDefaultTaskLists: false, clock: clock);
    service = _FakeOpenMeteoService(
      onFetch: (lat, lon) async => _sampleDto(lat: lat, lon: lon),
    );
    location = _FakeLocationGateway(
      const LocationSuccess(latitude: 48.8566, longitude: 2.3522),
    );
    repository = WeatherRepositoryImpl(
      openMeteoService: service,
      cacheDao: db.cacheDao,
      locationGateway: location,
      clock: clock,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('WeatherRepositoryImpl — Drift cache TTL (30 min) & offline fallback', () {
    test('fetches live weather, writes Drift cache, and reuses cache within 30 min & 5 km', () async {
      const settings = AppSettings(weatherUseGps: true);

      final first = await repository.getWeather(settings: settings);
      expect(first, isA<WeatherLoaded>());
      final firstLoaded = first as WeatherLoaded;
      expect(firstLoaded.snapshot.cityName, 'Paris');
      expect(firstLoaded.snapshot.temperatureC, 12.0);
      expect(firstLoaded.snapshot.apparentTemperatureC, 10.5);
      expect(firstLoaded.snapshot.tomorrowForecast?.weatherCode, 61);
      expect(firstLoaded.snapshot.isFromCache, isFalse);
      expect(service.fetchCount, 1);

      // Verify persisted row in Drift weather_cache
      final row = await db.cacheDao.getWeatherCache();
      expect(row, isNotNull);
      expect(row!.cityName, 'Paris');
      expect(row.temperatureC, 12.0);

      // Advance 29 minutes and move ~1 km -> still valid cache, zero new HTTP calls!
      clock.advance(const Duration(minutes: 29));
      location.result = const LocationSuccess(
        latitude: 48.8650,
        longitude: 2.3522,
      );
      final cached = await repository.getWeather(settings: settings);
      expect(cached, isA<WeatherLoaded>());
      expect((cached as WeatherLoaded).snapshot.isFromCache, isTrue);
      expect(cached.offlineFallback, isFalse);
      expect(service.fetchCount, 1);

      // Advance 2 more minutes (total 31 min >= 30 min TTL) -> refreshes from Open-Meteo
      clock.advance(const Duration(minutes: 2));
      service.onFetch = (lat, lon) async =>
          _sampleDto(lat: lat, lon: lon, temp: 15.0, code: 0);
      final refreshed = await repository.getWeather(settings: settings);
      expect(refreshed, isA<WeatherLoaded>());
      expect((refreshed as WeatherLoaded).snapshot.temperatureC, 15.0);
      expect(refreshed.snapshot.isFromCache, isFalse);
      expect(service.fetchCount, 2);
    });

    test(
      'invalidates cache when user moves more than 5 km even within 30 min',
      () async {
        const settings = AppSettings(weatherUseGps: true);

        await repository.getWeather(settings: settings);
        expect(service.fetchCount, 1);

        // Move to Versailles (~17 km away) after only 5 minutes
        clock.advance(const Duration(minutes: 5));
        location.result = const LocationSuccess(
          latitude: 48.8049,
          longitude: 2.1204,
        );
        await repository.getWeather(settings: settings);
        expect(service.fetchCount, 2);
      },
    );

    test('bypasses valid cache when forceRefresh is true', () async {
      const settings = AppSettings(weatherUseGps: true);

      await repository.getWeather(settings: settings);
      expect(service.fetchCount, 1);

      clock.advance(const Duration(minutes: 5));
      await repository.getWeather(settings: settings, forceRefresh: true);
      expect(service.fetchCount, 2);
    });

    test('falls back gracefully to stale Drift cache when offline', () async {
      const settings = AppSettings(
        weatherUseGps: false,
        weatherManualCity: 'Lyon',
        weatherManualLat: 45.7640,
        weatherManualLon: 4.8357,
      );

      final initial = await repository.getWeather(settings: settings);
      expect((initial as WeatherLoaded).snapshot.cityName, 'Lyon');
      expect(service.fetchCount, 1);

      // Expire cache and simulate network outage
      clock.advance(const Duration(hours: 2));
      service.onFetch = (_, _) =>
          throw const OpenMeteoException('Offline', isNetworkError: true);

      final offline = await repository.getWeather(settings: settings);
      expect(offline, isA<WeatherLoaded>());
      final loaded = offline as WeatherLoaded;
      expect(loaded.offlineFallback, isTrue);
      expect(loaded.snapshot.isStale, isTrue);
      expect(loaded.snapshot.cityName, 'Lyon');
    });

    test(
      'returns WeatherOfflineUnavailable when offline and no cache exists',
      () async {
        const settings = AppSettings(
          weatherUseGps: false,
          weatherManualCity: 'Bordeaux',
          weatherManualLat: 44.8378,
          weatherManualLon: -0.5792,
        );
        service.onFetch = (_, _) => throw const OpenMeteoException(
          'No connection',
          isNetworkError: true,
        );

        final result = await repository.getWeather(settings: settings);
        expect(result, isA<WeatherOfflineUnavailable>());
      },
    );

    test(
      'returns WeatherUnconfigured and WeatherPermissionDenied for GPS states',
      () async {
        const settings = AppSettings(weatherUseGps: true);

        location.result = const LocationPermissionNotDetermined();
        expect(
          await repository.getWeather(settings: settings),
          isA<WeatherUnconfigured>(),
        );

        location.result = const LocationPermissionDenied(
          permanentlyDenied: true,
        );
        final denied = await repository.getWeather(
          settings: settings,
          requestGpsPermission: true,
        );
        expect(location.lastRequestPermission, isTrue);
        expect(denied, isA<WeatherPermissionDenied>());
        expect((denied as WeatherPermissionDenied).permanentlyDenied, isTrue);
      },
    );
  });
}
