// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/settings/domain/all_day_reminder_schedule.dart';

void main() {
  group('AllDayReminderSchedule', () {
    test('encodes and decodes same-day default 09:00 as 540 minutes', () {
      const schedule = AllDayReminderSchedule(
        daysBefore: 0,
        hour: 9,
        minute: 0,
      );
      expect(schedule.toStorageMinutes(), 540);
      expect(AllDayReminderSchedule.fromStorageMinutes(540), schedule);
      expect(schedule.formatTime24h(), '09:00');
    });

    test('encodes and decodes 1 day before and 2 days before accurately', () {
      const oneDayBefore = AllDayReminderSchedule(
        daysBefore: 1,
        hour: 9,
        minute: 30,
      );
      final encodedOne = oneDayBefore.toStorageMinutes();
      expect(encodedOne, -1440 + 570);
      expect(
        AllDayReminderSchedule.fromStorageMinutes(encodedOne),
        oneDayBefore,
      );

      const twoDaysBefore = AllDayReminderSchedule(
        daysBefore: 2,
        hour: 18,
        minute: 15,
      );
      final encodedTwo = twoDaysBefore.toStorageMinutes();
      expect(encodedTwo, -2880 + (18 * 60 + 15));
      expect(
        AllDayReminderSchedule.fromStorageMinutes(encodedTwo),
        twoDaysBefore,
      );
    });

    test('handles midnight boundaries cleanly', () {
      const sameDayMidnight = AllDayReminderSchedule(
        daysBefore: 0,
        hour: 0,
        minute: 0,
      );
      expect(sameDayMidnight.toStorageMinutes(), 0);
      expect(AllDayReminderSchedule.fromStorageMinutes(0), sameDayMidnight);

      const prevDay2359 = AllDayReminderSchedule(
        daysBefore: 1,
        hour: 23,
        minute: 59,
      );
      expect(prevDay2359.toStorageMinutes(), -1);
      expect(AllDayReminderSchedule.fromStorageMinutes(-1), prevDay2359);
    });
  });
}
