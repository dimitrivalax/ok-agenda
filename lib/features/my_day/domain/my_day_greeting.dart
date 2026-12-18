// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/clock/clock.dart';

/// Time-of-day greeting buckets for `WeatherBannerCard`
/// (`06-SPEC-MA-JOURNEE.md` section 2.2).
enum MyDayGreetingPeriod {
  /// `05:00 – 11:59`
  morning,

  /// `12:00 – 17:59`
  afternoon,

  /// `18:00 – 21:59`
  evening,

  /// `22:00 – 04:59`
  night,
}

/// Pure domain resolver mapping a local wall-clock time to a [MyDayGreetingPeriod].
abstract final class MyDayGreeting {
  /// Resolves the greeting bucket for [localTime].
  static MyDayGreetingPeriod resolvePeriod(DateTime localTime) {
    final hour = localTime.hour;
    if (hour >= 5 && hour < 12) {
      return MyDayGreetingPeriod.morning;
    }
    if (hour >= 12 && hour < 18) {
      return MyDayGreetingPeriod.afternoon;
    }
    if (hour >= 18 && hour < 22) {
      return MyDayGreetingPeriod.evening;
    }
    return MyDayGreetingPeriod.night;
  }

  /// Resolves the current greeting bucket from an injectable [Clock].
  static MyDayGreetingPeriod currentPeriod(Clock clock) {
    return resolvePeriod(clock.now());
  }
}
