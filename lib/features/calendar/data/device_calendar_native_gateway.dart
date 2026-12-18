// SPDX-License-Identifier: EUPL-1.2

import 'package:device_calendar_plus/device_calendar_plus.dart' as dcp;
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';

/// Production [NativeCalendarGateway] backed by `device_calendar_plus`.
///
/// This adapter is the only file in the codebase allowed to import
/// `package:device_calendar_plus/device_calendar_plus.dart`.
final class DeviceCalendarNativeGateway implements NativeCalendarGateway {
  DeviceCalendarNativeGateway({dcp.DeviceCalendar? plugin})
    : _plugin = plugin ?? dcp.DeviceCalendar.instance;

  final dcp.DeviceCalendar _plugin;

  @override
  Future<bool> hasPermissions() async {
    try {
      final status = await _plugin.hasPermissions();
      return status == dcp.CalendarPermissionStatus.granted;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      final status = await _plugin.requestPermissions();
      return status == dcp.CalendarPermissionStatus.granted;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<NativeCalendarInfo>> listCalendars() async {
    final calendars = await _plugin.listCalendars();
    return calendars
        .where((c) => !c.hidden)
        .map(
          (c) => NativeCalendarInfo(
            nativeCalendarId: c.id,
            name: c.name,
            colorHex: _parseColorHex(c.colorHex),
            accountName: c.accountName,
            isReadOnly: c.readOnly,
            isPrimary: c.isPrimary,
          ),
        )
        .toList();
  }

  @override
  Future<List<NativeCalendarEventData>> fetchEvents(
    DateTime rangeStart,
    DateTime rangeEnd, {
    List<String>? calendarIds,
  }) async {
    final rawEvents = await _plugin.listEvents(
      rangeStart,
      rangeEnd,
      calendarIds: calendarIds,
    );

    // `device_calendar_plus.listEvents` expands recurring series into multiple
    // instances sharing the same `eventId`. When a parseable RRULE is present,
    // deduplicate per `(calendarId, eventId)` using the earliest instance (or
    // master via `getEvent`) so Drift mirrors one row per series (`ADR-0006`).
    final deduped = <String, NativeCalendarEventData>{};
    for (final raw in rawEvents) {
      final rruleString = raw.recurrenceRule?.rruleString;
      final key = (raw.isRecurring && rruleString != null)
          ? '${raw.calendarId}::${raw.eventId}'
          : '${raw.calendarId}::${raw.instanceId}';

      if (deduped.containsKey(key)) {
        continue;
      }

      var sourceEvent = raw;
      if (raw.isRecurring && rruleString != null) {
        try {
          final master = await _plugin.getEvent(raw.eventId);
          if (master != null) {
            sourceEvent = master;
          }
        } catch (_) {
          // Fall back safely to the returned instance.
        }
      }

      deduped[key] = _mapEvent(sourceEvent);
    }

    return deduped.values.toList();
  }

  @override
  Future<String> createEvent(NativeEventUpsertInput input) async {
    final rule = input.rrule != null
        ? dcp.RecurrenceRule.fromRruleString(input.rrule!)
        : null;
    final reminders = input.reminderMinutes
        .where((m) => m >= 0)
        .map((m) => Duration(minutes: m))
        .toList();

    return _plugin.createEvent(
      calendarId: input.nativeCalendarId,
      title: input.title,
      startDate: input.startAt,
      endDate: input.endAt,
      isAllDay: input.isAllDay,
      description: input.description,
      location: input.location,
      timeZone: input.isAllDay ? null : input.timezoneId,
      recurrenceRule: rule,
      reminders: reminders.isEmpty ? null : reminders,
    );
  }

  @override
  Future<void> updateEvent(
    String nativeEventId,
    NativeEventUpsertInput input, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  }) async {
    final reminders = input.reminderMinutes
        .where((m) => m >= 0)
        .map((m) => Duration(minutes: m))
        .toList();
    final reminderPatch = reminders.isEmpty
        ? const dcp.PatchClear<List<Duration>>()
        : dcp.PatchSet<List<Duration>>(reminders);
    final descriptionPatch = input.description == null
        ? const dcp.PatchClear<String>()
        : dcp.PatchSet<String>(input.description!);
    final locationPatch = input.location == null
        ? const dcp.PatchClear<String>()
        : dcp.PatchSet<String>(input.location!);

    final instanceId = _composeInstanceId(nativeEventId, occurrenceStart);
    final parsedRule = input.rrule != null
        ? dcp.RecurrenceRule.fromRruleString(input.rrule!)
        : null;

    if (scope == RecurrenceEditScope.thisOnly || parsedRule == null) {
      await _plugin.updateEvent(
        instanceId: scope == RecurrenceEditScope.thisOnly
            ? instanceId
            : nativeEventId,
        title: input.title,
        startDate: input.startAt,
        endDate: input.endAt,
        isAllDay: input.isAllDay,
        description: descriptionPatch,
        location: locationPatch,
        timeZone: input.isAllDay ? null : input.timezoneId,
        reminders: reminderPatch,
      );
      return;
    }

    final span = scope == RecurrenceEditScope.thisAndFollowing
        ? dcp.EventSpan.thisAndFollowing
        : dcp.EventSpan.allEvents;
    final targetId = span == dcp.EventSpan.thisAndFollowing
        ? instanceId
        : nativeEventId;
    final duration = input.endAt.difference(input.startAt);
    final normalizedDuration = duration.isNegative ? Duration.zero : duration;

    await _plugin.updateRecurring(
      targetId,
      span,
      title: input.title,
      start: input.startAt,
      duration: normalizedDuration,
      isAllDay: input.isAllDay,
      description: descriptionPatch,
      location: locationPatch,
      timeZone: input.isAllDay ? null : input.timezoneId,
      recurrenceRule: dcp.PatchSet<dcp.RecurrenceRule>(parsedRule),
      reminders: reminderPatch,
    );
  }

  @override
  Future<void> deleteEvent(
    String nativeEventId, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  }) async {
    final instanceId = _composeInstanceId(nativeEventId, occurrenceStart);
    switch (scope) {
      case RecurrenceEditScope.thisOnly:
        await _plugin.deleteEvent(instanceId: instanceId);
      case RecurrenceEditScope.thisAndFollowing:
        await _plugin.deleteRecurring(
          instanceId,
          dcp.EventSpan.thisAndFollowing,
        );
      case RecurrenceEditScope.allEvents:
        try {
          await _plugin.deleteEvent(instanceId: nativeEventId);
        } on dcp.DeviceCalendarException {
          await _plugin.deleteRecurring(nativeEventId, dcp.EventSpan.allEvents);
        }
    }
  }

  NativeCalendarEventData _mapEvent(dcp.Event raw) {
    final attendees = (raw.attendees ?? const <dcp.Attendee>[])
        .map(
          (a) => EventAttendee(
            name: a.name,
            email: a.emailAddress,
            status: _mapAttendeeStatus(a.status),
          ),
        )
        .toList();

    final reminderMinutes = (raw.reminders ?? const <Duration>[])
        .map((d) => d.inMinutes)
        .where((m) => m >= 0)
        .toList();

    final effectiveEventId = (raw.isRecurring && raw.recurrenceRule == null)
        ? raw.instanceId
        : raw.eventId;

    return NativeCalendarEventData(
      nativeEventId: effectiveEventId,
      instanceId: raw.instanceId,
      nativeCalendarId: raw.calendarId,
      title: raw.title,
      description: raw.description,
      location: raw.location,
      startAt: raw.startDate.toUtc(),
      endAt: raw.endDate.toUtc(),
      isAllDay: raw.isAllDay,
      timezoneId: raw.timeZone ?? 'UTC',
      rrule: raw.recurrenceRule?.rruleString,
      attendees: attendees,
      reminderMinutes: reminderMinutes,
      isDeclined: raw.status == dcp.EventStatus.canceled,
    );
  }

  AttendeeResponseStatus _mapAttendeeStatus(dcp.AttendeeStatus status) {
    return switch (status) {
      dcp.AttendeeStatus.accepted => AttendeeResponseStatus.accepted,
      dcp.AttendeeStatus.declined => AttendeeResponseStatus.declined,
      dcp.AttendeeStatus.tentative => AttendeeResponseStatus.tentative,
      dcp.AttendeeStatus.pending => AttendeeResponseStatus.pending,
      dcp.AttendeeStatus.delegated ||
      dcp.AttendeeStatus.completed ||
      dcp.AttendeeStatus.inProcess ||
      dcp.AttendeeStatus.none => AttendeeResponseStatus.none,
    };
  }

  String _composeInstanceId(String nativeEventId, DateTime? occurrenceStart) {
    if (occurrenceStart == null || nativeEventId.contains('@')) {
      return nativeEventId;
    }
    return '$nativeEventId@${occurrenceStart.toUtc().millisecondsSinceEpoch}';
  }

  int _parseColorHex(String? rawHex) {
    if (rawHex == null || rawHex.trim().isEmpty) {
      return DatabaseDefaults.defaultCalendarColorHex;
    }
    final cleaned = rawHex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) {
        return value;
      }
    } else if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) {
        return value;
      }
    }
    return DatabaseDefaults.defaultCalendarColorHex;
  }
}
