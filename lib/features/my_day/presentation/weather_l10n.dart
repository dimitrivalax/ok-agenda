// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/features/my_day/domain/my_day_greeting.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';

/// Presentation-layer localization and icon mappers for WMO weather codes
/// and dynamic time-of-day greetings.
abstract final class MyDayPresentationMapper {
  /// Returns the localized condition label (FR/EN) for a WMO [weatherCode].
  static String conditionLabel(AppLocalizations l10n, int weatherCode) {
    final descriptor = WmoWeatherMapper.fromCode(weatherCode);
    return conditionLabelForKind(l10n, descriptor.kind);
  }

  /// Returns the localized condition label (FR/EN) for a [WeatherConditionKind].
  static String conditionLabelForKind(
    AppLocalizations l10n,
    WeatherConditionKind kind,
  ) {
    return switch (kind) {
      WeatherConditionKind.clearSky => l10n.weatherWmoClearSky,
      WeatherConditionKind.mainlyClear => l10n.weatherWmoMainlyClear,
      WeatherConditionKind.partlyCloudy => l10n.weatherWmoPartlyCloudy,
      WeatherConditionKind.overcast => l10n.weatherWmoOvercast,
      WeatherConditionKind.fog => l10n.weatherWmoFog,
      WeatherConditionKind.depositingRimeFog =>
        l10n.weatherWmoDepositingRimeFog,
      WeatherConditionKind.drizzleLight => l10n.weatherWmoDrizzleLight,
      WeatherConditionKind.drizzleModerate => l10n.weatherWmoDrizzleModerate,
      WeatherConditionKind.drizzleDense => l10n.weatherWmoDrizzleDense,
      WeatherConditionKind.freezingDrizzleLight =>
        l10n.weatherWmoFreezingDrizzleLight,
      WeatherConditionKind.freezingDrizzleDense =>
        l10n.weatherWmoFreezingDrizzleDense,
      WeatherConditionKind.rainSlight => l10n.weatherWmoRainSlight,
      WeatherConditionKind.rainModerate => l10n.weatherWmoRainModerate,
      WeatherConditionKind.rainHeavy => l10n.weatherWmoRainHeavy,
      WeatherConditionKind.freezingRainLight =>
        l10n.weatherWmoFreezingRainLight,
      WeatherConditionKind.freezingRainHeavy =>
        l10n.weatherWmoFreezingRainHeavy,
      WeatherConditionKind.snowSlight => l10n.weatherWmoSnowSlight,
      WeatherConditionKind.snowModerate => l10n.weatherWmoSnowModerate,
      WeatherConditionKind.snowHeavy => l10n.weatherWmoSnowHeavy,
      WeatherConditionKind.snowGrains => l10n.weatherWmoSnowGrains,
      WeatherConditionKind.rainShowersSlight =>
        l10n.weatherWmoRainShowersSlight,
      WeatherConditionKind.rainShowersModerate =>
        l10n.weatherWmoRainShowersModerate,
      WeatherConditionKind.rainShowersViolent =>
        l10n.weatherWmoRainShowersViolent,
      WeatherConditionKind.snowShowersSlight =>
        l10n.weatherWmoSnowShowersSlight,
      WeatherConditionKind.snowShowersHeavy => l10n.weatherWmoSnowShowersHeavy,
      WeatherConditionKind.thunderstorm => l10n.weatherWmoThunderstorm,
      WeatherConditionKind.thunderstormHailSlight =>
        l10n.weatherWmoThunderstormHailSlight,
      WeatherConditionKind.thunderstormHailHeavy =>
        l10n.weatherWmoThunderstormHailHeavy,
      WeatherConditionKind.unknown => l10n.weatherWmoUnknown,
    };
  }

  /// Returns a crisp Material icon representing a WMO [weatherCode].
  static IconData conditionIcon(int weatherCode) {
    final descriptor = WmoWeatherMapper.fromCode(weatherCode);
    return switch (descriptor.kind) {
      WeatherConditionKind.clearSky => Icons.wb_sunny_rounded,
      WeatherConditionKind.mainlyClear ||
      WeatherConditionKind.partlyCloudy => Icons.wb_cloudy_rounded,
      WeatherConditionKind.overcast => Icons.cloud_rounded,
      WeatherConditionKind.fog ||
      WeatherConditionKind.depositingRimeFog => Icons.foggy,
      WeatherConditionKind.drizzleLight ||
      WeatherConditionKind.drizzleModerate ||
      WeatherConditionKind.drizzleDense ||
      WeatherConditionKind.freezingDrizzleLight ||
      WeatherConditionKind.freezingDrizzleDense => Icons.grain_rounded,
      WeatherConditionKind.rainSlight ||
      WeatherConditionKind.rainModerate ||
      WeatherConditionKind.rainHeavy ||
      WeatherConditionKind.freezingRainLight ||
      WeatherConditionKind.freezingRainHeavy ||
      WeatherConditionKind.rainShowersSlight ||
      WeatherConditionKind.rainShowersModerate ||
      WeatherConditionKind.rainShowersViolent => Icons.umbrella_rounded,
      WeatherConditionKind.snowSlight ||
      WeatherConditionKind.snowModerate ||
      WeatherConditionKind.snowHeavy ||
      WeatherConditionKind.snowGrains ||
      WeatherConditionKind.snowShowersSlight ||
      WeatherConditionKind.snowShowersHeavy => Icons.ac_unit_rounded,
      WeatherConditionKind.thunderstorm ||
      WeatherConditionKind.thunderstormHailSlight ||
      WeatherConditionKind.thunderstormHailHeavy => Icons.thunderstorm_rounded,
      WeatherConditionKind.unknown => Icons.thermostat_rounded,
    };
  }

  /// Returns the localized greeting string for [period].
  static String greetingText(
    AppLocalizations l10n,
    MyDayGreetingPeriod period,
  ) {
    return switch (period) {
      MyDayGreetingPeriod.morning => l10n.myDayGreetingMorning,
      MyDayGreetingPeriod.afternoon => l10n.myDayGreetingAfternoon,
      MyDayGreetingPeriod.evening => l10n.myDayGreetingEvening,
      MyDayGreetingPeriod.night => l10n.myDayGreetingNight,
    };
  }
}
