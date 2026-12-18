// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/daos/cache_dao.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/features/my_day/data/open_meteo_service.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';

/// Drift-cached Open-Meteo [WeatherRepository] implementation
/// (`06-SPEC-MA-JOURNEE.md` section 3.2).
///
/// Enforces a 30-minute TTL and 5 km spatial radius before re-querying
/// Open-Meteo, and gracefully degrades to cached data when offline.
final class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl({
    required this._openMeteoService,
    required this._cacheDao,
    required this._locationGateway,
    required this._clock,
  });

  /// Maximum cache age before a fresh Open-Meteo fetch is triggered.
  static const Duration cacheTtl = Duration(minutes: 30);

  /// Maximum displacement in kilometers within which the cache remains valid.
  static const double maxCacheDistanceKm = 5.0;

  final OpenMeteoService _openMeteoService;
  final CacheDao _cacheDao;
  final LocationGateway _locationGateway;
  final Clock _clock;

  /// Session in-memory copy preserving transient fields (`apparentTemperatureC`,
  /// `tomorrowForecast`) not stored in the compact `weather_cache` schema.
  WeatherSnapshot? _memorySnapshot;

  @override
  Future<WeatherSnapshot?> getCachedWeather() async {
    final row = await _cacheDao.getWeatherCache();
    if (row == null) {
      return null;
    }
    return _hydrateFromRow(row);
  }

  @override
  Future<void> clearCache() async {
    _memorySnapshot = null;
    await _cacheDao.clearWeatherCache();
  }

  @override
  Future<List<GeocodingCity>> searchCities(
    String query, {
    String language = 'fr',
  }) {
    return _openMeteoService.searchCities(query, language: language);
  }

  @override
  Future<WeatherState> getWeather({
    required AppSettings settings,
    bool forceRefresh = false,
    bool requestGpsPermission = false,
  }) async {
    final cached = await getCachedWeather();

    double targetLat;
    double targetLon;
    String? explicitCityName;

    if (!settings.weatherUseGps) {
      final manualLat = settings.weatherManualLat;
      final manualLon = settings.weatherManualLon;
      if (manualLat == null || manualLon == null) {
        return const WeatherUnconfigured();
      }
      targetLat = manualLat;
      targetLon = manualLon;
      explicitCityName = settings.weatherManualCity?.trim();
    } else {
      final location = await _locationGateway.getCurrentPosition(
        requestPermission: requestGpsPermission,
      );
      switch (location) {
        case LocationSuccess(
          :final latitude,
          :final longitude,
          :final cityName,
        ):
          targetLat = latitude;
          targetLon = longitude;
          explicitCityName = cityName?.trim();
        case LocationPermissionNotDetermined():
          return const WeatherUnconfigured();
        case LocationPermissionDenied(:final permanentlyDenied):
          return WeatherPermissionDenied(
            cachedSnapshot: cached,
            permanentlyDenied: permanentlyDenied,
          );
        case LocationServiceDisabled():
          return WeatherPermissionDenied(cachedSnapshot: cached);
        case LocationError(:final message):
          if (cached != null) {
            return WeatherLoaded(
              snapshot: cached.copyWith(isFromCache: true, isStale: true),
              offlineFallback: true,
            );
          }
          return WeatherOfflineUnavailable(errorMessage: message);
      }
    }

    if (!forceRefresh &&
        cached != null &&
        _isCacheValid(cached, targetLat, targetLon)) {
      return WeatherLoaded(
        snapshot: cached.copyWith(isFromCache: true, isStale: false),
      );
    }

    try {
      final dto = await _openMeteoService.fetchForecast(
        latitude: targetLat,
        longitude: targetLon,
      );
      final nowUtc = _clock.now().toUtc();
      final resolvedCity = _resolveCityName(
        explicitCityName: explicitCityName,
        timezone: dto.timezone,
        cached: cached,
        targetLat: targetLat,
        targetLon: targetLon,
      );

      final snapshot = WeatherSnapshot(
        latitude: targetLat,
        longitude: targetLon,
        cityName: resolvedCity,
        temperatureC: dto.currentTemperatureC,
        apparentTemperatureC: dto.apparentTemperatureC,
        weatherCode: dto.currentWeatherCode,
        tempMinC: dto.today.tempMinC,
        tempMaxC: dto.today.tempMaxC,
        fetchedAt: nowUtc,
        isFromCache: false,
        isStale: false,
        tomorrowForecast: dto.tomorrow,
      );

      await _cacheDao.upsertWeatherCache(
        WeatherCacheCompanion.insert(
          id: const Value<int>(DatabaseDefaults.singletonRowId),
          latitude: snapshot.latitude,
          longitude: snapshot.longitude,
          cityName: snapshot.cityName,
          temperatureC: snapshot.temperatureC,
          weatherCode: snapshot.weatherCode,
          tempMinC: snapshot.tempMinC,
          tempMaxC: snapshot.tempMaxC,
          fetchedAt: snapshot.fetchedAt.millisecondsSinceEpoch,
        ),
      );
      _memorySnapshot = snapshot;

      return WeatherLoaded(snapshot: snapshot);
    } on OpenMeteoException catch (error) {
      if (cached != null) {
        return WeatherLoaded(
          snapshot: cached.copyWith(isFromCache: true, isStale: true),
          offlineFallback: true,
        );
      }
      return WeatherOfflineUnavailable(errorMessage: error.message);
    } catch (error) {
      if (cached != null) {
        return WeatherLoaded(
          snapshot: cached.copyWith(isFromCache: true, isStale: true),
          offlineFallback: true,
        );
      }
      return WeatherOfflineUnavailable(errorMessage: error.toString());
    }
  }

  bool _isCacheValid(
    WeatherSnapshot cached,
    double targetLat,
    double targetLon,
  ) {
    final nowUtc = _clock.now().toUtc();
    final age = nowUtc.difference(cached.fetchedAt);
    if (age.isNegative || age >= cacheTtl) {
      return false;
    }
    final distanceKm = GeoDistance.kilometers(
      cached.latitude,
      cached.longitude,
      targetLat,
      targetLon,
    );
    return distanceKm <= maxCacheDistanceKm;
  }

  WeatherSnapshot _hydrateFromRow(WeatherCacheRow row) {
    final fetchedAt = DateTime.fromMillisecondsSinceEpoch(
      row.fetchedAt,
      isUtc: true,
    );
    final mem = _memorySnapshot;
    final matchesMemory =
        mem != null &&
        mem.fetchedAt.millisecondsSinceEpoch == row.fetchedAt &&
        mem.latitude == row.latitude &&
        mem.longitude == row.longitude;

    return WeatherSnapshot(
      latitude: row.latitude,
      longitude: row.longitude,
      cityName: row.cityName,
      temperatureC: row.temperatureC,
      apparentTemperatureC: matchesMemory ? mem.apparentTemperatureC : null,
      weatherCode: row.weatherCode,
      tempMinC: row.tempMinC,
      tempMaxC: row.tempMaxC,
      fetchedAt: fetchedAt,
      isFromCache: true,
      isStale: false,
      tomorrowForecast: matchesMemory ? mem.tomorrowForecast : null,
    );
  }

  String _resolveCityName({
    required String? explicitCityName,
    required String? timezone,
    required WeatherSnapshot? cached,
    required double targetLat,
    required double targetLon,
  }) {
    if (explicitCityName != null && explicitCityName.isNotEmpty) {
      return explicitCityName;
    }
    if (cached != null &&
        cached.cityName.isNotEmpty &&
        GeoDistance.kilometers(
              cached.latitude,
              cached.longitude,
              targetLat,
              targetLon,
            ) <=
            maxCacheDistanceKm) {
      return cached.cityName;
    }
    final tzCity = OpenMeteoService.extractCityNameFromTimezone(timezone);
    if (tzCity != null && tzCity.isNotEmpty) {
      return tzCity;
    }
    return '';
  }
}
