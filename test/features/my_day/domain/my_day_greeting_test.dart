// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/features/my_day/domain/my_day_greeting.dart';
import 'package:ok_agenda/features/my_day/presentation/weather_l10n.dart';
import 'package:ok_agenda/l10n/app_localizations_en.dart';
import 'package:ok_agenda/l10n/app_localizations_fr.dart';

void main() {
  group('MyDayGreeting', () {
    test(
      'resolves all four greeting buckets at boundary hours via FixedClock',
      () {
        final cases = <(int hour, int minute, MyDayGreetingPeriod expected)>[
          (0, 0, MyDayGreetingPeriod.night),
          (4, 59, MyDayGreetingPeriod.night),
          (5, 0, MyDayGreetingPeriod.morning),
          (8, 26, MyDayGreetingPeriod.morning),
          (11, 59, MyDayGreetingPeriod.morning),
          (12, 0, MyDayGreetingPeriod.afternoon),
          (15, 30, MyDayGreetingPeriod.afternoon),
          (17, 59, MyDayGreetingPeriod.afternoon),
          (18, 0, MyDayGreetingPeriod.evening),
          (21, 59, MyDayGreetingPeriod.evening),
          (22, 0, MyDayGreetingPeriod.night),
          (23, 59, MyDayGreetingPeriod.night),
        ];

        for (final (hour, minute, expected) in cases) {
          final clock = FixedClock(DateTime(2026, 12, 18, hour, minute));
          expect(
            MyDayGreeting.currentPeriod(clock),
            expected,
            reason: 'Expected $expected at $hour:$minute',
          );
        }
      },
    );

    test('maps greeting periods to spec FR and EN localized copy', () {
      final fr = AppLocalizationsFr();
      final en = AppLocalizationsEn();

      expect(
        MyDayPresentationMapper.greetingText(fr, MyDayGreetingPeriod.morning),
        'Bonjour, passez une bonne journée !',
      );
      expect(
        MyDayPresentationMapper.greetingText(fr, MyDayGreetingPeriod.afternoon),
        'Bon après-midi !',
      );
      expect(
        MyDayPresentationMapper.greetingText(fr, MyDayGreetingPeriod.evening),
        'Bonsoir !',
      );
      expect(
        MyDayPresentationMapper.greetingText(fr, MyDayGreetingPeriod.night),
        'Bonne nuit !',
      );

      expect(
        MyDayPresentationMapper.greetingText(en, MyDayGreetingPeriod.morning),
        'Good morning, have a great day!',
      );
      expect(
        MyDayPresentationMapper.greetingText(en, MyDayGreetingPeriod.afternoon),
        'Good afternoon!',
      );
      expect(
        MyDayPresentationMapper.greetingText(en, MyDayGreetingPeriod.evening),
        'Good evening!',
      );
      expect(
        MyDayPresentationMapper.greetingText(en, MyDayGreetingPeriod.night),
        'Good night!',
      );
    });
  });
}
