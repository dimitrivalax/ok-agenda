// SPDX-License-Identifier: EUPL-1.2

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/my_day/data/open_meteo_service.dart';

typedef _StubHandler = ResponseBody Function(RequestOptions options);

final class _StubHttpAdapter implements HttpClientAdapter {
  _StubHttpAdapter(this.handler);

  final _StubHandler handler;
  RequestOptions? lastRequest;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return handler(options);
  }
}

ResponseBody _jsonResponse(Object payload, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(payload),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

void main() {
  group('OpenMeteoForecastDto & OpenMeteoService', () {
    test('fetches and parses nominal 2-day forecast with expected query parameters', () async {
      final adapter = _StubHttpAdapter(
        (options) => _jsonResponse(<String, Object>{
          'latitude': 48.86,
          'longitude': 2.35,
          'timezone': 'Europe/Paris',
          'current': <String, Object>{
            'temperature_2m': 12.4,
            'apparent_temperature': 10.1,
            'weather_code': 2,
          },
          'daily': <String, Object>{
            'time': <String>['2026-12-18', '2026-12-19'],
            'temperature_2m_min': <double>[7.1, 5.8],
            'temperature_2m_max': <double>[14.2, 11.9],
            'weather_code': <int>[2, 61],
          },
        }),
      );
      final dio = Dio()..httpClientAdapter = adapter;
      final service = OpenMeteoService(dio: dio);

      final dto = await service.fetchForecast(
        latitude: 48.8566,
        longitude: 2.3522,
      );

      expect(adapter.lastRequest?.path, OpenMeteoService.forecastEndpoint);
      expect(adapter.lastRequest?.queryParameters['latitude'], 48.8566);
      expect(adapter.lastRequest?.queryParameters['longitude'], 2.3522);
      expect(
        adapter.lastRequest?.queryParameters['current'],
        'temperature_2m,apparent_temperature,weather_code',
      );
      expect(
        adapter.lastRequest?.queryParameters['daily'],
        'temperature_2m_max,temperature_2m_min,weather_code',
      );
      expect(adapter.lastRequest?.queryParameters['timezone'], 'auto');
      expect(adapter.lastRequest?.queryParameters['forecast_days'], 2);

      expect(dto.timezone, 'Europe/Paris');
      expect(dto.currentTemperatureC, 12.4);
      expect(dto.apparentTemperatureC, 10.1);
      expect(dto.currentWeatherCode, 2);
      expect(dto.daily.length, 2);
      expect(dto.today.date, DateTime(2026, 12, 18));
      expect(dto.today.tempMinC, 7.1);
      expect(dto.today.tempMaxC, 14.2);
      expect(dto.tomorrow?.date, DateTime(2026, 12, 19));
      expect(dto.tomorrow?.weatherCode, 61);
      expect(dto.tomorrow?.tempMinC, 5.8);
      expect(dto.tomorrow?.tempMaxC, 11.9);
    });

    test('falls back apparent_temperature to temperature_2m when omitted', () {
      final dto = OpenMeteoForecastDto.fromJson(<String, dynamic>{
        'latitude': 45.76,
        'longitude': 4.83,
        'current': <String, Object>{'temperature_2m': 9.5, 'weather_code': 3},
        'daily': <String, Object>{
          'time': <String>['2026-12-18'],
          'temperature_2m_min': <double>[4.0],
          'temperature_2m_max': <double>[11.0],
          'weather_code': <int>[3],
        },
      });

      expect(dto.apparentTemperatureC, 9.5);
      expect(dto.tomorrow, isNull);
    });

    test(
      'throws OpenMeteoException on malformed or incomplete JSON payloads',
      () {
        expect(
          () => OpenMeteoForecastDto.fromJson(<String, dynamic>{}),
          throwsA(isA<OpenMeteoException>()),
        );
        expect(
          () => OpenMeteoForecastDto.fromJson(<String, dynamic>{
            'latitude': 48.8,
            'longitude': 2.3,
            'current': <String, Object>{'temperature_2m': 10},
          }),
          throwsA(isA<OpenMeteoException>()),
        );
        expect(
          () => OpenMeteoForecastDto.fromJson(<String, dynamic>{
            'latitude': 48.8,
            'longitude': 2.3,
            'current': <String, Object>{
              'temperature_2m': 10,
              'weather_code': 0,
            },
            'daily': <String, Object>{
              'time': <String>[],
              'temperature_2m_min': <double>[],
              'temperature_2m_max': <double>[],
              'weather_code': <int>[],
            },
          }),
          throwsA(isA<OpenMeteoException>()),
        );
      },
    );

    test(
      'wraps HTTP 500 and network errors into typed OpenMeteoException',
      () async {
        final serverErrAdapter = _StubHttpAdapter(
          (_) =>
              _jsonResponse(<String, Object>{'error': true}, statusCode: 500),
        );
        final serverErrService = OpenMeteoService(
          dio: Dio()..httpClientAdapter = serverErrAdapter,
        );

        await expectLater(
          serverErrService.fetchForecast(latitude: 48.8, longitude: 2.3),
          throwsA(
            isA<OpenMeteoException>().having(
              (e) => e.statusCode,
              'statusCode',
              500,
            ),
          ),
        );

        final timeoutAdapter = _StubHttpAdapter(
          (options) => throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            message: 'No internet',
          ),
        );
        final timeoutService = OpenMeteoService(
          dio: Dio()..httpClientAdapter = timeoutAdapter,
        );

        await expectLater(
          timeoutService.fetchForecast(latitude: 48.8, longitude: 2.3),
          throwsA(
            isA<OpenMeteoException>().having(
              (e) => e.isNetworkError,
              'isNetworkError',
              true,
            ),
          ),
        );
      },
    );

    test('searches cities via geocoding API and handles empty/short queries gracefully', () async {
      final adapter = _StubHttpAdapter(
        (_) => _jsonResponse(<String, Object>{
          'results': <Object>[
            <String, Object>{
              'name': 'Paris',
              'latitude': 48.85341,
              'longitude': 2.3488,
              'country': 'France',
              'country_code': 'FR',
              'admin1': 'Île-de-France',
            },
            // Malformed item without longitude should be skipped safely.
            <String, Object>{'name': 'Broken', 'latitude': 1.0},
          ],
        }),
      );
      final service = OpenMeteoService(dio: Dio()..httpClientAdapter = adapter);

      expect(await service.searchCities('P'), isEmpty);
      expect(adapter.lastRequest, isNull);

      final cities = await service.searchCities('Paris', language: 'fr');
      expect(adapter.lastRequest?.path, OpenMeteoService.geocodingEndpoint);
      expect(adapter.lastRequest?.queryParameters['name'], 'Paris');
      expect(adapter.lastRequest?.queryParameters['count'], 5);
      expect(adapter.lastRequest?.queryParameters['language'], 'fr');

      expect(cities, hasLength(1));
      expect(cities.first.name, 'Paris');
      expect(cities.first.regionLabel, 'Île-de-France, France');

      // Missing `results` field returns empty list
      expect(
        OpenMeteoService.parseGeocodingResponse(<String, dynamic>{
          'generationtime_ms': 0.5,
        }),
        isEmpty,
      );
    });

    test('extracts city name from IANA timezone identifiers', () {
      expect(
        OpenMeteoService.extractCityNameFromTimezone('Europe/Paris'),
        'Paris',
      );
      expect(
        OpenMeteoService.extractCityNameFromTimezone('America/New_York'),
        'New York',
      );
      expect(OpenMeteoService.extractCityNameFromTimezone('UTC'), isNull);
      expect(OpenMeteoService.extractCityNameFromTimezone('Etc/GMT+1'), isNull);
      expect(OpenMeteoService.extractCityNameFromTimezone(null), isNull);
    });
  });
}
