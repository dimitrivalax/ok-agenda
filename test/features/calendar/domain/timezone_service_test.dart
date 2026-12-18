// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';

void main() {
  late TimezoneService service;

  setUp(() {
    service = TimezoneService();
  });

  group('TimezoneService & timezone lock', () {
    test('uses device local timezone when lockTimezone is false', () {
      // 2026-12-18 14:00 UTC -> 15:00 Europe/Paris (UTC+1), 09:00 America/New_York (UTC-5).
      final instantUtc = DateTime.utc(2026, 12, 18, 14, 0);

      final inParis = service.toDisplayTime(
        instantUtc,
        lockTimezone: false,
        lockedTimezoneId: 'Asia/Tokyo',
        deviceTimezoneId: 'Europe/Paris',
      );
      expect(inParis.location.name, 'Europe/Paris');
      expect(inParis.hour, 15);
      expect(inParis.minute, 0);

      final inNewYork = service.toDisplayTime(
        instantUtc,
        lockTimezone: false,
        lockedTimezoneId: 'Europe/Paris',
        deviceTimezoneId: 'America/New_York',
      );
      expect(inNewYork.location.name, 'America/New_York');
      expect(inNewYork.hour, 9);
    });

    test(
      'locks display time to lockedTimezoneId when lockTimezone is true',
      () {
        // User lives in Paris, locks timezone to Europe/Paris, and travels to Tokyo (UTC+9).
        final instantUtc = DateTime.utc(2026, 12, 18, 14, 0);

        final lockedDisplay = service.toDisplayTime(
          instantUtc,
          lockTimezone: true,
          lockedTimezoneId: 'Europe/Paris',
          deviceTimezoneId: 'Asia/Tokyo',
        );
        expect(lockedDisplay.location.name, 'Europe/Paris');
        expect(lockedDisplay.year, 2026);
        expect(lockedDisplay.month, 12);
        expect(lockedDisplay.day, 18);
        expect(lockedDisplay.hour, 15);

        // Same instant without lock in Tokyo would be 23:00.
        final unlockedDisplay = service.toDisplayTime(
          instantUtc,
          lockTimezone: false,
          lockedTimezoneId: 'Europe/Paris',
          deviceTimezoneId: 'Asia/Tokyo',
        );
        expect(unlockedDisplay.location.name, 'Asia/Tokyo');
        expect(unlockedDisplay.hour, 23);
      },
    );

    test(
      'keeps all-day event floating calendar date invariant across timezones',
      () {
        final christmas = CalendarEvent(
          id: 'xmas',
          calendarId: 'local-default',
          title: 'Noël',
          isAllDay: true,
          startAt: DateTime.utc(2026, 12, 25),
          endAt: DateTime.utc(2026, 12, 26),
          timezoneId: 'Europe/Paris',
          updatedAt: DateTime.utc(2026, 12, 1),
        );

        final inLosAngeles = service.projectEventRange(
          christmas,
          lockTimezone: false,
          deviceTimezoneId: 'America/Los_Angeles',
        );
        expect(inLosAngeles.timezoneId, 'America/Los_Angeles');
        expect(inLosAngeles.start.year, 2026);
        expect(inLosAngeles.start.month, 12);
        expect(inLosAngeles.start.day, 25);
        expect(inLosAngeles.start.hour, 0);
      },
    );

    test('falls back safely when timezone identifiers are invalid', () {
      final effective = service.resolveEffectiveTimezoneId(
        lockTimezone: true,
        lockedTimezoneId: 'Mars/Olympus_Mons',
        deviceTimezoneId: 'Europe/Paris',
      );
      expect(effective, 'Europe/Paris');

      final fallbackUtc = service.resolveEffectiveTimezoneId(
        lockTimezone: false,
        deviceTimezoneId: 'Invalid/Zone',
      );
      expect(fallbackUtc, 'UTC');
    });
  });
}
