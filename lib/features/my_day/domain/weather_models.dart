// SPDX-License-Identifier: EUPL-1.2

import 'dart:math' as math;

import 'package:ok_agenda/features/settings/domain/app_settings.dart';

/// Semantic weather condition categories mapped from Open-Meteo WMO codes.
///
/// Kept free of Flutter UI types so `domain/` stays pure Dart.
enum WeatherConditionKind {
  clearSky,
  mainlyClear,
  partlyCloudy,
  overcast,
  fog,
  depositingRimeFog,
  drizzleLight,
  drizzleModerate,
  drizzleDense,
  freezingDrizzleLight,
  freezingDrizzleDense,
  rainSlight,
  rainModerate,
  rainHeavy,
  freezingRainLight,
  freezingRainHeavy,
  snowSlight,
  snowModerate,
  snowHeavy,
  snowGrains,
  rainShowersSlight,
  rainShowersModerate,
  rainShowersViolent,
  snowShowersSlight,
  snowShowersHeavy,
  thunderstorm,
  thunderstormHailSlight,
  thunderstormHailHeavy,
  unknown,
}

/// Pure domain description of a WMO weather interpretation code.
final class WmoWeatherDescriptor {
  const WmoWeatherDescriptor({
    required this.code,
    required this.kind,
    required this.emoji,
  });

  final int code;
  final WeatherConditionKind kind;
  final String emoji;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WmoWeatherDescriptor &&
            other.code == code &&
            other.kind == kind &&
            other.emoji == emoji;
  }

  @override
  int get hashCode => Object.hash(code, kind, emoji);
}

/// Exhaustive mapper for Open-Meteo WMO weather interpretation codes
/// (`06-SPEC-MA-JOURNEE.md` section 3.2).
abstract final class WmoWeatherMapper {
  /// All standard WMO weather codes returned by Open-Meteo.
  static const List<int> allStandardCodes = <int>[
    0,
    1,
    2,
    3,
    45,
    48,
    51,
    53,
    55,
    56,
    57,
    61,
    63,
    65,
    66,
    67,
    71,
    73,
    75,
    77,
    80,
    81,
    82,
    85,
    86,
    95,
    96,
    99,
  ];

  /// Maps an integer WMO [code] to its [WmoWeatherDescriptor].
  static WmoWeatherDescriptor fromCode(int code) {
    return switch (code) {
      0 => const WmoWeatherDescriptor(
        code: 0,
        kind: WeatherConditionKind.clearSky,
        emoji: '☀️',
      ),
      1 => const WmoWeatherDescriptor(
        code: 1,
        kind: WeatherConditionKind.mainlyClear,
        emoji: '🌤️',
      ),
      2 => const WmoWeatherDescriptor(
        code: 2,
        kind: WeatherConditionKind.partlyCloudy,
        emoji: '⛅',
      ),
      3 => const WmoWeatherDescriptor(
        code: 3,
        kind: WeatherConditionKind.overcast,
        emoji: '☁️',
      ),
      45 => const WmoWeatherDescriptor(
        code: 45,
        kind: WeatherConditionKind.fog,
        emoji: '🌫️',
      ),
      48 => const WmoWeatherDescriptor(
        code: 48,
        kind: WeatherConditionKind.depositingRimeFog,
        emoji: '🌫️',
      ),
      51 => const WmoWeatherDescriptor(
        code: 51,
        kind: WeatherConditionKind.drizzleLight,
        emoji: '🌦️',
      ),
      53 => const WmoWeatherDescriptor(
        code: 53,
        kind: WeatherConditionKind.drizzleModerate,
        emoji: '🌦️',
      ),
      55 => const WmoWeatherDescriptor(
        code: 55,
        kind: WeatherConditionKind.drizzleDense,
        emoji: '🌧️',
      ),
      56 => const WmoWeatherDescriptor(
        code: 56,
        kind: WeatherConditionKind.freezingDrizzleLight,
        emoji: '🌧️',
      ),
      57 => const WmoWeatherDescriptor(
        code: 57,
        kind: WeatherConditionKind.freezingDrizzleDense,
        emoji: '🌧️',
      ),
      61 => const WmoWeatherDescriptor(
        code: 61,
        kind: WeatherConditionKind.rainSlight,
        emoji: '🌦️',
      ),
      63 => const WmoWeatherDescriptor(
        code: 63,
        kind: WeatherConditionKind.rainModerate,
        emoji: '🌧️',
      ),
      65 => const WmoWeatherDescriptor(
        code: 65,
        kind: WeatherConditionKind.rainHeavy,
        emoji: '🌧️',
      ),
      66 => const WmoWeatherDescriptor(
        code: 66,
        kind: WeatherConditionKind.freezingRainLight,
        emoji: '🌧️',
      ),
      67 => const WmoWeatherDescriptor(
        code: 67,
        kind: WeatherConditionKind.freezingRainHeavy,
        emoji: '🌧️',
      ),
      71 => const WmoWeatherDescriptor(
        code: 71,
        kind: WeatherConditionKind.snowSlight,
        emoji: '🌨️',
      ),
      73 => const WmoWeatherDescriptor(
        code: 73,
        kind: WeatherConditionKind.snowModerate,
        emoji: '🌨️',
      ),
      75 => const WmoWeatherDescriptor(
        code: 75,
        kind: WeatherConditionKind.snowHeavy,
        emoji: '❄️',
      ),
      77 => const WmoWeatherDescriptor(
        code: 77,
        kind: WeatherConditionKind.snowGrains,
        emoji: '🌨️',
      ),
      80 => const WmoWeatherDescriptor(
        code: 80,
        kind: WeatherConditionKind.rainShowersSlight,
        emoji: '🌦️',
      ),
      81 => const WmoWeatherDescriptor(
        code: 81,
        kind: WeatherConditionKind.rainShowersModerate,
        emoji: '🌧️',
      ),
      82 => const WmoWeatherDescriptor(
        code: 82,
        kind: WeatherConditionKind.rainShowersViolent,
        emoji: '🌧️',
      ),
      85 => const WmoWeatherDescriptor(
        code: 85,
        kind: WeatherConditionKind.snowShowersSlight,
        emoji: '🌨️',
      ),
      86 => const WmoWeatherDescriptor(
        code: 86,
        kind: WeatherConditionKind.snowShowersHeavy,
        emoji: '❄️',
      ),
      95 => const WmoWeatherDescriptor(
        code: 95,
        kind: WeatherConditionKind.thunderstorm,
        emoji: '⛈️',
      ),
      96 => const WmoWeatherDescriptor(
        code: 96,
        kind: WeatherConditionKind.thunderstormHailSlight,
        emoji: '⛈️',
      ),
      99 => const WmoWeatherDescriptor(
        code: 99,
        kind: WeatherConditionKind.thunderstormHailHeavy,
        emoji: '⛈️',
      ),
      _ => WmoWeatherDescriptor(
        code: code,
        kind: WeatherConditionKind.unknown,
        emoji: '🌡️',
      ),
    };
  }
}

/// Pure °C ↔ °F temperature conversion and formatting helpers.
abstract final class WeatherUnitConverter {
  /// Converts degrees Celsius to Fahrenheit.
  static double celsiusToFahrenheit(double celsius) =>
      celsius * 9.0 / 5.0 + 32.0;

  /// Converts degrees Fahrenheit to Celsius.
  static double fahrenheitToCelsius(double fahrenheit) =>
      (fahrenheit - 32.0) * 5.0 / 9.0;

  /// Converts a Celsius value to the requested display [unit].
  static double convertFromCelsius(double celsius, WeatherUnit unit) {
    return switch (unit) {
      WeatherUnit.celsius => celsius,
      WeatherUnit.fahrenheit => celsiusToFahrenheit(celsius),
    };
  }

  /// Rounds a Celsius value to the nearest display integer in [unit].
  static int roundedValue(double celsius, WeatherUnit unit) {
    return convertFromCelsius(celsius, unit).round();
  }

  /// Formats a compact degree label such as `12°` or `54°`.
  static String formatDegrees(double celsius, WeatherUnit unit) {
    return '${roundedValue(celsius, unit)}°';
  }

  /// Formats a temperature with unit symbol (`12°C` or `54°F`).
  static String formatWithUnit(double celsius, WeatherUnit unit) {
    final suffix = switch (unit) {
      WeatherUnit.celsius => '°C',
      WeatherUnit.fahrenheit => '°F',
    };
    return '${roundedValue(celsius, unit)}$suffix';
  }

  /// Formats a min/max temperature range (`7°/14°`).
  static String formatMinMax(double minC, double maxC, WeatherUnit unit) {
    return '${formatDegrees(minC, unit)}/${formatDegrees(maxC, unit)}';
  }
}

/// Great-circle distance computation using the Haversine formula.
abstract final class GeoDistance {
  static const double _earthRadiusKm = 6371.0;

  /// Returns distance in kilometers between `(lat1, lon1)` and `(lat2, lon2)`.
  static double kilometers(double lat1, double lon1, double lat2, double lon2) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
}

/// Daily forecast summary (today or tomorrow) returned by Open-Meteo.
final class DailyWeatherForecast {
  const DailyWeatherForecast({
    required this.date,
    required this.weatherCode,
    required this.tempMinC,
    required this.tempMaxC,
  });

  final DateTime date;
  final int weatherCode;
  final double tempMinC;
  final double tempMaxC;

  /// Midpoint representative temperature in Celsius for tomorrow banner display.
  double get representativeTempC => (tempMinC + tempMaxC) / 2.0;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DailyWeatherForecast &&
            other.date == date &&
            other.weatherCode == weatherCode &&
            other.tempMinC == tempMinC &&
            other.tempMaxC == tempMaxC;
  }

  @override
  int get hashCode => Object.hash(date, weatherCode, tempMinC, tempMaxC);
}

/// Complete weather snapshot displayed in `WeatherBannerCard` and detail sheet.
final class WeatherSnapshot {
  const WeatherSnapshot({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.temperatureC,
    required this.weatherCode,
    required this.tempMinC,
    required this.tempMaxC,
    required this.fetchedAt,
    this.apparentTemperatureC,
    this.isFromCache = false,
    this.isStale = false,
    this.tomorrowForecast,
  });

  final double latitude;
  final double longitude;
  final String cityName;
  final double temperatureC;
  final double? apparentTemperatureC;
  final int weatherCode;
  final double tempMinC;
  final double tempMaxC;

  /// Fetch timestamp in UTC.
  final DateTime fetchedAt;

  /// Whether this snapshot was served from Drift `weather_cache`.
  final bool isFromCache;

  /// Whether this snapshot is a stale cache fallback after a network error.
  final bool isStale;

  /// Next-day forecast returned by the 2-day Open-Meteo query when available.
  final DailyWeatherForecast? tomorrowForecast;

  /// Effective feels-like temperature, falling back to [temperatureC] if absent.
  double get effectiveApparentTemperatureC =>
      apparentTemperatureC ?? temperatureC;

  WeatherSnapshot copyWith({
    double? latitude,
    double? longitude,
    String? cityName,
    double? temperatureC,
    double? apparentTemperatureC,
    int? weatherCode,
    double? tempMinC,
    double? tempMaxC,
    DateTime? fetchedAt,
    bool? isFromCache,
    bool? isStale,
    DailyWeatherForecast? tomorrowForecast,
  }) {
    return WeatherSnapshot(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityName: cityName ?? this.cityName,
      temperatureC: temperatureC ?? this.temperatureC,
      apparentTemperatureC: apparentTemperatureC ?? this.apparentTemperatureC,
      weatherCode: weatherCode ?? this.weatherCode,
      tempMinC: tempMinC ?? this.tempMinC,
      tempMaxC: tempMaxC ?? this.tempMaxC,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      isFromCache: isFromCache ?? this.isFromCache,
      isStale: isStale ?? this.isStale,
      tomorrowForecast: tomorrowForecast ?? this.tomorrowForecast,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WeatherSnapshot &&
            other.latitude == latitude &&
            other.longitude == longitude &&
            other.cityName == cityName &&
            other.temperatureC == temperatureC &&
            other.apparentTemperatureC == apparentTemperatureC &&
            other.weatherCode == weatherCode &&
            other.tempMinC == tempMinC &&
            other.tempMaxC == tempMaxC &&
            other.fetchedAt == fetchedAt &&
            other.isFromCache == isFromCache &&
            other.isStale == isStale &&
            other.tomorrowForecast == tomorrowForecast;
  }

  @override
  int get hashCode => Object.hash(
    latitude,
    longitude,
    cityName,
    temperatureC,
    apparentTemperatureC,
    weatherCode,
    tempMinC,
    tempMaxC,
    fetchedAt,
    isFromCache,
    isStale,
    tomorrowForecast,
  );
}

/// Candidate city returned by Open-Meteo Geocoding API.
final class GeocodingCity {
  const GeocodingCity({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country,
    this.countryCode,
    this.admin1,
  });

  final String name;
  final double latitude;
  final double longitude;
  final String? country;
  final String? countryCode;
  final String? admin1;

  /// Human-readable subtitle such as `Île-de-France, France`.
  String get regionLabel {
    final parts = <String>[
      if (admin1 != null && admin1!.trim().isNotEmpty && admin1 != name)
        admin1!.trim(),
      if (country != null && country!.trim().isNotEmpty) country!.trim(),
    ];
    return parts.join(', ');
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is GeocodingCity &&
            other.name == name &&
            other.latitude == latitude &&
            other.longitude == longitude &&
            other.country == country &&
            other.countryCode == countryCode &&
            other.admin1 == admin1;
  }

  @override
  int get hashCode =>
      Object.hash(name, latitude, longitude, country, countryCode, admin1);
}

/// High-level weather presentation state returned by [WeatherRepository].
sealed class WeatherState {
  const WeatherState();
}

/// Weather data is available (live or cached).
final class WeatherLoaded extends WeatherState {
  const WeatherLoaded({required this.snapshot, this.offlineFallback = false});

  final WeatherSnapshot snapshot;

  /// True when a network fetch failed and we gracefully fell back to cache.
  final bool offlineFallback;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WeatherLoaded &&
            other.snapshot == snapshot &&
            other.offlineFallback == offlineFallback;
  }

  @override
  int get hashCode => Object.hash(snapshot, offlineFallback);
}

/// Weather has not yet been configured (GPS permission not yet requested or no city set).
final class WeatherUnconfigured extends WeatherState {
  const WeatherUnconfigured();
}

/// GPS location permission was denied or location services are disabled.
final class WeatherPermissionDenied extends WeatherState {
  const WeatherPermissionDenied({
    this.cachedSnapshot,
    this.permanentlyDenied = false,
  });

  final WeatherSnapshot? cachedSnapshot;
  final bool permanentlyDenied;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WeatherPermissionDenied &&
            other.cachedSnapshot == cachedSnapshot &&
            other.permanentlyDenied == permanentlyDenied;
  }

  @override
  int get hashCode => Object.hash(cachedSnapshot, permanentlyDenied);
}

/// Weather could not be fetched (offline or service error) and no cache exists.
final class WeatherOfflineUnavailable extends WeatherState {
  const WeatherOfflineUnavailable({this.errorMessage});

  final String? errorMessage;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WeatherOfflineUnavailable &&
            other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => errorMessage.hashCode;
}

/// Outcome of querying device GPS coordinates via [LocationGateway].
sealed class LocationResult {
  const LocationResult();
}

final class LocationSuccess extends LocationResult {
  const LocationSuccess({
    required this.latitude,
    required this.longitude,
    this.cityName,
  });

  final double latitude;
  final double longitude;
  final String? cityName;
}

final class LocationPermissionNotDetermined extends LocationResult {
  const LocationPermissionNotDetermined();
}

final class LocationPermissionDenied extends LocationResult {
  const LocationPermissionDenied({this.permanentlyDenied = false});

  final bool permanentlyDenied;
}

final class LocationServiceDisabled extends LocationResult {
  const LocationServiceDisabled();
}

final class LocationError extends LocationResult {
  const LocationError(this.message);

  final String message;
}

/// Platform-agnostic location adapter interface (implemented with `geolocator` in `data/`).
abstract interface class LocationGateway {
  /// Returns the current coordinates.
  ///
  /// When [requestPermission] is `false`, returns [LocationPermissionNotDetermined]
  /// instead of prompting the OS permission dialog.
  Future<LocationResult> getCurrentPosition({bool requestPermission = false});
}

/// Domain repository contract for Open-Meteo weather with Drift caching.
abstract interface class WeatherRepository {
  /// Resolves weather for the user's configured GPS or manual city location.
  Future<WeatherState> getWeather({
    required AppSettings settings,
    bool forceRefresh = false,
    bool requestGpsPermission = false,
  });

  /// Searches manual cities via Open-Meteo Geocoding API.
  Future<List<GeocodingCity>> searchCities(
    String query, {
    String language = 'fr',
  });

  /// Returns the last cached [WeatherSnapshot] from Drift `weather_cache`, if any.
  Future<WeatherSnapshot?> getCachedWeather();

  /// Clears the singleton `weather_cache` entry.
  Future<void> clearCache();
}
