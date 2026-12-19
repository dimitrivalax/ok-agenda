// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';

void main() {
  group('WeatherModels equality, copyWith & state value semantics', () {
    final tomorrow = DailyWeatherForecast(
      date: DateTime(2026, 12, 19),
      weatherCode: 61,
      tempMinC: 6,
      tempMaxC: 14,
    );

    final snapshot = WeatherSnapshot(
      latitude: 48.8566,
      longitude: 2.3522,
      cityName: 'Paris',
      temperatureC: 12,
      apparentTemperatureC: 10,
      weatherCode: 2,
      tempMinC: 7,
      tempMaxC: 14,
      fetchedAt: DateTime.utc(2026, 12, 18, 8, 30),
      tomorrowForecast: tomorrow,
    );

    test(
      'WmoWeatherDescriptor, DailyWeatherForecast & WeatherSnapshot equality',
      () {
        final d1 = WmoWeatherMapper.fromCode(2);
        final d2 = WmoWeatherMapper.fromCode(2);
        expect(d1, equals(d2));
        expect(d1.hashCode, equals(d2.hashCode));

        final tomorrowCopy = DailyWeatherForecast(
          date: DateTime(2026, 12, 19),
          weatherCode: 61,
          tempMinC: 6,
          tempMaxC: 14,
        );
        expect(tomorrow.representativeTempC, 10.0);
        expect(tomorrow, equals(tomorrowCopy));
        expect(tomorrow.hashCode, equals(tomorrowCopy.hashCode));

        final copied = snapshot.copyWith(
          cityName: 'Lyon',
          temperatureC: 15,
          isFromCache: true,
          isStale: true,
        );
        expect(copied.cityName, 'Lyon');
        expect(copied.temperatureC, 15);
        expect(copied == snapshot, isFalse);
        expect(snapshot.copyWith(), equals(snapshot));
        expect(snapshot.copyWith().hashCode, equals(snapshot.hashCode));
        expect(snapshot.effectiveApparentTemperatureC, 10);

        final noApparent = WeatherSnapshot(
          latitude: 48.8566,
          longitude: 2.3522,
          cityName: 'Paris',
          temperatureC: 12,
          weatherCode: 0,
          tempMinC: 7,
          tempMaxC: 14,
          fetchedAt: DateTime.utc(2026, 12, 18, 8, 30),
        );
        expect(noApparent.effectiveApparentTemperatureC, 12);
      },
    );

    test('GeocodingCity regionLabel, equality & hashCode', () {
      const c1 = GeocodingCity(
        name: 'Lyon',
        latitude: 45.764,
        longitude: 4.8357,
        country: 'France',
        countryCode: 'FR',
        admin1: 'Auvergne-Rhône-Alpes',
      );
      const c2 = GeocodingCity(
        name: 'Lyon',
        latitude: 45.764,
        longitude: 4.8357,
        country: 'France',
        countryCode: 'FR',
        admin1: 'Auvergne-Rhône-Alpes',
      );
      expect(c1.regionLabel, 'Auvergne-Rhône-Alpes, France');
      expect(c1, equals(c2));
      expect(c1.hashCode, equals(c2.hashCode));

      const sameAdmin = GeocodingCity(
        name: 'Paris',
        latitude: 48.85,
        longitude: 2.35,
        admin1: 'Paris',
        country: 'France',
      );
      expect(sameAdmin.regionLabel, 'France');
    });

    test('WeatherState sealed classes equality & hashCode', () {
      final loaded1 = WeatherLoaded(snapshot: snapshot, offlineFallback: true);
      final loaded2 = WeatherLoaded(snapshot: snapshot, offlineFallback: true);
      expect(loaded1, equals(loaded2));
      expect(loaded1.hashCode, equals(loaded2.hashCode));

      final denied1 = WeatherPermissionDenied(
        cachedSnapshot: snapshot,
        permanentlyDenied: true,
      );
      final denied2 = WeatherPermissionDenied(
        cachedSnapshot: snapshot,
        permanentlyDenied: true,
      );
      expect(denied1, equals(denied2));
      expect(denied1.hashCode, equals(denied2.hashCode));

      const offline1 = WeatherOfflineUnavailable(errorMessage: 'timeout');
      const offline2 = WeatherOfflineUnavailable(errorMessage: 'timeout');
      expect(offline1, equals(offline2));
      expect(offline1.hashCode, equals(offline2.hashCode));

      const unconfigured = WeatherUnconfigured();
      expect(unconfigured, isA<WeatherState>());
    });
  });
}
