// SPDX-License-Identifier: EUPL-1.2

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';

/// Pure Drift ↔ Domain mapping helpers for the Calendar module.
abstract final class CalendarMappers {
  static CalendarAccount calendarFromRow(LocalCalendarRow row) {
    return CalendarAccount(
      id: row.id,
      name: row.name,
      colorHex: row.colorHex,
      sourceType: CalendarSourceType.fromStorage(row.sourceType),
      nativeCalendarId: row.nativeCalendarId,
      accountName: row.accountName,
      isVisible: row.isVisible,
      isDefault: row.isDefault,
      isReadOnly: row.isReadOnly,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
    );
  }

  static LocalCalendarsCompanion calendarToCompanion(CalendarAccount account) {
    return LocalCalendarsCompanion(
      id: Value(account.id),
      name: Value(account.name),
      colorHex: Value(account.colorHex),
      sourceType: Value(account.sourceType.storageValue),
      nativeCalendarId: Value(account.nativeCalendarId),
      accountName: Value(account.accountName),
      isVisible: Value(account.isVisible),
      isDefault: Value(account.isDefault),
      isReadOnly: Value(account.isReadOnly),
      createdAt: Value(account.createdAt.toUtc().millisecondsSinceEpoch),
    );
  }

  static EventExtension extensionFromRow(EventExtensionRow row) {
    return EventExtension(
      nativeKey: row.nativeKey,
      eventType: CalendarEventType.fromStorage(row.eventType),
      emoji: row.emoji,
      priority: EventPriority.fromStorage(row.priority),
      imagePath: row.imagePath,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }

  static EventExtensionsCompanion extensionToCompanion(
    EventExtension extension,
  ) {
    return EventExtensionsCompanion(
      nativeKey: Value(extension.nativeKey),
      eventType: Value(extension.eventType.storageValue),
      emoji: Value(extension.emoji),
      priority: Value(extension.priority.storageValue),
      imagePath: Value(extension.imagePath),
      updatedAt: Value(extension.updatedAt.toUtc().millisecondsSinceEpoch),
    );
  }

  static EventReminder reminderFromRow(ReminderRow row) {
    return EventReminder(
      id: row.id,
      eventId: row.eventId,
      minutesBefore: row.minutesBefore,
      notificationId: row.notificationId,
    );
  }

  static RemindersCompanion reminderToCompanion(EventReminder reminder) {
    return RemindersCompanion(
      id: Value(reminder.id),
      eventId: Value(reminder.eventId),
      minutesBefore: Value(reminder.minutesBefore),
      notificationId: Value(reminder.notificationId),
    );
  }

  static CalendarEvent eventFromRow(
    EventRow row, {
    List<EventReminder> reminders = const <EventReminder>[],
  }) {
    return CalendarEvent(
      id: row.id,
      calendarId: row.calendarId,
      nativeEventId: row.nativeEventId,
      eventType: CalendarEventType.fromStorage(row.eventType),
      title: row.title,
      emoji: row.emoji,
      description: row.description,
      location: row.location,
      isAllDay: row.isAllDay,
      startAt: DateTime.fromMillisecondsSinceEpoch(row.startAt, isUtc: true),
      endAt: DateTime.fromMillisecondsSinceEpoch(row.endAt, isUtc: true),
      timezoneId: row.timezoneId,
      rrule: row.rrule,
      exdates: decodeExdates(row.exdatesJson),
      priority: EventPriority.fromStorage(row.priority),
      imagePath: row.imagePath,
      attendees: decodeAttendees(row.attendeesJson),
      reminders: reminders,
      isIgnored: row.isIgnored,
      isDeleted: row.isDeleted,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }

  static EventsCompanion eventToCompanion(CalendarEvent event) {
    return EventsCompanion(
      id: Value(event.id),
      calendarId: Value(event.calendarId),
      nativeEventId: Value(event.nativeEventId),
      eventType: Value(event.eventType.storageValue),
      title: Value(event.title),
      emoji: Value(event.emoji),
      description: Value(event.description),
      location: Value(event.location),
      isAllDay: Value(event.isAllDay),
      startAt: Value(event.startAt.toUtc().millisecondsSinceEpoch),
      endAt: Value(event.endAt.toUtc().millisecondsSinceEpoch),
      timezoneId: Value(event.timezoneId),
      rrule: Value(event.rrule),
      exdatesJson: Value(encodeExdates(event.exdates)),
      priority: Value(event.priority.storageValue),
      imagePath: Value(event.imagePath),
      attendeesJson: Value(encodeAttendees(event.attendees)),
      isIgnored: Value(event.isIgnored),
      isDeleted: Value(event.isDeleted),
      updatedAt: Value(event.updatedAt.toUtc().millisecondsSinceEpoch),
    );
  }

  static List<String> decodeExdates(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return const <String>[];
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return const <String>[];
      }
      return decoded
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    } catch (_) {
      return const <String>[];
    }
  }

  static String? encodeExdates(List<String> exdates) {
    if (exdates.isEmpty) {
      return null;
    }
    return jsonEncode(exdates);
  }

  static List<EventAttendee> decodeAttendees(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return const <EventAttendee>[];
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return const <EventAttendee>[];
      }
      final result = <EventAttendee>[];
      for (final item in decoded) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          result.add(
            EventAttendee(
              name: map['name'] as String?,
              email: map['email'] as String?,
              status: AttendeeResponseStatus.fromStorage(
                map['status'] as String?,
              ),
            ),
          );
        }
      }
      return result;
    } catch (_) {
      return const <EventAttendee>[];
    }
  }

  static String? encodeAttendees(List<EventAttendee> attendees) {
    if (attendees.isEmpty) {
      return null;
    }
    return jsonEncode(
      attendees
          .map(
            (a) => <String, Object?>{
              'name': a.name,
              'email': a.email,
              'status': a.status.storageValue,
            },
          )
          .toList(),
    );
  }
}
