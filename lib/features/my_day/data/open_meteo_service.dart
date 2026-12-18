// SPDX-License-Identifier: EUPL-1.2

import 'package:dio/dio.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';

/// Typed exception thrown by [OpenMeteoService] on transport or parsing failures.
final class OpenMeteoException implements Exception {
  const OpenMeteoException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
    this.cause,
  });

  final String message;
  final int? statusCode;
  final bool isNetworkError;
  final Object? cause;

  @override
  String toString() =>
      'OpenMeteoException(message: $message, statusCode: $statusCode, isNetworkError: $isNetworkError)';
}

/// Parsed response DTO for Open-Meteo `/v1/forecast` (`forecast_days=2`).
final class OpenMeteoForecastDto {
  const OpenMeteoForecastDto({
    required this.latitude,
    required this.longitude,
    required this.currentTemperatureC,
    required this.apparentTemperatureC,
    required this.currentWeatherCode,
    required this.daily,
    this.timezone,
  });

  /// Parses an Open-Meteo JSON payload into a validated [OpenMeteoForecastDto].
  ///
  /// Throws [OpenMeteoException] when required fields are missing or malformed.
  factory OpenMeteoForecastDto.fromJson(Map<String, dynamic> json) {
    final latitude = _asDouble(json['latitude']);
    final longitude = _asDouble(json['longitude']);
    if (latitude == null || longitude == null) {
      throw const OpenMeteoException(
        'Missing coordinates in Open-Meteo response',
      );
    }

    final currentRaw = json['current'];
    if (currentRaw is! Map) {
      throw const OpenMeteoException(
        'Missing current block in Open-Meteo response',
      );
    }
    final current = Map<String, dynamic>.from(currentRaw);
    final currentTemp = _asDouble(current['temperature_2m']);
    final currentCode = _asInt(current['weather_code']);
    if (currentTemp == null || currentCode == null) {
      throw const OpenMeteoException(
        'Missing temperature_2m or weather_code in current weather',
      );
    }
    final apparentTemp =
        _asDouble(current['apparent_temperature']) ?? currentTemp;

    final dailyRaw = json['daily'];
    if (dailyRaw is! Map) {
      throw const OpenMeteoException(
        'Missing daily block in Open-Meteo response',
      );
    }
    final dailyMap = Map<String, dynamic>.from(dailyRaw);
    final times = _asList(dailyMap['time']);
    final mins = _asList(dailyMap['temperature_2m_min']);
    final maxs = _asList(dailyMap['temperature_2m_max']);
    final codes = _asList(dailyMap['weather_code']);

    if (times.isEmpty || mins.isEmpty || maxs.isEmpty || codes.isEmpty) {
      throw const OpenMeteoException('Empty daily forecast arrays');
    }

    final count = <int>[
      times.length,
      mins.length,
      maxs.length,
      codes.length,
    ].reduce((a, b) => a < b ? a : b);

    final dailyList = <DailyWeatherForecast>[];
    for (var i = 0; i < count; i++) {
      final dateStr = times[i]?.toString();
      final parsedDate = dateStr != null ? DateTime.tryParse(dateStr) : null;
      final minVal = _asDouble(mins[i]);
      final maxVal = _asDouble(maxs[i]);
      final codeVal = _asInt(codes[i]);
      if (parsedDate == null ||
          minVal == null ||
          maxVal == null ||
          codeVal == null) {
        continue;
      }
      dailyList.add(
        DailyWeatherForecast(
          date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
          weatherCode: codeVal,
          tempMinC: minVal,
          tempMaxC: maxVal,
        ),
      );
    }

    if (dailyList.isEmpty) {
      throw const OpenMeteoException('No valid daily forecast entries parsed');
    }

    final timezone = json['timezone'] is String
        ? (json['timezone'] as String).trim()
        : null;

    return OpenMeteoForecastDto(
      latitude: latitude,
      longitude: longitude,
      timezone: timezone != null && timezone.isNotEmpty ? timezone : null,
      currentTemperatureC: currentTemp,
      apparentTemperatureC: apparentTemp,
      currentWeatherCode: currentCode,
      daily: List<DailyWeatherForecast>.unmodifiable(dailyList),
    );
  }

  final double latitude;
  final double longitude;
  final String? timezone;
  final double currentTemperatureC;
  final double apparentTemperatureC;
  final int currentWeatherCode;
  final List<DailyWeatherForecast> daily;

  DailyWeatherForecast get today => daily.first;

  DailyWeatherForecast? get tomorrow => daily.length >= 2 ? daily[1] : null;
}

/// HTTP client for Open-Meteo Forecast (2 days) & Geocoding APIs
/// (`06-SPEC-MA-JOURNEE.md` section 3.1).
class OpenMeteoService {
  OpenMeteoService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 8),
              responseType: ResponseType.json,
            ),
          );

  static const String forecastEndpoint =
      'https://api.open-meteo.com/v1/forecast';
  static const String geocodingEndpoint =
      'https://geocoding-api.open-meteo.com/v1/search';

  final Dio _dio;

  /// Fetches current weather and 2-day daily forecast (`today` + `tomorrow`).
  Future<OpenMeteoForecastDto> fetchForecast({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        forecastEndpoint,
        queryParameters: <String, Object>{
          'latitude': latitude,
          'longitude': longitude,
          'current': 'temperature_2m,apparent_temperature,weather_code',
          'daily': 'temperature_2m_max,temperature_2m_min,weather_code',
          'timezone': 'auto',
          'forecast_days': 2,
        },
      );

      final statusCode = response.statusCode;
      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        throw OpenMeteoException(
          'Open-Meteo returned HTTP $statusCode',
          statusCode: statusCode,
        );
      }

      final data = response.data;
      if (data is! Map) {
        throw const OpenMeteoException('Unexpected Open-Meteo payload type');
      }

      return OpenMeteoForecastDto.fromJson(Map<String, dynamic>.from(data));
    } on OpenMeteoException {
      rethrow;
    } on DioException catch (error) {
      final isNetwork = switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.connectionError => true,
        _ => false,
      };
      throw OpenMeteoException(
        error.message ?? 'Open-Meteo request failed',
        statusCode: error.response?.statusCode,
        isNetworkError: isNetwork,
        cause: error,
      );
    } catch (error) {
      throw OpenMeteoException(
        'Failed to parse Open-Meteo forecast',
        cause: error,
      );
    }
  }

  /// Searches cities by name via Open-Meteo Geocoding API (`count=5`).
  Future<List<GeocodingCity>> searchCities(
    String query, {
    String language = 'fr',
    int count = 5,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      return const <GeocodingCity>[];
    }

    try {
      final response = await _dio.get<Object?>(
        geocodingEndpoint,
        queryParameters: <String, Object>{
          'name': trimmed,
          'count': count,
          'language': language,
          'format': 'json',
        },
      );

      final statusCode = response.statusCode;
      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        throw OpenMeteoException(
          'Open-Meteo geocoding returned HTTP $statusCode',
          statusCode: statusCode,
        );
      }

      final data = response.data;
      if (data is! Map) {
        throw const OpenMeteoException('Unexpected geocoding payload type');
      }

      return parseGeocodingResponse(Map<String, dynamic>.from(data));
    } on OpenMeteoException {
      rethrow;
    } on DioException catch (error) {
      final isNetwork = switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.connectionError => true,
        _ => false,
      };
      throw OpenMeteoException(
        error.message ?? 'Open-Meteo geocoding request failed',
        statusCode: error.response?.statusCode,
        isNetworkError: isNetwork,
        cause: error,
      );
    } catch (error) {
      throw OpenMeteoException(
        'Failed to parse Open-Meteo geocoding response',
        cause: error,
      );
    }
  }

  /// Parses the `results` list from an Open-Meteo Geocoding JSON object.
  static List<GeocodingCity> parseGeocodingResponse(Map<String, dynamic> json) {
    final resultsRaw = json['results'];
    if (resultsRaw is! List) {
      return const <GeocodingCity>[];
    }
    final cities = <GeocodingCity>[];
    for (final entry in resultsRaw) {
      if (entry is! Map) {
        continue;
      }
      final map = Map<String, dynamic>.from(entry);
      final name = map['name']?.toString().trim();
      final lat = _asDouble(map['latitude']);
      final lon = _asDouble(map['longitude']);
      if (name == null || name.isEmpty || lat == null || lon == null) {
        continue;
      }
      cities.add(
        GeocodingCity(
          name: name,
          latitude: lat,
          longitude: lon,
          country: _asNonEmptyString(map['country']),
          countryCode: _asNonEmptyString(map['country_code']),
          admin1: _asNonEmptyString(map['admin1']),
        ),
      );
    }
    return List<GeocodingCity>.unmodifiable(cities);
  }

  /// Derives a clean fallback city display name from an IANA timezone string
  /// such as `Europe/Paris` → `Paris` or `America/New_York` → `New York`.
  static String? extractCityNameFromTimezone(String? timezone) {
    if (timezone == null) {
      return null;
    }
    final trimmed = timezone.trim();
    if (trimmed.isEmpty || !trimmed.contains('/')) {
      return null;
    }
    final upper = trimmed.toUpperCase();
    if (upper == 'UTC' || upper.startsWith('ETC/') || upper == 'GMT') {
      return null;
    }
    final lastSegment = trimmed.split('/').last.replaceAll('_', ' ').trim();
    return lastSegment.isEmpty ? null : lastSegment;
  }
}

double? _asDouble(Object? value) {
  if (value is num && value.isFinite) {
    return value.toDouble();
  }
  if (value is String) {
    final parsed = double.tryParse(value);
    if (parsed != null && parsed.isFinite) {
      return parsed;
    }
  }
  return null;
}

int? _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num && value.isFinite) {
    return value.round();
  }
  if (value is String) {
    return int.tryParse(value);
  }
  return null;
}

List<Object?> _asList(Object? value) {
  if (value is List) {
    return value.cast<Object?>();
  }
  return const <Object?>[];
}

String? _asNonEmptyString(Object? value) {
  if (value == null) {
    return null;
  }
  final s = value.toString().trim();
  return s.isEmpty ? null : s;
}
