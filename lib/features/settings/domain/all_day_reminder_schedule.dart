// SPDX-License-Identifier: EUPL-1.2

/// Preset default reminder options (`09-SPEC-TRANSVERSAL.md` section 2.4).
///
/// `-1` represents "None" (`Aucun`), `0` represents "At time of event".
const List<int> kDefaultReminderSettingOptions = <int>[
  -1,
  0,
  5,
  10,
  15,
  30,
  60,
  1440,
];

/// Supported first-day-of-week ISO weekday choices (`09-SPEC-TRANSVERSAL.md`).
/// `1` = Monday, `7` = Sunday, `6` = Saturday.
const List<int> kFirstDayOfWeekOptions = <int>[1, 7, 6];

/// Structured representation of `AppSettings.allDayReminderMinutes`.
///
/// Encoding aligns directly with `LocalNotificationService.computeEventReminderTriggerAt`:
/// `dayStartLocal.add(Duration(minutes: totalOffsetMinutes))`.
/// - Same day (`daysBefore == 0`) at `09:00` → `+540`
/// - 1 day before (`daysBefore == 1`) at `09:00` → `-1440 + 540 = -900`
/// - 2 days before (`daysBefore == 2`) at `09:00` → `-2880 + 540 = -2340`
final class AllDayReminderSchedule {
  const AllDayReminderSchedule({
    required this.daysBefore,
    required this.hour,
    required this.minute,
  });

  static const int minutesPerDay = 1440;
  static const int maxDaysBefore = 2;

  /// Number of days before the all-day event (`0` = same day, `1`, or `2`).
  final int daysBefore;

  /// Hour of day (`0..23`).
  final int hour;

  /// Minute of hour (`0..59`).
  final int minute;

  /// Encodes this schedule into `AppSettings.allDayReminderMinutes`.
  int toStorageMinutes() {
    final clampedDays = daysBefore.clamp(0, maxDaysBefore);
    final clampedHour = hour.clamp(0, 23);
    final clampedMinute = minute.clamp(0, 59);
    return (clampedHour * 60 + clampedMinute) - (clampedDays * minutesPerDay);
  }

  /// Decodes `AppSettings.allDayReminderMinutes` into a structured schedule.
  factory AllDayReminderSchedule.fromStorageMinutes(int totalMinutes) {
    final int daysBefore;
    final int timeOfDayMinutes;
    if (totalMinutes >= 0) {
      daysBefore = 0;
      timeOfDayMinutes = totalMinutes % minutesPerDay;
    } else {
      // Floor-divide negative offsets so `-900` => 1 day before, `540` (09:00).
      final rawDays = ((-totalMinutes - 1) ~/ minutesPerDay) + 1;
      daysBefore = rawDays.clamp(0, maxDaysBefore);
      final shifted = totalMinutes + (rawDays * minutesPerDay);
      timeOfDayMinutes = shifted.clamp(0, minutesPerDay - 1);
    }
    return AllDayReminderSchedule(
      daysBefore: daysBefore,
      hour: timeOfDayMinutes ~/ 60,
      minute: timeOfDayMinutes % 60,
    );
  }

  /// Formats `HH:MM` (24-hour clock).
  String formatTime24h() {
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  AllDayReminderSchedule copyWith({int? daysBefore, int? hour, int? minute}) {
    return AllDayReminderSchedule(
      daysBefore: daysBefore ?? this.daysBefore,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AllDayReminderSchedule &&
            other.daysBefore == daysBefore &&
            other.hour == hour &&
            other.minute == minute;
  }

  @override
  int get hashCode => Object.hash(daysBefore, hour, minute);

  @override
  String toString() =>
      'AllDayReminderSchedule(daysBefore: $daysBefore, time: ${formatTime24h()})';
}
