// SPDX-License-Identifier: EUPL-1.2

import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_state.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';

/// Positioned layout slot for an overlapping timed [CalendarItem] in Week/Day views.
@immutable
final class PositionedTimedBlock {
  const PositionedTimedBlock({
    required this.item,
    required this.startMinutes,
    required this.endMinutes,
    required this.columnIndex,
    required this.columnCount,
  });

  final CalendarItem item;

  /// Minutes from midnight (`0..1440`).
  final int startMinutes;

  /// End minutes from midnight (`startMinutes + 15 .. 1440`).
  final int endMinutes;

  /// Zero-based horizontal column index inside the overlapping cluster.
  final int columnIndex;

  /// Total columns inside the overlapping cluster (`>= 1`).
  final int columnCount;
}

/// Pure date, formatting, and overlap-layout helpers for the Calendar views.
abstract final class CalendarDateUtils {
  /// Virtual PageView center index for years/months/weeks pagination.
  static const int virtualPageOrigin = 5000;

  /// Strips the time portion and returns a local midnight [DateTime].
  static DateTime stripTime(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Whether [a] and [b] fall on the same calendar date (year, month, day).
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Whether [a] and [b] belong to the same month and year.
  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  /// Returns the ISO-8601 week number (`1..53`) for [date].
  static int isoWeekNumber(DateTime date) {
    final normalized = DateTime.utc(date.year, date.month, date.day);
    // Thursday in the same ISO week determines the ISO week-year.
    final thursday = normalized.add(Duration(days: 4 - normalized.weekday));
    final firstJan = DateTime.utc(thursday.year, 1, 1);
    final dayOfYear = thursday.difference(firstJan).inDays + 1;
    return ((dayOfYear - 1) ~/ 7) + 1;
  }

  /// Returns the 7 ordered ISO weekday integers (`1=Mon .. 7=Sun`) starting from [firstDayOfWeek].
  static List<int> orderedWeekdays(int firstDayOfWeek) {
    final normalized =
        (firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday)
        ? firstDayOfWeek
        : DateTime.monday;
    return List<int>.generate(7, (index) => ((normalized - 1 + index) % 7) + 1);
  }

  /// Returns the first day of the week containing [date], respecting [firstDayOfWeek].
  static DateTime startOfWeek(DateTime date, int firstDayOfWeek) {
    final day = stripTime(date);
    final normalizedFirst =
        (firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday)
        ? firstDayOfWeek
        : DateTime.monday;
    final diff = (day.weekday - normalizedFirst + 7) % 7;
    return DateTime(day.year, day.month, day.day - diff);
  }

  /// Returns the 7 consecutive calendar days of the week containing [anchor].
  static List<DateTime> weekDays(DateTime anchor, int firstDayOfWeek) {
    final start = startOfWeek(anchor, firstDayOfWeek);
    return List<DateTime>.generate(
      7,
      (index) => DateTime(start.year, start.month, start.day + index),
    );
  }

  /// Returns the 42 consecutive days (6 weeks) displayed in a Month view grid.
  static List<DateTime> monthGridDays(int year, int month, int firstDayOfWeek) {
    final firstOfMonth = DateTime(year, month, 1);
    final gridStart = startOfWeek(firstOfMonth, firstDayOfWeek);
    return List<DateTime>.generate(
      42,
      (index) =>
          DateTime(gridStart.year, gridStart.month, gridStart.day + index),
    );
  }

  /// Returns the first day of [date] shifted by [deltaMonths].
  static DateTime addMonths(DateTime date, int deltaMonths) {
    return DateTime(date.year, date.month + deltaMonths, 1);
  }

  /// Returns [date] shifted by [deltaMonths], clamping the day to the target month's end.
  static DateTime addMonthsClamped(DateTime date, int deltaMonths) {
    final targetFirst = DateTime(date.year, date.month + deltaMonths, 1);
    final lastDay = DateTime(targetFirst.year, targetFirst.month + 1, 0).day;
    final clampedDay = math.min(date.day, lastDay);
    return DateTime(targetFirst.year, targetFirst.month, clampedDay);
  }

  /// Converts a month to an integer page offset relative to [anchorMonth].
  static int monthPageFor(DateTime targetMonth, DateTime anchorMonth) {
    final diff =
        (targetMonth.year - anchorMonth.year) * 12 +
        (targetMonth.month - anchorMonth.month);
    return virtualPageOrigin + diff;
  }

  /// Converts a PageView page index back to a `(year, month, 1)` date.
  static DateTime monthFromPage(int page, DateTime anchorMonth) {
    final diff = page - virtualPageOrigin;
    return DateTime(anchorMonth.year, anchorMonth.month + diff, 1);
  }

  /// Converts a week anchor date to a PageView page index relative to [anchorWeekStart].
  static int weekPageFor(
    DateTime targetDate,
    DateTime anchorWeekStart,
    int firstDayOfWeek,
  ) {
    final targetWeekStart = startOfWeek(targetDate, firstDayOfWeek);
    final diffDays =
        DateTime.utc(
              targetWeekStart.year,
              targetWeekStart.month,
              targetWeekStart.day,
            )
            .difference(
              DateTime.utc(
                anchorWeekStart.year,
                anchorWeekStart.month,
                anchorWeekStart.day,
              ),
            )
            .inDays;
    return virtualPageOrigin + (diffDays ~/ 7);
  }

  /// Converts a PageView page index back to the first day of that week.
  static DateTime weekStartFromPage(int page, DateTime anchorWeekStart) {
    final diffWeeks = page - virtualPageOrigin;
    return DateTime(
      anchorWeekStart.year,
      anchorWeekStart.month,
      anchorWeekStart.day + diffWeeks * 7,
    );
  }

  /// Projects a [CalendarItem]'s start timestamp into local display wall-clock time.
  ///
  /// All-day items keep their floating calendar date `(year, month, day)`.
  static DateTime displayStart(
    CalendarItem item, {
    AppSettings? settings,
    TimezoneService? timezoneService,
    String? deviceTimezoneId,
  }) {
    if (item.isAllDay) {
      final utc = item.startAt.toUtc();
      return DateTime(utc.year, utc.month, utc.day);
    }
    if (settings != null &&
        settings.lockTimezone &&
        settings.lockedTimezoneId != null &&
        timezoneService != null) {
      final tzTime = timezoneService.toDisplayTime(
        item.startAt,
        lockTimezone: true,
        lockedTimezoneId: settings.lockedTimezoneId,
        deviceTimezoneId: deviceTimezoneId ?? 'UTC',
      );
      return DateTime(
        tzTime.year,
        tzTime.month,
        tzTime.day,
        tzTime.hour,
        tzTime.minute,
        tzTime.second,
      );
    }
    return item.startAt.toLocal();
  }

  /// Projects a [CalendarItem]'s end timestamp into local display wall-clock time.
  static DateTime displayEnd(
    CalendarItem item, {
    AppSettings? settings,
    TimezoneService? timezoneService,
    String? deviceTimezoneId,
  }) {
    if (item.isAllDay) {
      final utc = item.endAt.toUtc();
      return DateTime(utc.year, utc.month, utc.day, utc.hour, utc.minute);
    }
    if (settings != null &&
        settings.lockTimezone &&
        settings.lockedTimezoneId != null &&
        timezoneService != null) {
      final tzTime = timezoneService.toDisplayTime(
        item.endAt,
        lockTimezone: true,
        lockedTimezoneId: settings.lockedTimezoneId,
        deviceTimezoneId: deviceTimezoneId ?? 'UTC',
      );
      return DateTime(
        tzTime.year,
        tzTime.month,
        tzTime.day,
        tzTime.hour,
        tzTime.minute,
        tzTime.second,
      );
    }
    return item.endAt.toLocal();
  }

  /// Inclusive first and last calendar days covered by [item].
  static (DateTime startDay, DateTime endDay) coveredDaySpan(
    CalendarItem item, {
    AppSettings? settings,
    TimezoneService? timezoneService,
    String? deviceTimezoneId,
  }) {
    final start = displayStart(
      item,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );
    final end = displayEnd(
      item,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );
    final startDay = stripTime(start);
    var endDay = stripTime(end);
    if (end.hour == 0 &&
        end.minute == 0 &&
        end.second == 0 &&
        endDay.isAfter(startDay)) {
      endDay = DateTime(endDay.year, endDay.month, endDay.day - 1);
    }
    if (endDay.isBefore(startDay)) {
      endDay = startDay;
    }
    return (startDay, endDay);
  }

  /// Whether [item] should be shown on local calendar day [day].
  static bool itemOccursOnDay(
    CalendarItem item,
    DateTime day, {
    AppSettings? settings,
    TimezoneService? timezoneService,
    String? deviceTimezoneId,
  }) {
    final target = stripTime(day);
    final (startDay, endDay) = coveredDaySpan(
      item,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );
    return !target.isBefore(startDay) && !target.isAfter(endDay);
  }

  /// Computes side-by-side column slots for overlapping timed items on [day].
  static List<PositionedTimedBlock> layoutTimedBlocks(
    List<CalendarItem> timedItems,
    DateTime day, {
    AppSettings? settings,
    TimezoneService? timezoneService,
    String? deviceTimezoneId,
    int minDurationMinutes = 30,
  }) {
    if (timedItems.isEmpty) {
      return const <PositionedTimedBlock>[];
    }
    final dayStart = stripTime(day);
    final dayEnd = DateTime(day.year, day.month, day.day + 1);

    final normalized = <({CalendarItem item, int startMin, int endMin})>[];
    for (final item in timedItems) {
      if (item.isAllDay) {
        continue;
      }
      final rawStart = displayStart(
        item,
        settings: settings,
        timezoneService: timezoneService,
        deviceTimezoneId: deviceTimezoneId,
      );
      final rawEnd = displayEnd(
        item,
        settings: settings,
        timezoneService: timezoneService,
        deviceTimezoneId: deviceTimezoneId,
      );
      final clampedStart = rawStart.isBefore(dayStart) ? dayStart : rawStart;
      final clampedEnd = rawEnd.isAfter(dayEnd) ? dayEnd : rawEnd;
      final startMin = clampedStart
          .difference(dayStart)
          .inMinutes
          .clamp(0, 1439);
      final rawEndMin = clampedEnd.difference(dayStart).inMinutes;
      final endMin = math
          .max(startMin + minDurationMinutes, rawEndMin.clamp(0, 1440))
          .clamp(minDurationMinutes, 1440);
      normalized.add((item: item, startMin: startMin, endMin: endMin));
    }

    normalized.sort((a, b) {
      final startCmp = a.startMin.compareTo(b.startMin);
      if (startCmp != 0) {
        return startCmp;
      }
      return b.endMin.compareTo(a.endMin);
    });

    // Partition into connected overlapping clusters.
    final result = <PositionedTimedBlock>[];
    var cluster = <({CalendarItem item, int startMin, int endMin})>[];
    var clusterMaxEnd = -1;

    void flushCluster() {
      if (cluster.isEmpty) {
        return;
      }
      final columnEnds = <int>[];
      final assignments = <int>[];
      for (final entry in cluster) {
        var assignedCol = -1;
        for (var c = 0; c < columnEnds.length; c++) {
          if (columnEnds[c] <= entry.startMin) {
            assignedCol = c;
            columnEnds[c] = entry.endMin;
            break;
          }
        }
        if (assignedCol < 0) {
          assignedCol = columnEnds.length;
          columnEnds.add(entry.endMin);
        }
        assignments.add(assignedCol);
      }
      final totalCols = math.max(1, columnEnds.length);
      for (var i = 0; i < cluster.length; i++) {
        final entry = cluster[i];
        result.add(
          PositionedTimedBlock(
            item: entry.item,
            startMinutes: entry.startMin,
            endMinutes: entry.endMin,
            columnIndex: assignments[i],
            columnCount: totalCols,
          ),
        );
      }
      cluster = <({CalendarItem item, int startMin, int endMin})>[];
      clusterMaxEnd = -1;
    }

    for (final entry in normalized) {
      if (cluster.isNotEmpty && entry.startMin >= clusterMaxEnd) {
        flushCluster();
      }
      cluster.add(entry);
      if (entry.endMin > clusterMaxEnd) {
        clusterMaxEnd = entry.endMin;
      }
    }
    flushCluster();
    return result;
  }

  /// Capitalizes the first character of [text].
  static String capitalize(String text) {
    if (text.isEmpty) {
      return text;
    }
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Formats the AppBar period title (`Déc. 2026` / `Dec 2026` or `2026` in Year view).
  static String formatPeriodTitle(
    DateTime focusedDate,
    CalendarViewMode viewMode,
    Locale locale,
  ) {
    if (viewMode == CalendarViewMode.year) {
      return '${focusedDate.year}';
    }
    final tag = locale.toLanguageTag();
    final formatted = DateFormat.yMMM(tag).format(focusedDate);
    return capitalize(formatted);
  }

  /// Formats a full month name (`Janvier`, `December`), capitalized.
  static String formatMonthName(int year, int month, Locale locale) {
    final tag = locale.toLanguageTag();
    return capitalize(DateFormat.MMMM(tag).format(DateTime(year, month, 1)));
  }

  /// Formats a short month name (`Janv.`, `Dec`), capitalized.
  static String formatShortMonthName(int year, int month, Locale locale) {
    final tag = locale.toLanguageTag();
    return capitalize(DateFormat.MMM(tag).format(DateTime(year, month, 1)));
  }

  /// Formats an uppercase short weekday header (`LUN.`, `MAR.`, `SAM.`, `DIM.`).
  static String formatWeekdayShort(int isoWeekday, Locale locale) {
    // 2026-12-14 is a Monday (isoWeekday == 1).
    final sample = DateTime(2026, 12, 14 + (isoWeekday - 1));
    final tag = locale.toLanguageTag();
    return DateFormat.E(tag).format(sample).toUpperCase();
  }

  /// Formats a single uppercase letter for mini-month headers (`L M M J V S D`).
  static String formatWeekdaySingleLetter(int isoWeekday, Locale locale) {
    final sample = DateTime(2026, 12, 14 + (isoWeekday - 1));
    final tag = locale.toLanguageTag();
    final short = DateFormat.E(tag).format(sample);
    return short.isEmpty ? '' : short[0].toUpperCase();
  }

  /// Formats a contextual day header (`Aujourd'hui`, `Demain`, `Hier`, or `Vendredi 18 décembre`).
  static String formatContextualDayHeader(
    DateTime day,
    DateTime today,
    Locale locale,
    AppLocalizations l10n,
  ) {
    final target = stripTime(day);
    final baseToday = stripTime(today);
    final diff = DateTime.utc(target.year, target.month, target.day)
        .difference(
          DateTime.utc(baseToday.year, baseToday.month, baseToday.day),
        )
        .inDays;
    if (diff == 0) {
      return l10n.today;
    }
    if (diff == 1) {
      return l10n.tomorrow;
    }
    if (diff == -1) {
      return l10n.yesterday;
    }
    final tag = locale.toLanguageTag();
    final pattern = target.year == baseToday.year
        ? 'EEEE d MMMM'
        : 'EEEE d MMMM y';
    return capitalize(DateFormat(pattern, tag).format(target));
  }

  /// Formats an uppercase section header for the Agenda view (`VENDREDI 3 JUILLET`, `SAMEDI 3 JUILLET 2027`).
  static String formatAgendaGroupHeader(
    DateTime day,
    DateTime today,
    Locale locale,
  ) {
    final tag = locale.toLanguageTag();
    final pattern = day.year == today.year ? 'EEEE d MMMM' : 'EEEE d MMMM y';
    return DateFormat(pattern, tag).format(day).toUpperCase();
  }

  /// Formats a full localized date (`17 décembre 2028` / `December 17, 2028`).
  static String formatLongDate(DateTime date, Locale locale) {
    final tag = locale.toLanguageTag();
    return DateFormat.yMMMMd(tag).format(date);
  }

  /// Formats a 24h clock timestamp (`08:26`).
  static String formatTime(DateTime dateTime) {
    final hh = dateTime.hour.toString().padLeft(2, '0');
    final mm = dateTime.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Formats a time range (`08:30 - 09:30`).
  static String formatTimeRange(DateTime start, DateTime end) =>
      '${formatTime(start)} - ${formatTime(end)}';

  /// Converts an RFC 5545 RRULE string into a localized human-readable label.
  static String? humanizeRrule(String? rrule, AppLocalizations l10n) {
    final spec = RruleSpec.tryParse(rrule);
    if (spec == null) {
      return null;
    }
    final interval = spec.interval;
    return switch (spec.frequency) {
      RruleFrequency.daily =>
        interval <= 1
            ? l10n.recurrenceDaily
            : l10n.recurrenceEveryNDays(interval),
      RruleFrequency.weekly =>
        interval <= 1
            ? l10n.recurrenceWeekly
            : l10n.recurrenceEveryNWeeks(interval),
      RruleFrequency.monthly =>
        interval <= 1
            ? l10n.recurrenceMonthly
            : l10n.recurrenceEveryNMonths(interval),
      RruleFrequency.yearly =>
        interval <= 1
            ? l10n.recurrenceYearly
            : l10n.recurrenceEveryNYears(interval),
    };
  }
}
