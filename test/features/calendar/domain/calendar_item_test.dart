// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';

void main() {
  group('CalendarItem sealed hierarchy & CalendarEvent', () {
    test('supports exhaustive Dart 3 pattern matching over all 5 item kinds', () {
      final baseEvent = CalendarEvent(
        id: 'evt-1',
        calendarId: 'local-default',
        title: 'Réunion',
        startAt: DateTime.utc(2026, 12, 18, 9, 0),
        endAt: DateTime.utc(2026, 12, 18, 10, 0),
        rrule: 'FREQ=WEEKLY',
        updatedAt: DateTime.utc(2026, 12, 18),
      );
      expect(baseEvent.isRecurring, isTrue);
      expect(baseEvent.isNative, isFalse);
      expect(baseEvent.duration, const Duration(hours: 1));

      final items = <CalendarItem>[
        EventCalendarItem.fromOccurrence(
          event: baseEvent,
          occurrenceStartAt: DateTime.utc(2026, 12, 25, 9, 0),
          occurrenceEndAt: DateTime.utc(2026, 12, 25, 10, 0),
          colorHex: 0xFF2F7CF6,
        ),
        TaskCalendarItem(
          id: 'task:t1',
          taskId: 't1',
          title: 'Tâche',
          startAt: DateTime.utc(2026, 12, 18, 12, 0),
          endAt: DateTime.utc(2026, 12, 18, 12, 30),
          isAllDay: false,
          colorHex: 0xFF2EAD6B,
        ),
        NoteReminderCalendarItem(
          id: 'note:n1',
          noteId: 'n1',
          title: 'Note',
          startAt: DateTime.utc(2026, 12, 18, 14, 0),
          endAt: DateTime.utc(2026, 12, 18, 14, 30),
          isAllDay: false,
          colorHex: 0xFFF59E0B,
          hasReminder: true,
        ),
        HolidayCalendarItem(
          id: 'FR:ALL:2026-12-25:noel',
          title: 'Noël',
          startAt: DateTime.utc(2026, 12, 25),
          endAt: DateTime.utc(2026, 12, 26),
          countryCode: 'FR',
        ),
        ContactBirthdayCalendarItem(
          id: 'birthday:c1:2026',
          contactId: 'c1',
          contactName: 'Alice',
          title: 'Anniversaire de Alice (32 ans)',
          startAt: DateTime.utc(2026, 12, 18),
          endAt: DateTime.utc(2026, 12, 19),
          birthYear: 1994,
          age: 32,
        ),
      ];

      final labels = items
          .map(
            (item) => switch (item) {
              EventCalendarItem(:final id) => 'event:$id',
              TaskCalendarItem(:final taskId) => 'task:$taskId',
              NoteReminderCalendarItem(:final noteId) => 'note:$noteId',
              HolidayCalendarItem(:final countryCode) => 'holiday:$countryCode',
              ContactBirthdayCalendarItem(:final contactId) =>
                'birthday:$contactId',
            },
          )
          .toList();

      expect(labels, <String>[
        'event:evt-1@${DateTime.utc(2026, 12, 25, 9, 0).millisecondsSinceEpoch}',
        'task:t1',
        'note:n1',
        'holiday:FR',
        'birthday:c1',
      ]);
    });

    test('EventExtension builds composite key and detects enrichment', () {
      expect(EventExtension.buildNativeKey('cal-1', 'evt-9'), 'cal-1::evt-9');
      final empty = EventExtension(
        nativeKey: 'cal-1::evt-9',
        updatedAt: DateTime.utc(2026, 12, 18),
      );
      expect(empty.hasEnrichment, isFalse);

      final enriched = empty.copyWith(
        priority: EventPriority.high,
        emoji: '🔥',
      );
      expect(enriched.hasEnrichment, isTrue);
    });
  });
}
