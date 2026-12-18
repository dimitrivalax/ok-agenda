// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/my_day/presentation/weather_l10n.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/l10n/app_localizations_en.dart';
import 'package:ok_agenda/l10n/app_localizations_fr.dart';

void main() {
  group('WmoWeatherMapper', () {
    test('maps every standard Open-Meteo WMO code to a non-unknown kind, emoji, and FR/EN labels', () {
      final fr = AppLocalizationsFr();
      final en = AppLocalizationsEn();

      expect(WmoWeatherMapper.allStandardCodes.length, 28);

      for (final code in WmoWeatherMapper.allStandardCodes) {
        final descriptor = WmoWeatherMapper.fromCode(code);
        expect(descriptor.code, code);
        expect(
          descriptor.kind,
          isNot(WeatherConditionKind.unknown),
          reason: 'WMO code $code should have a dedicated WeatherConditionKind',
        );
        expect(descriptor.emoji.trim(), isNotEmpty);

        final frLabel = MyDayPresentationMapper.conditionLabel(fr, code);
        final enLabel = MyDayPresentationMapper.conditionLabel(en, code);
        expect(frLabel.trim(), isNotEmpty);
        expect(enLabel.trim(), isNotEmpty);
        expect(MyDayPresentationMapper.conditionIcon(code), isNotNull);
      }

      // Spot-check key codes from spec 06-SPEC-MA-JOURNEE.md section 3.2
      expect(WmoWeatherMapper.fromCode(0).emoji, '☀️');
      expect(MyDayPresentationMapper.conditionLabel(fr, 0), 'Ciel dégagé');
      expect(MyDayPresentationMapper.conditionLabel(en, 0), 'Clear sky');

      expect(WmoWeatherMapper.fromCode(2).emoji, '⛅');
      expect(MyDayPresentationMapper.conditionLabel(fr, 2), 'Éclaircies');
      expect(MyDayPresentationMapper.conditionLabel(en, 2), 'Partly cloudy');

      expect(WmoWeatherMapper.fromCode(45).kind, WeatherConditionKind.fog);
      expect(
        WmoWeatherMapper.fromCode(63).kind,
        WeatherConditionKind.rainModerate,
      );
      expect(
        WmoWeatherMapper.fromCode(75).kind,
        WeatherConditionKind.snowHeavy,
      );
      expect(
        WmoWeatherMapper.fromCode(80).kind,
        WeatherConditionKind.rainShowersSlight,
      );
      expect(
        WmoWeatherMapper.fromCode(95).kind,
        WeatherConditionKind.thunderstorm,
      );
    });

    test('falls back gracefully for unknown WMO codes', () {
      final fr = AppLocalizationsFr();
      final en = AppLocalizationsEn();
      final descriptor = WmoWeatherMapper.fromCode(999);

      expect(descriptor.kind, WeatherConditionKind.unknown);
      expect(descriptor.emoji, '🌡️');
      expect(
        MyDayPresentationMapper.conditionLabel(fr, 999),
        'Conditions variables',
      );
      expect(
        MyDayPresentationMapper.conditionLabel(en, 999),
        'Variable conditions',
      );
    });
  });

  group('WeatherUnitConverter', () {
    test('converts accurately between Celsius and Fahrenheit', () {
      expect(WeatherUnitConverter.celsiusToFahrenheit(0), closeTo(32.0, 0.001));
      expect(
        WeatherUnitConverter.celsiusToFahrenheit(100),
        closeTo(212.0, 0.001),
      );
      expect(
        WeatherUnitConverter.celsiusToFahrenheit(-40),
        closeTo(-40.0, 0.001),
      );
      expect(
        WeatherUnitConverter.celsiusToFahrenheit(12),
        closeTo(53.6, 0.001),
      );

      expect(WeatherUnitConverter.fahrenheitToCelsius(32), closeTo(0.0, 0.001));
      expect(
        WeatherUnitConverter.fahrenheitToCelsius(212),
        closeTo(100.0, 0.001),
      );
      expect(
        WeatherUnitConverter.fahrenheitToCelsius(-40),
        closeTo(-40.0, 0.001),
      );
    });

    test('formats degrees, units, and min/max strings in °C and °F', () {
      expect(
        WeatherUnitConverter.formatDegrees(12.4, WeatherUnit.celsius),
        '12°',
      );
      expect(
        WeatherUnitConverter.formatDegrees(12.0, WeatherUnit.fahrenheit),
        '54°',
      );

      expect(
        WeatherUnitConverter.formatWithUnit(12.0, WeatherUnit.celsius),
        '12°C',
      );
      expect(
        WeatherUnitConverter.formatWithUnit(12.0, WeatherUnit.fahrenheit),
        '54°F',
      );

      expect(
        WeatherUnitConverter.formatMinMax(7.0, 14.0, WeatherUnit.celsius),
        '7°/14°',
      );
      expect(
        WeatherUnitConverter.formatMinMax(7.0, 14.0, WeatherUnit.fahrenheit),
        '45°/57°',
      );
    });
  });

  group('GeoDistance', () {
    test('computes Haversine distance accurately', () {
      expect(GeoDistance.kilometers(48.8566, 2.3522, 48.8566, 2.3522), 0.0);

      // Paris Notre-Dame to Eiffel Tower (~4.1 km)
      final withinParis = GeoDistance.kilometers(
        48.8530,
        2.3499,
        48.8584,
        2.2945,
      );
      expect(withinParis, greaterThan(3.5));
      expect(withinParis, lessThan(4.8));

      // Paris to Versailles (~17 km)
      final parisVersailles = GeoDistance.kilometers(
        48.8566,
        2.3522,
        48.8049,
        2.1204,
      );
      expect(parisVersailles, greaterThan(15.0));
      expect(parisVersailles, lessThan(20.0));
    });
  });
}
