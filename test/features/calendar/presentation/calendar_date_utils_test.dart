// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_state.dart';
import 'package:ok_agenda/l10n/app_localizations_en.dart';
import 'package:ok_agenda/l10n/app_localizations_fr.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr');
    await initializeDateFormatting('en');
  });

  group('CalendarDateUtils', () {
    test('computes ISO week number accurately (Dec 18, 2026 == week 51)', () {
      expect(CalendarDateUtils.isoWeekNumber(DateTime(2026, 12, 18)), 51);
      expect(CalendarDateUtils.isoWeekNumber(DateTime(2026, 1, 1)), 1);
      expect(CalendarDateUtils.isoWeekNumber(DateTime(2026, 12, 31)), 53);
    });

    test('monthGridDays always returns 42 days respecting firstDayOfWeek', () {
      final monGrid = CalendarDateUtils.monthGridDays(
        2026,
        12,
        DateTime.monday,
      );
      expect(monGrid, hasLength(42));
      expect(monGrid.first, DateTime(2026, 11, 30));
      expect(monGrid.first.weekday, DateTime.monday);

      final sunGrid = CalendarDateUtils.monthGridDays(
        2026,
        12,
        DateTime.sunday,
      );
      expect(sunGrid, hasLength(42));
      expect(sunGrid.first, DateTime(2026, 11, 29));
      expect(sunGrid.first.weekday, DateTime.sunday);
    });

    test(
      'itemOccursOnDay treats exclusive midnight end on all-day items properly',
      () {
        final holiday = HolidayCalendarItem(
          id: 'FR:ALL:2026-12-25:noel',
          title: 'Noël',
          startAt: DateTime.utc(2026, 12, 25),
          endAt: DateTime.utc(2026, 12, 26),
          countryCode: 'FR',
        );
        expect(
          CalendarDateUtils.itemOccursOnDay(holiday, DateTime(2026, 12, 25)),
          isTrue,
        );
        expect(
          CalendarDateUtils.itemOccursOnDay(holiday, DateTime(2026, 12, 26)),
          isFalse,
        );
      },
    );

    test(
      'layoutTimedBlocks splits overlapping events into side-by-side columns',
      () {
        final day = DateTime(2026, 12, 18);
        final eventA = EventCalendarItem(
          id: 'a',
          event: CalendarEvent(
            id: 'a',
            calendarId: 'local-default',
            title: 'Standup',
            startAt: DateTime(2026, 12, 18, 9, 0),
            endAt: DateTime(2026, 12, 18, 10, 0),
            updatedAt: day,
          ),
          startAt: DateTime(2026, 12, 18, 9, 0),
          endAt: DateTime(2026, 12, 18, 10, 0),
          colorHex: 0xFF2F7CF6,
        );
        final eventB = EventCalendarItem(
          id: 'b',
          event: CalendarEvent(
            id: 'b',
            calendarId: 'local-default',
            title: 'Design sync',
            startAt: DateTime(2026, 12, 18, 9, 30),
            endAt: DateTime(2026, 12, 18, 10, 30),
            updatedAt: day,
          ),
          startAt: DateTime(2026, 12, 18, 9, 30),
          endAt: DateTime(2026, 12, 18, 10, 30),
          colorHex: 0xFFF2542D,
        );
        final eventC = EventCalendarItem(
          id: 'c',
          event: CalendarEvent(
            id: 'c',
            calendarId: 'local-default',
            title: 'Lunch',
            startAt: DateTime(2026, 12, 18, 12, 0),
            endAt: DateTime(2026, 12, 18, 13, 0),
            updatedAt: day,
          ),
          startAt: DateTime(2026, 12, 18, 12, 0),
          endAt: DateTime(2026, 12, 18, 13, 0),
          colorHex: 0xFF2EAD6B,
        );

        final blocks = CalendarDateUtils.layoutTimedBlocks(<CalendarItem>[
          eventA,
          eventB,
          eventC,
        ], day);
        expect(blocks, hasLength(3));
        expect(blocks[0].columnCount, 2);
        expect(blocks[1].columnCount, 2);
        expect(blocks[0].columnIndex, isNot(blocks[1].columnIndex));
        expect(blocks[2].columnCount, 1);
        expect(blocks[2].columnIndex, 0);
      },
    );

    test('humanizeRrule formats standard frequencies in FR and EN', () {
      final fr = AppLocalizationsFr();
      final en = AppLocalizationsEn();
      expect(
        CalendarDateUtils.humanizeRrule('FREQ=YEARLY;INTERVAL=1', fr),
        'Tous les ans',
      );
      expect(
        CalendarDateUtils.humanizeRrule('FREQ=WEEKLY;INTERVAL=2', fr),
        'Toutes les 2 semaines',
      );
      expect(
        CalendarDateUtils.humanizeRrule('FREQ=YEARLY;INTERVAL=1', en),
        'Every year',
      );
      expect(CalendarDateUtils.humanizeRrule('INVALID', fr), isNull);
    });

    test('formatPeriodTitle formats year in Year view and short month+year otherwise', () {
      final dec2026 = DateTime(2026, 12, 1);
      expect(
        CalendarDateUtils.formatPeriodTitle(
          dec2026,
          CalendarViewMode.year,
          const Locale('fr'),
        ),
        '2026',
      );
      expect(
        CalendarDateUtils.formatPeriodTitle(
          dec2026,
          CalendarViewMode.month,
          const Locale('en'),
        ),
        'Dec 2026',
      );
    });
  });
}
