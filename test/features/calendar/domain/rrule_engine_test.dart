// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  late TimezoneService timezoneService;
  late RruleEngine engine;

  CalendarEvent makeEvent({
    String id = 'evt-1',
    DateTime? startAt,
    DateTime? endAt,
    bool isAllDay = false,
    String timezoneId = 'UTC',
    String? rrule,
    List<String> exdates = const <String>[],
  }) {
    final start = startAt ?? DateTime.utc(2026, 1, 1, 9, 0);
    final end = endAt ?? start.add(const Duration(hours: 1));
    return CalendarEvent(
      id: id,
      calendarId: 'local-default',
      title: 'Test Event',
      isAllDay: isAllDay,
      startAt: start,
      endAt: end,
      timezoneId: timezoneId,
      rrule: rrule,
      exdates: exdates,
      updatedAt: DateTime.utc(2026, 1, 1),
    );
  }

  setUp(() {
    timezoneService = TimezoneService();
    engine = RruleEngine(timezoneService: timezoneService);
  });

  group('RruleSpec parsing & serialization', () {
    test('parses and serializes standard RFC 5545 rules with RRULE prefix', () {
      final spec = RruleSpec.tryParse(
        'RRULE:FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE,FR;COUNT=6',
      );
      expect(spec, isNotNull);
      expect(spec!.frequency, RruleFrequency.weekly);
      expect(spec.interval, 2);
      expect(spec.byDay, const <RruleByDay>[
        RruleByDay(DateTime.monday),
        RruleByDay(DateTime.wednesday),
        RruleByDay(DateTime.friday),
      ]);
      expect(spec.count, 6);
      expect(
        spec.toRruleString(),
        'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE,FR;COUNT=6',
      );
    });

    test('defensively returns null for malformed or unsupported RRULEs', () {
      expect(RruleSpec.tryParse(null), isNull);
      expect(RruleSpec.tryParse(''), isNull);
      expect(RruleSpec.tryParse('NOT_AN_RRULE'), isNull);
      expect(RruleSpec.tryParse('FREQ=MINUTELY;INTERVAL=5'), isNull);
    });
  });

  group('DAILY expansion', () {
    test('expands daily with INTERVAL and COUNT', () {
      final event = makeEvent(
        startAt: DateTime.utc(2026, 12, 1, 9, 0),
        rrule: 'FREQ=DAILY;INTERVAL=2;COUNT=4',
      );
      final occurrences = engine.expand(
        event,
        DateTime.utc(2026, 12, 1),
        DateTime.utc(2026, 12, 31),
      );
      expect(occurrences.map((o) => o.dateIso).toList(), <String>[
        '2026-12-01',
        '2026-12-03',
        '2026-12-05',
        '2026-12-07',
      ]);
    });

    test('expands daily bounded by UNTIL and fast-forwards distant ranges', () {
      final event = makeEvent(
        startAt: DateTime.utc(2024, 1, 1, 10, 0),
        rrule: 'FREQ=DAILY;UNTIL=20280105T235959Z',
      );
      final occurrences = engine.expand(
        event,
        DateTime.utc(2028, 1, 2),
        DateTime.utc(2028, 1, 10),
      );
      expect(occurrences.map((o) => o.dateIso).toList(), <String>[
        '2028-01-02',
        '2028-01-03',
        '2028-01-04',
        '2028-01-05',
      ]);
    });
  });

  group('WEEKLY expansion', () {
    test('expands multi-day BYDAY with INTERVAL=2', () {
      // 2026-12-14 is Monday.
      final event = makeEvent(
        startAt: DateTime.utc(2026, 12, 14, 9, 0),
        rrule: 'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE,FR',
      );
      final occurrences = engine.expand(
        event,
        DateTime.utc(2026, 12, 14),
        DateTime.utc(2027, 1, 3),
      );
      expect(occurrences.map((o) => o.dateIso).toList(), <String>[
        '2026-12-14', // Mon W1
        '2026-12-16', // Wed W1
        '2026-12-18', // Fri W1
        '2026-12-28', // Mon W3
        '2026-12-30', // Wed W3
        '2027-01-01', // Fri W3
      ]);
    });

    test('skips weekdays earlier than start date in the initial week', () {
      // 2026-12-16 is Wednesday.
      final event = makeEvent(
        startAt: DateTime.utc(2026, 12, 16, 9, 0),
        rrule: 'FREQ=WEEKLY;BYDAY=MO,WE,FR;COUNT=4',
      );
      final occurrences = engine.expand(
        event,
        DateTime.utc(2026, 12, 1),
        DateTime.utc(2026, 12, 31),
      );
      expect(occurrences.map((o) => o.dateIso).toList(), <String>[
        '2026-12-16',
        '2026-12-18',
        '2026-12-21',
        '2026-12-23',
      ]);
    });
  });

  group('MONTHLY expansion', () {
    test(
      'clamps end-of-month 31 -> 28 Feb (non-leap) and 29 Feb (leap year)',
      () {
        final nonLeapEvent = makeEvent(
          startAt: DateTime.utc(2026, 1, 31, 8, 0),
          rrule: 'FREQ=MONTHLY;COUNT=4',
        );
        final nonLeap = engine.expand(
          nonLeapEvent,
          DateTime.utc(2026, 1, 1),
          DateTime.utc(2026, 5, 1),
        );
        expect(nonLeap.map((o) => o.dateIso).toList(), <String>[
          '2026-01-31',
          '2026-02-28',
          '2026-03-31',
          '2026-04-30',
        ]);

        final leapEvent = makeEvent(
          startAt: DateTime.utc(2028, 1, 31, 8, 0),
          rrule: 'FREQ=MONTHLY;BYMONTHDAY=31;COUNT=4',
        );
        final leap = engine.expand(
          leapEvent,
          DateTime.utc(2028, 1, 1),
          DateTime.utc(2028, 5, 1),
        );
        expect(leap.map((o) => o.dateIso).toList(), <String>[
          '2028-01-31',
          '2028-02-29',
          '2028-03-31',
          '2028-04-30',
        ]);
      },
    );

    test('supports positional BYDAY (2MO and -1FR)', () {
      final secondMonday = makeEvent(
        startAt: DateTime.utc(2026, 1, 12, 10, 0),
        rrule: 'FREQ=MONTHLY;BYDAY=2MO;COUNT=3',
      );
      final occurrences = engine.expand(
        secondMonday,
        DateTime.utc(2026, 1, 1),
        DateTime.utc(2026, 4, 1),
      );
      expect(occurrences.map((o) => o.dateIso).toList(), <String>[
        '2026-01-12',
        '2026-02-09',
        '2026-03-09',
      ]);

      final lastFriday = makeEvent(
        startAt: DateTime.utc(2026, 1, 30, 17, 0),
        rrule: 'FREQ=MONTHLY;BYDAY=-1FR;COUNT=3',
      );
      final fridays = engine.expand(
        lastFriday,
        DateTime.utc(2026, 1, 1),
        DateTime.utc(2026, 4, 1),
      );
      expect(fridays.map((o) => o.dateIso).toList(), <String>[
        '2026-01-30',
        '2026-02-27',
        '2026-03-27',
      ]);
    });
  });

  group('YEARLY expansion', () {
    test(
      'handles Feb 29 leap-year recurrence across leap and non-leap years',
      () {
        final leapBirthday = makeEvent(
          startAt: DateTime.utc(2024, 2, 29),
          endAt: DateTime.utc(2024, 3, 1),
          isAllDay: true,
          rrule: 'FREQ=YEARLY;INTERVAL=1',
        );
        final occurrences = engine.expand(
          leapBirthday,
          DateTime.utc(2024, 1, 1),
          DateTime.utc(2028, 12, 31),
        );
        expect(occurrences.map((o) => o.dateIso).toList(), <String>[
          '2024-02-29',
          '2025-02-28',
          '2026-02-28',
          '2027-02-28',
          '2028-02-29',
        ]);
      },
    );
  });

  group('EXDATE exclusion, DST preservation & defensive fallback', () {
    test('excludes exdates while preserving RFC 5545 COUNT semantics', () {
      final event = makeEvent(
        startAt: DateTime.utc(2026, 12, 1, 9, 0),
        rrule: 'FREQ=DAILY;COUNT=4',
        exdates: const <String>['2026-12-02'],
      );
      final occurrences = engine.expand(
        event,
        DateTime.utc(2026, 12, 1),
        DateTime.utc(2026, 12, 10),
      );
      expect(occurrences.map((o) => o.dateIso).toList(), <String>[
        '2026-12-01',
        '2026-12-03',
        '2026-12-04',
      ]);
    });

    test('preserves local wall-clock hour across Europe/Paris DST switch', () {
      final paris = timezoneService.resolveLocation('Europe/Paris');
      // 2026-03-28 09:00 CET (UTC+1 = 08:00Z) -> DST starts 2026-03-29 -> 09:00 CEST (UTC+2 = 07:00Z).
      final startUtc = tz.TZDateTime(paris, 2026, 3, 28, 9, 0).toUtc();
      final event = makeEvent(
        startAt: startUtc,
        endAt: startUtc.add(const Duration(hours: 1)),
        timezoneId: 'Europe/Paris',
        rrule: 'FREQ=DAILY;COUNT=3',
      );
      final occurrences = engine.expand(
        event,
        DateTime.utc(2026, 3, 28),
        DateTime.utc(2026, 4, 1),
      );

      expect(occurrences, hasLength(3));
      expect(occurrences[0].startAt, DateTime.utc(2026, 3, 28, 8, 0));
      expect(occurrences[1].startAt, DateTime.utc(2026, 3, 29, 7, 0));
      expect(occurrences[2].startAt, DateTime.utc(2026, 3, 30, 7, 0));

      for (final occ in occurrences) {
        final local = tz.TZDateTime.from(occ.startAt, paris);
        expect(local.hour, 9);
        expect(local.minute, 0);
      }
    });

    test('falls back safely to single base occurrence on invalid RRULE', () {
      final event = makeEvent(
        startAt: DateTime.utc(2026, 12, 18, 14, 0),
        rrule: 'INVALID;;;RULE',
      );
      final occurrences = engine.expand(
        event,
        DateTime.utc(2026, 12, 1),
        DateTime.utc(2026, 12, 31),
      );
      expect(occurrences, hasLength(1));
      expect(occurrences.single.dateIso, '2026-12-18');
    });
  });

  group('Series splitting', () {
    test('splitThisOccurrence adds exdate and detaches single event', () {
      final series = makeEvent(
        id: 'series-1',
        startAt: DateTime.utc(2026, 12, 1, 9, 0),
        rrule: 'FREQ=DAILY;COUNT=5',
      );
      final split = engine.splitThisOccurrence(
        series: series,
        occurrenceStart: DateTime.utc(2026, 12, 3, 9, 0),
        modifiedOccurrence: series.copyWith(
          title: 'Moved Meeting',
          startAt: DateTime.utc(2026, 12, 3, 11, 0),
          endAt: DateTime.utc(2026, 12, 3, 12, 0),
        ),
        detachedEventId: 'detached-1',
      );

      expect(split.updatedSeries.exdates, contains('2026-12-03'));
      expect(split.detachedEvent.id, 'detached-1');
      expect(split.detachedEvent.rrule, isNull);
      expect(split.detachedEvent.exdates, isEmpty);

      final remaining = engine.expand(
        split.updatedSeries,
        DateTime.utc(2026, 12, 1),
        DateTime.utc(2026, 12, 10),
      );
      expect(remaining.map((o) => o.dateIso).toList(), <String>[
        '2026-12-01',
        '2026-12-02',
        '2026-12-04',
        '2026-12-05',
      ]);
    });

    test('splitThisAndFollowing truncates parent with UNTIL and adjusts remaining COUNT', () {
      final series = makeEvent(
        id: 'series-2',
        startAt: DateTime.utc(2026, 12, 1, 9, 0),
        rrule: 'FREQ=DAILY;COUNT=5',
      );
      final split = engine.splitThisAndFollowing(
        series: series,
        splitOccurrenceStart: DateTime.utc(2026, 12, 3, 9, 0),
        modifiedFromHere: series.copyWith(
          title: 'New Time Series',
          startAt: DateTime.utc(2026, 12, 3, 14, 0),
          endAt: DateTime.utc(2026, 12, 3, 15, 0),
        ),
        newSeriesId: 'series-2-tail',
      );

      expect(split.updatedParentSeries, isNotNull);
      final parentOccs = engine.expand(
        split.updatedParentSeries!,
        DateTime.utc(2026, 12, 1),
        DateTime.utc(2026, 12, 10),
      );
      expect(parentOccs.map((o) => o.dateIso).toList(), <String>[
        '2026-12-01',
        '2026-12-02',
      ]);

      expect(split.newSeries.id, 'series-2-tail');
      final tailOccs = engine.expand(
        split.newSeries,
        DateTime.utc(2026, 12, 1),
        DateTime.utc(2026, 12, 10),
      );
      expect(tailOccs.map((o) => o.dateIso).toList(), <String>[
        '2026-12-03',
        '2026-12-04',
        '2026-12-05',
      ]);
      expect(tailOccs.first.startAt, DateTime.utc(2026, 12, 3, 14, 0));
    });

    test('splitThisAndFollowing at first occurrence returns null parent and reuses id', () {
      final series = makeEvent(
        id: 'series-3',
        startAt: DateTime.utc(2026, 12, 1, 9, 0),
        rrule: 'FREQ=WEEKLY',
      );
      final split = engine.splitThisAndFollowing(
        series: series,
        splitOccurrenceStart: DateTime.utc(2026, 12, 1, 9, 0),
        modifiedFromHere: series.copyWith(title: 'Updated Entire Series'),
        newSeriesId: 'unused-id',
      );

      expect(split.updatedParentSeries, isNull);
      expect(split.newSeries.id, 'series-3');
    });
  });
}
