// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';

void main() {
  group('CalendarItem value semantics & factories', () {
    final baseEvent = CalendarEvent(
      id: 'evt-1',
      calendarId: 'local-default',
      title: 'Réunion',
      startAt: DateTime.utc(2026, 12, 18, 9, 0),
      endAt: DateTime.utc(2026, 12, 18, 10, 0),
      timezoneId: 'Europe/Paris',
      updatedAt: DateTime.utc(2026, 12, 18),
    );

    test(
      'EventCalendarItem.fromOccurrence handles single and recurring IDs',
      () {
        final single = EventCalendarItem.fromOccurrence(
          event: baseEvent,
          occurrenceStartAt: baseEvent.startAt,
          occurrenceEndAt: baseEvent.endAt,
          colorHex: 0xFFC23614,
          calendarName: 'Mon agenda',
        );
        final singleCopy = EventCalendarItem.fromOccurrence(
          event: baseEvent,
          occurrenceStartAt: baseEvent.startAt,
          occurrenceEndAt: baseEvent.endAt,
          colorHex: 0xFFC23614,
          calendarName: 'Mon agenda',
        );
        expect(single.id, 'evt-1');
        expect(single.title, 'Réunion');
        expect(single.isAllDay, isFalse);
        expect(single, equals(singleCopy));
        expect(single.hashCode, equals(singleCopy.hashCode));

        final recurring = baseEvent.copyWith(rrule: 'FREQ=WEEKLY');
        final occ = EventCalendarItem.fromOccurrence(
          event: recurring,
          occurrenceStartAt: DateTime.utc(2026, 12, 25, 9, 0),
          occurrenceEndAt: DateTime.utc(2026, 12, 25, 10, 0),
          colorHex: 0xFF2F7CF6,
          isNativeCalendar: true,
          calendarName: 'Pro',
        );
        expect(occ.id, startsWith('evt-1@'));
        expect(occ == single, isFalse);
      },
    );

    test('TaskCalendarItem equality and hashCode', () {
      final a = TaskCalendarItem(
        id: 'task:1',
        taskId: '1',
        title: 'Relire spec',
        startAt: DateTime.utc(2026, 12, 18),
        endAt: DateTime.utc(2026, 12, 19),
        isAllDay: true,
        colorHex: 0xFF2F7CF6,
        isCompleted: false,
        priority: EventPriority.high,
        listId: 'work',
        reminderAt: DateTime.utc(2026, 12, 18, 9),
      );
      final b = TaskCalendarItem(
        id: 'task:1',
        taskId: '1',
        title: 'Relire spec',
        startAt: DateTime.utc(2026, 12, 18),
        endAt: DateTime.utc(2026, 12, 19),
        isAllDay: true,
        colorHex: 0xFF2F7CF6,
        isCompleted: false,
        priority: EventPriority.high,
        listId: 'work',
        reminderAt: DateTime.utc(2026, 12, 18, 9),
      );
      final c = TaskCalendarItem(
        id: 'task:2',
        taskId: '2',
        title: 'Autre',
        startAt: DateTime.utc(2026, 12, 18),
        endAt: DateTime.utc(2026, 12, 19),
        isAllDay: true,
        colorHex: 0xFF2F7CF6,
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a == c, isFalse);
    });

    test('NoteReminderCalendarItem equality and hashCode', () {
      final a = NoteReminderCalendarItem(
        id: 'note:1',
        noteId: '1',
        title: 'Rappel notaire',
        startAt: DateTime.utc(2026, 12, 18, 10),
        endAt: DateTime.utc(2026, 12, 18, 10, 30),
        isAllDay: false,
        colorHex: 0xFF7E7DF0,
        hasReminder: true,
        linkedEventId: 'evt-1',
        previewText: 'Pièce d’identité',
      );
      final b = NoteReminderCalendarItem(
        id: 'note:1',
        noteId: '1',
        title: 'Rappel notaire',
        startAt: DateTime.utc(2026, 12, 18, 10),
        endAt: DateTime.utc(2026, 12, 18, 10, 30),
        isAllDay: false,
        colorHex: 0xFF7E7DF0,
        hasReminder: true,
        linkedEventId: 'evt-1',
        previewText: 'Pièce d’identité',
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test(
      'HolidayCalendarItem and ContactBirthdayCalendarItem value semantics',
      () {
        final h1 = HolidayCalendarItem(
          id: 'holiday:FR:2026-12-25',
          title: 'Noël',
          startAt: DateTime.utc(2026, 12, 25),
          endAt: DateTime.utc(2026, 12, 26),
          countryCode: 'FR',
          regionCode: 'FR-57',
        );
        final h2 = HolidayCalendarItem(
          id: 'holiday:FR:2026-12-25',
          title: 'Noël',
          startAt: DateTime.utc(2026, 12, 25),
          endAt: DateTime.utc(2026, 12, 26),
          countryCode: 'FR',
          regionCode: 'FR-57',
        );
        expect(h1.isAllDay, isTrue);
        expect(h1, equals(h2));
        expect(h1.hashCode, equals(h2.hashCode));

        final b1 = ContactBirthdayCalendarItem(
          id: 'birthday:c1:2026',
          contactId: 'c1',
          contactName: 'Alice',
          title: 'Anniversaire de Alice (32 ans)',
          startAt: DateTime.utc(2026, 5, 10),
          endAt: DateTime.utc(2026, 5, 11),
          birthYear: 1994,
          age: 32,
        );
        final b2 = ContactBirthdayCalendarItem(
          id: 'birthday:c1:2026',
          contactId: 'c1',
          contactName: 'Alice',
          title: 'Anniversaire de Alice (32 ans)',
          startAt: DateTime.utc(2026, 5, 10),
          endAt: DateTime.utc(2026, 5, 11),
          birthYear: 1994,
          age: 32,
        );
        expect(b1.isAllDay, isTrue);
        expect(b1, equals(b2));
        expect(b1.hashCode, equals(b2.hashCode));
      },
    );
  });

  group(
    'CalendarItemsFilter, NativeCalendarInfo, Contacts & Timezone DTOs',
    () {
      test(
        'CalendarItemsFilter compares visibleCalendarIds as unordered set',
        () {
          const f1 = CalendarItemsFilter(
            visibleCalendarIds: <String>{'a', 'b'},
          );
          const f2 = CalendarItemsFilter(
            visibleCalendarIds: <String>{'b', 'a'},
          );
          const f3 = CalendarItemsFilter(visibleCalendarIds: <String>{'a'});
          const f4 = CalendarItemsFilter();

          expect(f1, equals(f2));
          expect(f1.hashCode, equals(f2.hashCode));
          expect(f1 == f3, isFalse);
          expect(f1 == f4, isFalse);
          expect(f4, equals(const CalendarItemsFilter()));
          expect(f4.hashCode, equals(const CalendarItemsFilter().hashCode));
        },
      );

      test('NativeSyncResult, NativeCalendarInfo, ContactBirthday & ContactParticipant', () {
        const denied = NativeSyncResult.permissionDenied();
        expect(denied.status, NativeSyncStatus.permissionDenied);
        expect(denied.eventsUpserted, 0);

        const cal1 = NativeCalendarInfo(
          nativeCalendarId: 'c1',
          name: 'Work',
          colorHex: 0xFF0A59F7,
          accountName: 'a@b.c',
          isPrimary: true,
        );
        const cal2 = NativeCalendarInfo(
          nativeCalendarId: 'c1',
          name: 'Work',
          colorHex: 0xFF0A59F7,
          accountName: 'a@b.c',
          isPrimary: true,
        );
        expect(cal1, equals(cal2));
        expect(cal1.hashCode, equals(cal2.hashCode));

        const bd1 = ContactBirthday(
          contactId: 'c1',
          displayName: 'Bob',
          month: 4,
          day: 12,
          birthYear: 1990,
        );
        const bd2 = ContactBirthday(
          contactId: 'c1',
          displayName: 'Bob',
          month: 4,
          day: 12,
          birthYear: 1990,
        );
        expect(bd1, equals(bd2));
        expect(bd1.hashCode, equals(bd2.hashCode));

        const p1 = ContactParticipant(
          contactId: 'c1',
          displayName: 'Bob',
          email: 'bob@example.org',
        );
        const p2 = ContactParticipant(
          contactId: 'c1',
          displayName: 'Bob',
          email: 'bob@example.org',
        );
        expect(p1, equals(p2));
        expect(p1.hashCode, equals(p2.hashCode));
      });

      test(
        'FixedDeviceTimezoneProvider & TimezoneService edge cases',
        () async {
          final provider = FixedDeviceTimezoneProvider('Europe/Paris');
          expect(await provider.getLocalTimezoneId(), 'Europe/Paris');
          provider.setTimezoneId('America/New_York');
          expect(await provider.getLocalTimezoneId(), 'America/New_York');

          final service = TimezoneService();
          expect(service.isValidTimezone(null), isFalse);
          expect(service.isValidTimezone(''), isFalse);
          expect(service.isValidTimezone('UTC'), isTrue);
          expect(service.resolveLocation(null).name, 'Etc/UTC');
          expect(service.resolveLocation('Invalid/Zone').name, 'Etc/UTC');
          expect(
            service.resolveEffectiveTimezoneId(
              lockTimezone: false,
              deviceTimezoneId: 'Invalid/Zone',
            ),
            'UTC',
          );
          expect(service.availableTimezones(), contains('Europe/Paris'));

          final event = CalendarEvent(
            id: 'e1',
            calendarId: 'local-default',
            title: 'All Day',
            startAt: DateTime.utc(2026, 12, 18),
            endAt: DateTime.utc(2026, 12, 19),
            isAllDay: true,
            timezoneId: 'Europe/Paris',
            updatedAt: DateTime.utc(2026, 12, 18),
          );
          final r1 = service.projectEventRange(
            event,
            lockTimezone: true,
            lockedTimezoneId: 'Europe/Paris',
            deviceTimezoneId: 'UTC',
          );
          final r2 = service.projectEventRange(
            event,
            lockTimezone: true,
            lockedTimezoneId: 'Europe/Paris',
            deviceTimezoneId: 'UTC',
          );
          expect(r1, equals(r2));
          expect(r1.hashCode, equals(r2.hashCode));
        },
      );
    },
  );
}
