// SPDX-License-Identifier: EUPL-1.2

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';

part 'calendar_event.freezed.dart';
part 'calendar_event.g.dart';

/// Participant associated with a [CalendarEvent].
@freezed
abstract class EventAttendee with _$EventAttendee {
  const factory EventAttendee({
    String? name,
    String? email,
    @Default(AttendeeResponseStatus.none) AttendeeResponseStatus status,
  }) = _EventAttendee;

  factory EventAttendee.fromJson(Map<String, dynamic> json) =>
      _$EventAttendeeFromJson(json);
}

/// Reminder offset attached to a [CalendarEvent].
@freezed
abstract class EventReminder with _$EventReminder {
  const factory EventReminder({
    required String id,
    required String eventId,
    required int minutesBefore,
    required int notificationId,
  }) = _EventReminder;
}

/// Local or synchronized native calendar metadata (`local_calendars` table).
@freezed
abstract class CalendarAccount with _$CalendarAccount {
  const CalendarAccount._();

  const factory CalendarAccount({
    required String id,
    required String name,
    required int colorHex,
    @Default(CalendarSourceType.local) CalendarSourceType sourceType,
    String? nativeCalendarId,
    String? accountName,
    @Default(true) bool isVisible,
    @Default(false) bool isDefault,
    @Default(false) bool isReadOnly,
    required DateTime createdAt,
  }) = _CalendarAccount;

  bool get isNative => sourceType == CalendarSourceType.native;

  /// Canonical Drift row identifier for a native OS calendar.
  static String buildNativeLocalId(String nativeCalendarId) =>
      'native:$nativeCalendarId';
}

/// Persistent Honor/Ok-Agenda enrichment metadata for native events (`event_extensions`).
@freezed
abstract class EventExtension with _$EventExtension {
  const EventExtension._();

  const factory EventExtension({
    required String nativeKey,
    @Default(CalendarEventType.defaultEvent) CalendarEventType eventType,
    String? emoji,
    @Default(EventPriority.medium) EventPriority priority,
    String? imagePath,
    required DateTime updatedAt,
  }) = _EventExtension;

  /// Composite primary key `<nativeCalendarId>::<nativeEventId>` (`04-MODELE-DONNEES.md`).
  static String buildNativeKey(String nativeCalendarId, String nativeEventId) =>
      '$nativeCalendarId::$nativeEventId';

  /// Returns whether this extension holds any non-default metadata worth persisting.
  bool get hasEnrichment =>
      eventType != CalendarEventType.defaultEvent ||
      (emoji != null && emoji!.isNotEmpty) ||
      priority != EventPriority.medium ||
      (imagePath != null && imagePath!.isNotEmpty);
}

/// Domain model for a local or mirrored native calendar event (`events` table).
@freezed
abstract class CalendarEvent with _$CalendarEvent {
  const CalendarEvent._();

  const factory CalendarEvent({
    required String id,
    required String calendarId,
    String? nativeEventId,
    @Default(CalendarEventType.defaultEvent) CalendarEventType eventType,
    required String title,
    String? emoji,
    String? description,
    String? location,
    @Default(false) bool isAllDay,
    required DateTime startAt,
    required DateTime endAt,
    @Default('UTC') String timezoneId,
    String? rrule,
    @Default(<String>[]) List<String> exdates,
    @Default(EventPriority.medium) EventPriority priority,
    String? imagePath,
    @Default(<EventAttendee>[]) List<EventAttendee> attendees,
    @Default(<EventReminder>[]) List<EventReminder> reminders,
    @Default(false) bool isIgnored,
    @Default(false) bool isDeleted,
    required DateTime updatedAt,
  }) = _CalendarEvent;

  /// Whether this event defines an RFC 5545 recurrence rule.
  bool get isRecurring => rrule != null && rrule!.trim().isNotEmpty;

  /// Whether this event mirrors an event stored in an OS native calendar.
  bool get isNative => nativeEventId != null && nativeEventId!.isNotEmpty;

  /// Duration between [startAt] and [endAt], clamped to [Duration.zero].
  Duration get duration {
    final diff = endAt.difference(startAt);
    return diff.isNegative ? Duration.zero : diff;
  }
}
