// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Abstraction over platform timezone lookup so domain services stay pure and testable.
abstract interface class DeviceTimezoneProvider {
  Future<String> getLocalTimezoneId();
}

/// Deterministic [DeviceTimezoneProvider] for unit, widget, and E2E tests.
final class FixedDeviceTimezoneProvider implements DeviceTimezoneProvider {
  FixedDeviceTimezoneProvider(this._timezoneId);

  String _timezoneId;

  void setTimezoneId(String timezoneId) {
    _timezoneId = timezoneId;
  }

  @override
  Future<String> getLocalTimezoneId() async => _timezoneId;
}

/// Display-projected start and end times in a resolved IANA timezone.
final class DisplayTimeRange {
  const DisplayTimeRange({
    required this.start,
    required this.end,
    required this.timezoneId,
  });

  final tz.TZDateTime start;
  final tz.TZDateTime end;
  final String timezoneId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DisplayTimeRange &&
            other.start == start &&
            other.end == end &&
            other.timezoneId == timezoneId;
  }

  @override
  int get hashCode => Object.hash(start, end, timezoneId);
}

/// Pure Dart timezone resolution and timezone-lock projection service
/// (`04-MODELE-DONNEES.md` section 4).
final class TimezoneService {
  TimezoneService() {
    ensureInitialized();
  }

  static bool _initialized = false;

  /// Idempotently loads the bundled IANA timezone database.
  static void ensureInitialized() {
    if (_initialized) {
      return;
    }
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  /// Returns whether [timezoneId] is a recognized IANA timezone identifier.
  bool isValidTimezone(String? timezoneId) {
    ensureInitialized();
    if (timezoneId == null || timezoneId.trim().isEmpty) {
      return false;
    }
    final normalized = timezoneId.trim();
    if (normalized.toUpperCase() == 'UTC') {
      return true;
    }
    return tz.timeZoneDatabase.locations.containsKey(normalized);
  }

  /// Resolves [timezoneId] to a [tz.Location], falling back safely to [tz.UTC].
  tz.Location resolveLocation(String? timezoneId) {
    ensureInitialized();
    if (timezoneId == null || timezoneId.trim().isEmpty) {
      return tz.UTC;
    }
    final normalized = timezoneId.trim();
    if (normalized.toUpperCase() == 'UTC') {
      return tz.UTC;
    }
    return tz.timeZoneDatabase.locations[normalized] ?? tz.UTC;
  }

  /// Computes the active display timezone according to the user's timezone lock preference.
  ///
  /// - When [lockTimezone] is `true` and [lockedTimezoneId] is valid, returns [lockedTimezoneId].
  /// - Otherwise returns [deviceTimezoneId] (or `'UTC'` if invalid).
  String resolveEffectiveTimezoneId({
    required bool lockTimezone,
    String? lockedTimezoneId,
    required String deviceTimezoneId,
  }) {
    if (lockTimezone && isValidTimezone(lockedTimezoneId)) {
      return lockedTimezoneId!.trim();
    }
    if (isValidTimezone(deviceTimezoneId)) {
      return deviceTimezoneId.trim();
    }
    return 'UTC';
  }

  /// Converts a UTC [instant] into the active display timezone.
  tz.TZDateTime toDisplayTime(
    DateTime instant, {
    required bool lockTimezone,
    String? lockedTimezoneId,
    required String deviceTimezoneId,
  }) {
    final effectiveId = resolveEffectiveTimezoneId(
      lockTimezone: lockTimezone,
      lockedTimezoneId: lockedTimezoneId,
      deviceTimezoneId: deviceTimezoneId,
    );
    final location = resolveLocation(effectiveId);
    return tz.TZDateTime.from(instant.toUtc(), location);
  }

  /// Projects a [CalendarEvent] (or an occurrence window) into the display timezone.
  ///
  /// All-day events are floating calendar dates and keep their `(year, month, day)`
  /// invariant across timezone changes.
  DisplayTimeRange projectEventRange(
    CalendarEvent event, {
    DateTime? occurrenceStartAt,
    DateTime? occurrenceEndAt,
    required bool lockTimezone,
    String? lockedTimezoneId,
    required String deviceTimezoneId,
  }) {
    final effectiveId = resolveEffectiveTimezoneId(
      lockTimezone: lockTimezone,
      lockedTimezoneId: lockedTimezoneId,
      deviceTimezoneId: deviceTimezoneId,
    );
    final location = resolveLocation(effectiveId);
    final startUtc = (occurrenceStartAt ?? event.startAt).toUtc();
    final endUtc = (occurrenceEndAt ?? event.endAt).toUtc();

    if (event.isAllDay) {
      final startFloating = tz.TZDateTime(
        location,
        startUtc.year,
        startUtc.month,
        startUtc.day,
      );
      final endFloating = tz.TZDateTime(
        location,
        endUtc.year,
        endUtc.month,
        endUtc.day,
        endUtc.hour,
        endUtc.minute,
        endUtc.second,
      );
      return DisplayTimeRange(
        start: startFloating,
        end: endFloating,
        timezoneId: effectiveId,
      );
    }

    return DisplayTimeRange(
      start: tz.TZDateTime.from(startUtc, location),
      end: tz.TZDateTime.from(endUtc, location),
      timezoneId: effectiveId,
    );
  }

  /// Returns all available IANA timezone identifiers sorted alphabetically.
  List<String> availableTimezones() {
    ensureInitialized();
    final keys = tz.timeZoneDatabase.locations.keys.toList()..sort();
    return keys;
  }
}
