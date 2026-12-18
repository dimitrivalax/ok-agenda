// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';

/// Pure domain DTO representing an OS native calendar (Google, iCloud, Exchange).
final class NativeCalendarInfo {
  const NativeCalendarInfo({
    required this.nativeCalendarId,
    required this.name,
    required this.colorHex,
    this.accountName,
    this.isReadOnly = false,
    this.isPrimary = false,
  });

  final String nativeCalendarId;
  final String name;
  final int colorHex;
  final String? accountName;
  final bool isReadOnly;
  final bool isPrimary;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NativeCalendarInfo &&
            other.nativeCalendarId == nativeCalendarId &&
            other.name == name &&
            other.colorHex == colorHex &&
            other.accountName == accountName &&
            other.isReadOnly == isReadOnly &&
            other.isPrimary == isPrimary;
  }

  @override
  int get hashCode => Object.hash(
    nativeCalendarId,
    name,
    colorHex,
    accountName,
    isReadOnly,
    isPrimary,
  );
}

/// Pure domain DTO representing an event read from an OS native calendar.
final class NativeCalendarEventData {
  const NativeCalendarEventData({
    required this.nativeEventId,
    required this.nativeCalendarId,
    required this.title,
    required this.startAt,
    required this.endAt,
    this.instanceId,
    this.description,
    this.location,
    this.isAllDay = false,
    this.timezoneId = 'UTC',
    this.rrule,
    this.attendees = const <EventAttendee>[],
    this.reminderMinutes = const <int>[],
    this.isDeclined = false,
  });

  final String nativeEventId;
  final String? instanceId;
  final String nativeCalendarId;
  final String title;
  final String? description;
  final String? location;
  final DateTime startAt;
  final DateTime endAt;
  final bool isAllDay;
  final String timezoneId;
  final String? rrule;
  final List<EventAttendee> attendees;
  final List<int> reminderMinutes;
  final bool isDeclined;
}

/// Payload for creating or updating an event in an OS native calendar.
final class NativeEventUpsertInput {
  const NativeEventUpsertInput({
    required this.nativeCalendarId,
    required this.title,
    required this.startAt,
    required this.endAt,
    this.isAllDay = false,
    this.description,
    this.location,
    this.timezoneId,
    this.rrule,
    this.reminderMinutes = const <int>[],
  });

  final String nativeCalendarId;
  final String title;
  final DateTime startAt;
  final DateTime endAt;
  final bool isAllDay;
  final String? description;
  final String? location;
  final String? timezoneId;
  final String? rrule;
  final List<int> reminderMinutes;
}

/// Gateway contract isolating OS calendar plugins (`device_calendar_plus`)
/// behind a pure domain interface (`01-ARCHITECTURE-TECHNIQUE.md` section 5).
abstract interface class NativeCalendarGateway {
  /// Checks whether read/write calendar permissions are currently granted.
  Future<bool> hasPermissions();

  /// Requests OS calendar permissions from the user.
  Future<bool> requestPermissions();

  /// Lists all available native OS calendars.
  Future<List<NativeCalendarInfo>> listCalendars();

  /// Fetches native events overlapping `[rangeStart, rangeEnd]`.
  Future<List<NativeCalendarEventData>> fetchEvents(
    DateTime rangeStart,
    DateTime rangeEnd, {
    List<String>? calendarIds,
  });

  /// Creates an event in the targeted native OS calendar and returns its native event ID.
  Future<String> createEvent(NativeEventUpsertInput input);

  /// Updates an existing native event (or occurrence / series).
  Future<void> updateEvent(
    String nativeEventId,
    NativeEventUpsertInput input, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  });

  /// Deletes a native event (single, occurrence, or series).
  Future<void> deleteEvent(
    String nativeEventId, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  });
}
