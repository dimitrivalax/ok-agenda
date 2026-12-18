// SPDX-License-Identifier: EUPL-1.2

import 'dart:math' as math;

import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:timezone/timezone.dart' as tz;

/// Supported RFC 5545 recurrence frequencies (`ADR-0006`).
enum RruleFrequency {
  daily('DAILY'),
  weekly('WEEKLY'),
  monthly('MONTHLY'),
  yearly('YEARLY');

  const RruleFrequency(this.rruleValue);

  final String rruleValue;

  static RruleFrequency? tryParse(String? value) {
    return switch (value?.trim().toUpperCase()) {
      'DAILY' => RruleFrequency.daily,
      'WEEKLY' => RruleFrequency.weekly,
      'MONTHLY' => RruleFrequency.monthly,
      'YEARLY' => RruleFrequency.yearly,
      _ => null,
    };
  }
}

/// RFC 5545 `BYDAY` item (e.g. `MO`, `2MO`, `-1FR`).
final class RruleByDay {
  const RruleByDay(this.weekday, {this.position})
    : assert(weekday >= DateTime.monday && weekday <= DateTime.sunday),
      assert(position == null || position != 0);

  /// ISO weekday (`1` = Monday .. `7` = Sunday).
  final int weekday;

  /// Optional ordinal position within a month/year (`1` = first, `-1` = last).
  final int? position;

  static final RegExp _pattern = RegExp(r'^([+-]?\d+)?([A-Z]{2})$');

  static String weekdayToToken(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'MO',
      DateTime.tuesday => 'TU',
      DateTime.wednesday => 'WE',
      DateTime.thursday => 'TH',
      DateTime.friday => 'FR',
      DateTime.saturday => 'SA',
      DateTime.sunday => 'SU',
      _ => 'MO',
    };
  }

  static int? tokenToWeekday(String token) {
    return switch (token.trim().toUpperCase()) {
      'MO' => DateTime.monday,
      'TU' => DateTime.tuesday,
      'WE' => DateTime.wednesday,
      'TH' => DateTime.thursday,
      'FR' => DateTime.friday,
      'SA' => DateTime.saturday,
      'SU' => DateTime.sunday,
      _ => null,
    };
  }

  static RruleByDay? tryParse(String raw) {
    final trimmed = raw.trim().toUpperCase();
    final match = _pattern.firstMatch(trimmed);
    if (match == null) {
      return null;
    }
    final posStr = match.group(1);
    final dayToken = match.group(2)!;
    final weekday = tokenToWeekday(dayToken);
    if (weekday == null) {
      return null;
    }
    int? position;
    if (posStr != null && posStr.isNotEmpty) {
      position = int.tryParse(posStr);
      if (position == null || position == 0 || position.abs() > 53) {
        return null;
      }
    }
    return RruleByDay(weekday, position: position);
  }

  String toRruleToken() {
    final token = weekdayToToken(weekday);
    return position != null ? '$position$token' : token;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RruleByDay &&
            other.weekday == weekday &&
            other.position == position;
  }

  @override
  int get hashCode => Object.hash(weekday, position);

  @override
  String toString() => toRruleToken();
}

/// Parsed representation of an RFC 5545 recurrence rule (`RRULE`).
final class RruleSpec {
  const RruleSpec({
    required this.frequency,
    this.interval = 1,
    this.byDay = const <RruleByDay>[],
    this.byMonthDay = const <int>[],
    this.byMonth = const <int>[],
    this.count,
    this.until,
    this.weekStart = DateTime.monday,
  });

  final RruleFrequency frequency;
  final int interval;
  final List<RruleByDay> byDay;
  final List<int> byMonthDay;
  final List<int> byMonth;
  final int? count;
  final DateTime? until;
  final int weekStart;

  /// Defensively parses an RFC 5545 RRULE string (with or without `RRULE:` prefix).
  ///
  /// Returns `null` when [raw] is null, blank, malformed, or uses an unsupported frequency.
  static RruleSpec? tryParse(String? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final body = trimmed.toUpperCase().startsWith('RRULE:')
        ? trimmed.substring(6).trim()
        : trimmed;

    final params = <String, String>{};
    for (final segment in body.split(';')) {
      final eq = segment.indexOf('=');
      if (eq <= 0 || eq == segment.length - 1) {
        continue;
      }
      final key = segment.substring(0, eq).trim().toUpperCase();
      final value = segment.substring(eq + 1).trim();
      if (key.isNotEmpty && value.isNotEmpty) {
        params[key] = value;
      }
    }

    final frequency = RruleFrequency.tryParse(params['FREQ']);
    if (frequency == null) {
      return null;
    }

    var interval = 1;
    final rawInterval = params['INTERVAL'];
    if (rawInterval != null) {
      final parsed = int.tryParse(rawInterval);
      if (parsed != null && parsed >= 1) {
        interval = parsed;
      }
    }

    final byDay = <RruleByDay>[];
    final rawByDay = params['BYDAY'];
    if (rawByDay != null) {
      for (final token in rawByDay.split(',')) {
        final parsed = RruleByDay.tryParse(token);
        if (parsed != null) {
          byDay.add(parsed);
        }
      }
    }

    final byMonthDay = <int>[];
    final rawByMonthDay = params['BYMONTHDAY'];
    if (rawByMonthDay != null) {
      for (final token in rawByMonthDay.split(',')) {
        final parsed = int.tryParse(token.trim());
        if (parsed != null && parsed != 0 && parsed >= -31 && parsed <= 31) {
          byMonthDay.add(parsed);
        }
      }
    }

    final byMonth = <int>[];
    final rawByMonth = params['BYMONTH'];
    if (rawByMonth != null) {
      for (final token in rawByMonth.split(',')) {
        final parsed = int.tryParse(token.trim());
        if (parsed != null && parsed >= 1 && parsed <= 12) {
          byMonth.add(parsed);
        }
      }
    }

    int? count;
    final rawCount = params['COUNT'];
    if (rawCount != null) {
      final parsed = int.tryParse(rawCount);
      if (parsed != null && parsed >= 1) {
        count = parsed;
      }
    }

    DateTime? until;
    final rawUntil = params['UNTIL'];
    if (rawUntil != null) {
      until = _parseRruleUntil(rawUntil);
    }

    final weekStart =
        RruleByDay.tokenToWeekday(params['WKST'] ?? '') ?? DateTime.monday;

    return RruleSpec(
      frequency: frequency,
      interval: interval,
      byDay: List<RruleByDay>.unmodifiable(byDay),
      byMonthDay: List<int>.unmodifiable(byMonthDay),
      byMonth: List<int>.unmodifiable(byMonth),
      count: count,
      until: until,
      weekStart: weekStart,
    );
  }

  /// Serializes this rule back to an RFC 5545 RRULE string (without `RRULE:` prefix).
  String toRruleString() {
    final parts = <String>['FREQ=${frequency.rruleValue}'];
    if (interval > 1) {
      parts.add('INTERVAL=$interval');
    }
    if (byMonth.isNotEmpty) {
      parts.add('BYMONTH=${byMonth.join(',')}');
    }
    if (byMonthDay.isNotEmpty) {
      parts.add('BYMONTHDAY=${byMonthDay.join(',')}');
    }
    if (byDay.isNotEmpty) {
      parts.add('BYDAY=${byDay.map((d) => d.toRruleToken()).join(',')}');
    }
    if (count != null) {
      parts.add('COUNT=$count');
    } else if (until != null) {
      parts.add('UNTIL=${formatRruleUntil(until!)}');
    }
    if (weekStart != DateTime.monday) {
      parts.add('WKST=${RruleByDay.weekdayToToken(weekStart)}');
    }
    return parts.join(';');
  }

  RruleSpec copyWith({
    RruleFrequency? frequency,
    int? interval,
    List<RruleByDay>? byDay,
    List<int>? byMonthDay,
    List<int>? byMonth,
    int? count,
    bool clearCount = false,
    DateTime? until,
    bool clearUntil = false,
    int? weekStart,
  }) {
    return RruleSpec(
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      byDay: byDay ?? this.byDay,
      byMonthDay: byMonthDay ?? this.byMonthDay,
      byMonth: byMonth ?? this.byMonth,
      count: clearCount ? null : (count ?? this.count),
      until: clearUntil ? null : (until ?? this.until),
      weekStart: weekStart ?? this.weekStart,
    );
  }

  /// Formats [dt] into RFC 5545 UTC timestamp `YYYYMMDDTHHMMSSZ`.
  static String formatRruleUntil(DateTime dt) {
    final utc = dt.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    final hh = utc.hour.toString().padLeft(2, '0');
    final mm = utc.minute.toString().padLeft(2, '0');
    final ss = utc.second.toString().padLeft(2, '0');
    return '$y$m${d}T$hh$mm${ss}Z';
  }

  static DateTime? _parseRruleUntil(String raw) {
    final clean = raw.trim().toUpperCase();
    // Format: YYYYMMDDTHHMMSSZ or YYYYMMDDTHHMMSS
    final dateTimeMatch = RegExp(
      r'^(\d{4})(\d{2})(\d{2})T(\d{2})(\d{2})(\d{2})(Z?)$',
    ).firstMatch(clean);
    if (dateTimeMatch != null) {
      final year = int.parse(dateTimeMatch.group(1)!);
      final month = int.parse(dateTimeMatch.group(2)!);
      final day = int.parse(dateTimeMatch.group(3)!);
      final hour = int.parse(dateTimeMatch.group(4)!);
      final minute = int.parse(dateTimeMatch.group(5)!);
      final second = int.parse(dateTimeMatch.group(6)!);
      return DateTime.utc(year, month, day, hour, minute, second);
    }

    // Format: YYYYMMDD (date-only: inclusive through end of day UTC)
    final dateOnlyMatch = RegExp(r'^(\d{4})(\d{2})(\d{2})$').firstMatch(clean);
    if (dateOnlyMatch != null) {
      final year = int.parse(dateOnlyMatch.group(1)!);
      final month = int.parse(dateOnlyMatch.group(2)!);
      final day = int.parse(dateOnlyMatch.group(3)!);
      return DateTime.utc(year, month, day, 23, 59, 59, 999);
    }
    return null;
  }
}

/// Concrete occurrence produced by [RruleEngine.expand].
final class EventOccurrence {
  const EventOccurrence({
    required this.startAt,
    required this.endAt,
    required this.dateIso,
  });

  /// Occurrence start in UTC.
  final DateTime startAt;

  /// Occurrence end in UTC.
  final DateTime endAt;

  /// Occurrence calendar date in `YYYY-MM-DD` format (used for `exdates` matching).
  final String dateIso;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EventOccurrence &&
            other.startAt == startAt &&
            other.endAt == endAt &&
            other.dateIso == dateIso;
  }

  @override
  int get hashCode => Object.hash(startAt, endAt, dateIso);

  @override
  String toString() =>
      'EventOccurrence(startAt: $startAt, endAt: $endAt, dateIso: $dateIso)';
}

/// Result of splitting a single occurrence off a recurring series.
final class SingleOccurrenceSplit {
  const SingleOccurrenceSplit({
    required this.updatedSeries,
    required this.detachedEvent,
  });

  /// Original series with the target date appended to `exdates`.
  final CalendarEvent updatedSeries;

  /// Standalone non-recurring event carrying the modified values.
  final CalendarEvent detachedEvent;
}

/// Result of splitting a recurring series into past and future series
/// (*this event and following*).
final class FollowingSeriesSplit {
  const FollowingSeriesSplit({
    required this.updatedParentSeries,
    required this.newSeries,
  });

  /// Truncated parent series with `UNTIL` set before the split occurrence,
  /// or `null` when the split starts at (or before) the series' first occurrence.
  final CalendarEvent? updatedParentSeries;

  /// New recurring series starting from the split occurrence onward.
  final CalendarEvent newSeries;
}

/// Pure Dart RFC 5545 recurrence expansion and series-splitting engine (`ADR-0006`).
final class RruleEngine {
  RruleEngine({TimezoneService? timezoneService})
    : _timezoneService = timezoneService ?? TimezoneService();

  static const int _maxGeneratedIterations = 20000;

  final TimezoneService _timezoneService;

  /// Dynamically expands [event] within `[rangeStart, rangeEnd]` without materializing
  /// unbounded occurrences.
  ///
  /// Malformed or unsupported RRULE strings gracefully fall back to the single
  /// base occurrence so external native calendar data can never crash the UI.
  List<EventOccurrence> expand(
    CalendarEvent event,
    DateTime rangeStart,
    DateTime rangeEnd,
  ) {
    final rangeStartUtc = rangeStart.toUtc();
    final rangeEndUtc = rangeEnd.toUtc();
    if (rangeEndUtc.isBefore(rangeStartUtc)) {
      return const <EventOccurrence>[];
    }

    final exdates = event.exdates.map((d) => d.trim()).toSet();
    final location = event.isAllDay
        ? tz.UTC
        : _timezoneService.resolveLocation(event.timezoneId);

    final startLocal = event.isAllDay
        ? tz.TZDateTime.utc(
            event.startAt.toUtc().year,
            event.startAt.toUtc().month,
            event.startAt.toUtc().day,
          )
        : tz.TZDateTime.from(event.startAt.toUtc(), location);

    final duration = event.duration;
    final spec = RruleSpec.tryParse(event.rrule);

    // Non-recurring event or graceful fallback for unparseable/unsupported RRULE.
    if (spec == null) {
      final occStart = event.startAt.toUtc();
      final occEnd = occStart.add(duration);
      final dateIso = formatIsoDate(
        startLocal.year,
        startLocal.month,
        startLocal.day,
      );
      if (exdates.contains(dateIso)) {
        return const <EventOccurrence>[];
      }
      if (_overlaps(occStart, occEnd, rangeStartUtc, rangeEndUtc)) {
        return <EventOccurrence>[
          EventOccurrence(startAt: occStart, endAt: occEnd, dateIso: dateIso),
        ];
      }
      return const <EventOccurrence>[];
    }

    if (event.startAt.toUtc().isAfter(rangeEndUtc)) {
      return const <EventOccurrence>[];
    }

    final effectiveEndLimit =
        spec.until != null && spec.until!.isBefore(rangeEndUtc)
        ? spec.until!
        : rangeEndUtc;

    return switch (spec.frequency) {
      RruleFrequency.daily => _expandDaily(
        spec: spec,
        startLocal: startLocal,
        location: location,
        isAllDay: event.isAllDay,
        duration: duration,
        exdates: exdates,
        rangeStartUtc: rangeStartUtc,
        rangeEndUtc: rangeEndUtc,
        effectiveEndLimit: effectiveEndLimit,
      ),
      RruleFrequency.weekly => _expandWeekly(
        spec: spec,
        startLocal: startLocal,
        location: location,
        isAllDay: event.isAllDay,
        duration: duration,
        exdates: exdates,
        rangeStartUtc: rangeStartUtc,
        rangeEndUtc: rangeEndUtc,
        effectiveEndLimit: effectiveEndLimit,
      ),
      RruleFrequency.monthly => _expandMonthly(
        spec: spec,
        startLocal: startLocal,
        location: location,
        isAllDay: event.isAllDay,
        duration: duration,
        exdates: exdates,
        rangeStartUtc: rangeStartUtc,
        rangeEndUtc: rangeEndUtc,
        effectiveEndLimit: effectiveEndLimit,
      ),
      RruleFrequency.yearly => _expandYearly(
        spec: spec,
        startLocal: startLocal,
        location: location,
        isAllDay: event.isAllDay,
        duration: duration,
        exdates: exdates,
        rangeStartUtc: rangeStartUtc,
        rangeEndUtc: rangeEndUtc,
        effectiveEndLimit: effectiveEndLimit,
      ),
    };
  }

  /// Adds [occurrenceStart]'s date to [series.exdates] (delete *this occurrence only*).
  CalendarEvent excludeOccurrence(
    CalendarEvent series,
    DateTime occurrenceStart,
  ) {
    final dateIso = occurrenceDateIso(series, occurrenceStart);
    final updatedExdates = <String>{...series.exdates, dateIso}.toList()
      ..sort();
    return series.copyWith(exdates: updatedExdates);
  }

  /// Splits out a single occurrence from [series] (*edit this occurrence only*):
  /// adds [occurrenceStart] to [series.exdates] and detaches [modifiedOccurrence]
  /// as a non-recurring event with [detachedEventId].
  SingleOccurrenceSplit splitThisOccurrence({
    required CalendarEvent series,
    required DateTime occurrenceStart,
    required CalendarEvent modifiedOccurrence,
    required String detachedEventId,
  }) {
    final updatedSeries = excludeOccurrence(series, occurrenceStart);
    final detachedEvent = modifiedOccurrence.copyWith(
      id: detachedEventId,
      nativeEventId: null,
      rrule: null,
      exdates: const <String>[],
    );
    return SingleOccurrenceSplit(
      updatedSeries: updatedSeries,
      detachedEvent: detachedEvent,
    );
  }

  /// Truncates [series] so it ends strictly before [splitOccurrenceStart]
  /// (delete *this event and following*).
  ///
  /// Returns `null` when [splitOccurrenceStart] is on or before the series' first occurrence.
  CalendarEvent? truncateSeriesBefore(
    CalendarEvent series,
    DateTime splitOccurrenceStart,
  ) {
    final splitUtc = splitOccurrenceStart.toUtc();
    final seriesStartUtc = series.startAt.toUtc();
    if (!splitUtc.isAfter(seriesStartUtc)) {
      return null;
    }

    final parsedSpec = RruleSpec.tryParse(series.rrule);
    if (parsedSpec == null) {
      return null;
    }

    // Bound parent series with UNTIL at 23:59:59 of the previous local calendar
    // day in the event's timezone (or UTC for all-day events).
    final splitDateIso = occurrenceDateIso(series, splitUtc);
    final DateTime previousDayEnd;
    if (series.isAllDay) {
      previousDayEnd = DateTime.utc(
        splitUtc.year,
        splitUtc.month,
        splitUtc.day,
      ).subtract(const Duration(seconds: 1));
    } else {
      final location = _timezoneService.resolveLocation(series.timezoneId);
      final splitLocal = tz.TZDateTime.from(splitUtc, location);
      previousDayEnd = tz.TZDateTime(
        location,
        splitLocal.year,
        splitLocal.month,
        splitLocal.day,
      ).toUtc().subtract(const Duration(seconds: 1));
    }
    final untilUtc = previousDayEnd.isBefore(seriesStartUtc)
        ? splitUtc.subtract(const Duration(seconds: 1))
        : previousDayEnd;

    final boundedSpec = parsedSpec.copyWith(clearCount: true, until: untilUtc);

    final keptExdates =
        series.exdates.where((d) => d.compareTo(splitDateIso) < 0).toList()
          ..sort();

    return series.copyWith(
      rrule: boundedSpec.toRruleString(),
      exdates: keptExdates,
    );
  }

  /// Splits [series] at [splitOccurrenceStart] (*edit this event and following*):
  /// bounds the parent series with `UNTIL` on the day before and starts a new
  /// series from [modifiedFromHere] with [newSeriesId].
  FollowingSeriesSplit splitThisAndFollowing({
    required CalendarEvent series,
    required DateTime splitOccurrenceStart,
    required CalendarEvent modifiedFromHere,
    required String newSeriesId,
  }) {
    final splitUtc = splitOccurrenceStart.toUtc();
    final splitDateIso = occurrenceDateIso(series, splitUtc);
    final updatedParent = truncateSeriesBefore(series, splitUtc);

    // Adjust remaining COUNT if the parent had a COUNT and the caller kept the same rule.
    String? nextRrule = modifiedFromHere.rrule ?? series.rrule;
    final parentSpec = RruleSpec.tryParse(series.rrule);
    final modifiedSpec = RruleSpec.tryParse(nextRrule);
    if (updatedParent != null &&
        parentSpec != null &&
        parentSpec.count != null &&
        modifiedSpec != null &&
        modifiedSpec.count == parentSpec.count) {
      final priorOccurrences = _countOccurrencesBefore(series, splitUtc);
      final remaining = math.max(1, parentSpec.count! - priorOccurrences);
      nextRrule = modifiedSpec
          .copyWith(count: remaining, clearUntil: true)
          .toRruleString();
    }

    final futureExdates =
        series.exdates.where((d) => d.compareTo(splitDateIso) > 0).toList()
          ..sort();

    final newSeries = modifiedFromHere.copyWith(
      id: updatedParent == null ? series.id : newSeriesId,
      nativeEventId: null,
      rrule: nextRrule,
      exdates: futureExdates,
    );

    return FollowingSeriesSplit(
      updatedParentSeries: updatedParent,
      newSeries: newSeries,
    );
  }

  /// Computes the canonical `YYYY-MM-DD` date string for [occurrenceStart] in
  /// [event]'s timezone (or UTC for all-day events).
  String occurrenceDateIso(CalendarEvent event, DateTime occurrenceStart) {
    final utc = occurrenceStart.toUtc();
    if (event.isAllDay) {
      return formatIsoDate(utc.year, utc.month, utc.day);
    }
    final location = _timezoneService.resolveLocation(event.timezoneId);
    final local = tz.TZDateTime.from(utc, location);
    return formatIsoDate(local.year, local.month, local.day);
  }

  /// Formats `(year, month, day)` as ISO-8601 `YYYY-MM-DD`.
  static String formatIsoDate(int year, int month, int day) {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Number of calendar days in [month] of [year] (accounting for leap years).
  static int daysInMonth(int year, int month) {
    return DateTime.utc(year, month + 1, 0).day;
  }

  /// Whether [year] is a Gregorian leap year.
  static bool isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  // ---------------------------------------------------------------------------
  // Private expansion helpers
  // ---------------------------------------------------------------------------

  List<EventOccurrence> _expandDaily({
    required RruleSpec spec,
    required tz.TZDateTime startLocal,
    required tz.Location location,
    required bool isAllDay,
    required Duration duration,
    required Set<String> exdates,
    required DateTime rangeStartUtc,
    required DateTime rangeEndUtc,
    required DateTime effectiveEndLimit,
  }) {
    final results = <EventOccurrence>[];
    final anchorDate = DateTime.utc(
      startLocal.year,
      startLocal.month,
      startLocal.day,
    );
    final allowedWeekdays = spec.byDay.isEmpty
        ? null
        : spec.byDay.map((d) => d.weekday).toSet();

    var stepIndex = 0;
    if (spec.count == null && allowedWeekdays == null) {
      final earliestNeeded = rangeStartUtc
          .subtract(duration)
          .subtract(const Duration(days: 1));
      final earliestDate = DateTime.utc(
        earliestNeeded.year,
        earliestNeeded.month,
        earliestNeeded.day,
      );
      final deltaDays = earliestDate.difference(anchorDate).inDays;
      if (deltaDays > 0) {
        stepIndex = deltaDays ~/ spec.interval;
      }
    }

    var generatedCount = 0;
    var iterations = 0;
    while (iterations < _maxGeneratedIterations) {
      iterations++;
      final dayDate = anchorDate.add(Duration(days: stepIndex * spec.interval));
      stepIndex++;

      if (allowedWeekdays != null &&
          !allowedWeekdays.contains(dayDate.weekday)) {
        if (dayDate.isAfter(effectiveEndLimit.add(const Duration(days: 2)))) {
          break;
        }
        continue;
      }

      final occStart = _buildOccurrenceStart(
        year: dayDate.year,
        month: dayDate.month,
        day: dayDate.day,
        startLocal: startLocal,
        location: location,
        isAllDay: isAllDay,
      );

      if (occStart.isAfter(effectiveEndLimit)) {
        break;
      }

      generatedCount++;
      final dateIso = formatIsoDate(dayDate.year, dayDate.month, dayDate.day);
      final occEnd = occStart.add(duration);
      if (!exdates.contains(dateIso) &&
          _overlaps(occStart, occEnd, rangeStartUtc, rangeEndUtc)) {
        results.add(
          EventOccurrence(startAt: occStart, endAt: occEnd, dateIso: dateIso),
        );
      }

      if (spec.count != null && generatedCount >= spec.count!) {
        break;
      }
    }

    return results;
  }

  List<EventOccurrence> _expandWeekly({
    required RruleSpec spec,
    required tz.TZDateTime startLocal,
    required tz.Location location,
    required bool isAllDay,
    required Duration duration,
    required Set<String> exdates,
    required DateTime rangeStartUtc,
    required DateTime rangeEndUtc,
    required DateTime effectiveEndLimit,
  }) {
    final results = <EventOccurrence>[];
    final anchorDate = DateTime.utc(
      startLocal.year,
      startLocal.month,
      startLocal.day,
    );

    final targetWeekdays = spec.byDay.isEmpty
        ? <int>[anchorDate.weekday]
        : (spec.byDay.map((d) => d.weekday).toSet().toList()..sort(
            (a, b) => _offsetFromWeekStart(
              a,
              spec.weekStart,
            ).compareTo(_offsetFromWeekStart(b, spec.weekStart)),
          ));

    final anchorWeekStart = anchorDate.subtract(
      Duration(days: _offsetFromWeekStart(anchorDate.weekday, spec.weekStart)),
    );

    var weekStep = 0;
    if (spec.count == null) {
      final earliestNeeded = rangeStartUtc
          .subtract(duration)
          .subtract(const Duration(days: 7));
      final earliestDate = DateTime.utc(
        earliestNeeded.year,
        earliestNeeded.month,
        earliestNeeded.day,
      );
      final deltaWeeks = earliestDate.difference(anchorWeekStart).inDays ~/ 7;
      if (deltaWeeks > 0) {
        weekStep = deltaWeeks ~/ spec.interval;
      }
    }

    var generatedCount = 0;
    var iterations = 0;
    while (iterations < _maxGeneratedIterations) {
      iterations++;
      final currentWeekStart = anchorWeekStart.add(
        Duration(days: weekStep * spec.interval * 7),
      );
      weekStep++;

      var exceededLimit = false;
      for (final weekday in targetWeekdays) {
        final offset = _offsetFromWeekStart(weekday, spec.weekStart);
        final candidateDate = currentWeekStart.add(Duration(days: offset));
        if (candidateDate.isBefore(anchorDate)) {
          continue;
        }

        final occStart = _buildOccurrenceStart(
          year: candidateDate.year,
          month: candidateDate.month,
          day: candidateDate.day,
          startLocal: startLocal,
          location: location,
          isAllDay: isAllDay,
        );

        if (occStart.isAfter(effectiveEndLimit)) {
          exceededLimit = true;
          break;
        }

        generatedCount++;
        final dateIso = formatIsoDate(
          candidateDate.year,
          candidateDate.month,
          candidateDate.day,
        );
        final occEnd = occStart.add(duration);
        if (!exdates.contains(dateIso) &&
            _overlaps(occStart, occEnd, rangeStartUtc, rangeEndUtc)) {
          results.add(
            EventOccurrence(startAt: occStart, endAt: occEnd, dateIso: dateIso),
          );
        }

        if (spec.count != null && generatedCount >= spec.count!) {
          return results;
        }
      }

      if (exceededLimit) {
        break;
      }
    }

    return results;
  }

  List<EventOccurrence> _expandMonthly({
    required RruleSpec spec,
    required tz.TZDateTime startLocal,
    required tz.Location location,
    required bool isAllDay,
    required Duration duration,
    required Set<String> exdates,
    required DateTime rangeStartUtc,
    required DateTime rangeEndUtc,
    required DateTime effectiveEndLimit,
  }) {
    final results = <EventOccurrence>[];
    final anchorDate = DateTime.utc(
      startLocal.year,
      startLocal.month,
      startLocal.day,
    );

    var monthStep = 0;
    if (spec.count == null) {
      final earliestNeeded = rangeStartUtc
          .subtract(duration)
          .subtract(const Duration(days: 31));
      final deltaMonths =
          (earliestNeeded.year - startLocal.year) * 12 +
          (earliestNeeded.month - startLocal.month);
      if (deltaMonths > 0) {
        monthStep = deltaMonths ~/ spec.interval;
      }
    }

    var generatedCount = 0;
    var iterations = 0;
    while (iterations < _maxGeneratedIterations) {
      iterations++;
      final totalMonths =
          (startLocal.year * 12 + (startLocal.month - 1)) +
          monthStep * spec.interval;
      monthStep++;

      final year = totalMonths ~/ 12;
      final month = (totalMonths % 12) + 1;

      final firstOfMonthUtc = DateTime.utc(year, month, 1);
      if (firstOfMonthUtc.isAfter(
        effectiveEndLimit.add(const Duration(days: 2)),
      )) {
        break;
      }

      final candidateDays = _resolveDaysInMonth(
        year: year,
        month: month,
        defaultDay: startLocal.day,
        byDay: spec.byDay,
        byMonthDay: spec.byMonthDay,
      );

      var exceededLimit = false;
      for (final day in candidateDays) {
        final candidateDate = DateTime.utc(year, month, day);
        if (candidateDate.isBefore(anchorDate)) {
          continue;
        }

        final occStart = _buildOccurrenceStart(
          year: year,
          month: month,
          day: day,
          startLocal: startLocal,
          location: location,
          isAllDay: isAllDay,
        );

        if (occStart.isAfter(effectiveEndLimit)) {
          exceededLimit = true;
          break;
        }

        generatedCount++;
        final dateIso = formatIsoDate(year, month, day);
        final occEnd = occStart.add(duration);
        if (!exdates.contains(dateIso) &&
            _overlaps(occStart, occEnd, rangeStartUtc, rangeEndUtc)) {
          results.add(
            EventOccurrence(startAt: occStart, endAt: occEnd, dateIso: dateIso),
          );
        }

        if (spec.count != null && generatedCount >= spec.count!) {
          return results;
        }
      }

      if (exceededLimit) {
        break;
      }
    }

    return results;
  }

  List<EventOccurrence> _expandYearly({
    required RruleSpec spec,
    required tz.TZDateTime startLocal,
    required tz.Location location,
    required bool isAllDay,
    required Duration duration,
    required Set<String> exdates,
    required DateTime rangeStartUtc,
    required DateTime rangeEndUtc,
    required DateTime effectiveEndLimit,
  }) {
    final results = <EventOccurrence>[];
    final anchorDate = DateTime.utc(
      startLocal.year,
      startLocal.month,
      startLocal.day,
    );
    final targetMonths = spec.byMonth.isEmpty
        ? <int>[startLocal.month]
        : (spec.byMonth.toSet().toList()..sort());

    var yearStep = 0;
    if (spec.count == null) {
      final earliestNeeded = rangeStartUtc
          .subtract(duration)
          .subtract(const Duration(days: 366));
      final deltaYears = earliestNeeded.year - startLocal.year;
      if (deltaYears > 0) {
        yearStep = deltaYears ~/ spec.interval;
      }
    }

    var generatedCount = 0;
    var iterations = 0;
    while (iterations < _maxGeneratedIterations) {
      iterations++;
      final year = startLocal.year + yearStep * spec.interval;
      yearStep++;

      if (DateTime.utc(
        year,
        1,
        1,
      ).isAfter(effectiveEndLimit.add(const Duration(days: 2)))) {
        break;
      }

      var exceededLimit = false;
      for (final month in targetMonths) {
        final candidateDays = _resolveDaysInMonth(
          year: year,
          month: month,
          defaultDay: startLocal.day,
          byDay: spec.byDay,
          byMonthDay: spec.byMonthDay,
        );

        for (final day in candidateDays) {
          final candidateDate = DateTime.utc(year, month, day);
          if (candidateDate.isBefore(anchorDate)) {
            continue;
          }

          final occStart = _buildOccurrenceStart(
            year: year,
            month: month,
            day: day,
            startLocal: startLocal,
            location: location,
            isAllDay: isAllDay,
          );

          if (occStart.isAfter(effectiveEndLimit)) {
            exceededLimit = true;
            break;
          }

          generatedCount++;
          final dateIso = formatIsoDate(year, month, day);
          final occEnd = occStart.add(duration);
          if (!exdates.contains(dateIso) &&
              _overlaps(occStart, occEnd, rangeStartUtc, rangeEndUtc)) {
            results.add(
              EventOccurrence(
                startAt: occStart,
                endAt: occEnd,
                dateIso: dateIso,
              ),
            );
          }

          if (spec.count != null && generatedCount >= spec.count!) {
            return results;
          }
        }

        if (exceededLimit) {
          break;
        }
      }

      if (exceededLimit) {
        break;
      }
    }

    return results;
  }

  /// Resolves candidate day-of-month numbers (1..daysInMonth), sorted and deduplicated.
  ///
  /// When a day exceeds the month length (e.g. 31st in February or Feb 29 in a
  /// non-leap year), clamps gracefully to the last day of that month (28/29/30).
  List<int> _resolveDaysInMonth({
    required int year,
    required int month,
    required int defaultDay,
    required List<RruleByDay> byDay,
    required List<int> byMonthDay,
  }) {
    final maxDay = daysInMonth(year, month);
    final days = <int>{};

    if (byDay.isNotEmpty) {
      for (final ruleDay in byDay) {
        final matching = <int>[];
        for (var d = 1; d <= maxDay; d++) {
          if (DateTime.utc(year, month, d).weekday == ruleDay.weekday) {
            matching.add(d);
          }
        }
        final pos = ruleDay.position;
        if (pos == null) {
          days.addAll(matching);
        } else if (pos > 0 && pos <= matching.length) {
          days.add(matching[pos - 1]);
        } else if (pos < 0 && pos.abs() <= matching.length) {
          days.add(matching[matching.length + pos]);
        }
      }
    } else if (byMonthDay.isNotEmpty) {
      for (final rawDay in byMonthDay) {
        if (rawDay > 0) {
          days.add(math.min(rawDay, maxDay));
        } else {
          final resolved = maxDay + 1 + rawDay;
          if (resolved >= 1 && resolved <= maxDay) {
            days.add(resolved);
          }
        }
      }
    } else {
      days.add(math.min(defaultDay, maxDay));
    }

    final sorted = days.toList()..sort();
    return sorted;
  }

  DateTime _buildOccurrenceStart({
    required int year,
    required int month,
    required int day,
    required tz.TZDateTime startLocal,
    required tz.Location location,
    required bool isAllDay,
  }) {
    if (isAllDay) {
      return DateTime.utc(year, month, day);
    }
    return tz.TZDateTime(
      location,
      year,
      month,
      day,
      startLocal.hour,
      startLocal.minute,
      startLocal.second,
      startLocal.millisecond,
    ).toUtc();
  }

  int _offsetFromWeekStart(int weekday, int weekStart) {
    return (weekday - weekStart + 7) % 7;
  }

  bool _overlaps(
    DateTime start,
    DateTime end,
    DateTime rangeStart,
    DateTime rangeEnd,
  ) {
    return !start.isAfter(rangeEnd) && !end.isBefore(rangeStart);
  }

  int _countOccurrencesBefore(CalendarEvent series, DateTime beforeExclusive) {
    final beforeEnd = beforeExclusive.subtract(const Duration(milliseconds: 1));
    if (beforeEnd.isBefore(series.startAt.toUtc())) {
      return 0;
    }
    // Count without exdates so RFC 5545 COUNT semantics remain accurate.
    final withoutExdates = series.copyWith(exdates: const <String>[]);
    return expand(withoutExdates, series.startAt.toUtc(), beforeEnd).length;
  }
}
