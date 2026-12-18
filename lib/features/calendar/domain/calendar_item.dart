// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';

/// Unified domain projection displayed across all 5 Calendar views and My Day
/// (`04-MODELE-DONNEES.md` section 3).
sealed class CalendarItem {
  const CalendarItem();

  String get id;
  String get title;
  DateTime get startAt;
  DateTime get endAt;
  bool get isAllDay;
  int get colorHex;
}

/// Occurrence of a local or native [CalendarEvent].
final class EventCalendarItem extends CalendarItem {
  const EventCalendarItem({
    required this.id,
    required this.event,
    required this.startAt,
    required this.endAt,
    required this.colorHex,
    this.isNativeCalendar = false,
    this.calendarName = '',
  });

  /// Creates an [EventCalendarItem] for a single occurrence of [event].
  factory EventCalendarItem.fromOccurrence({
    required CalendarEvent event,
    required DateTime occurrenceStartAt,
    required DateTime occurrenceEndAt,
    required int colorHex,
    bool isNativeCalendar = false,
    String calendarName = '',
  }) {
    final instanceId = event.isRecurring
        ? '${event.id}@${occurrenceStartAt.toUtc().millisecondsSinceEpoch}'
        : event.id;
    return EventCalendarItem(
      id: instanceId,
      event: event,
      startAt: occurrenceStartAt,
      endAt: occurrenceEndAt,
      colorHex: colorHex,
      isNativeCalendar: isNativeCalendar,
      calendarName: calendarName,
    );
  }

  @override
  final String id;

  final CalendarEvent event;

  @override
  String get title => event.title;

  @override
  final DateTime startAt;

  @override
  final DateTime endAt;

  @override
  bool get isAllDay => event.isAllDay;

  @override
  final int colorHex;

  final bool isNativeCalendar;

  final String calendarName;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EventCalendarItem &&
            other.id == id &&
            other.event == event &&
            other.startAt == startAt &&
            other.endAt == endAt &&
            other.colorHex == colorHex &&
            other.isNativeCalendar == isNativeCalendar &&
            other.calendarName == calendarName;
  }

  @override
  int get hashCode => Object.hash(
    id,
    event,
    startAt,
    endAt,
    colorHex,
    isNativeCalendar,
    calendarName,
  );
}

/// Projection of a dated task (`tasks` with `dueAt != null`).
final class TaskCalendarItem extends CalendarItem {
  const TaskCalendarItem({
    required this.id,
    required this.taskId,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.isAllDay,
    required this.colorHex,
    this.isCompleted = false,
    this.priority = EventPriority.medium,
    this.listId,
    this.reminderAt,
  });

  @override
  final String id;

  final String taskId;

  @override
  final String title;

  @override
  final DateTime startAt;

  @override
  final DateTime endAt;

  @override
  final bool isAllDay;

  @override
  final int colorHex;

  final bool isCompleted;

  final EventPriority priority;

  final String? listId;

  final DateTime? reminderAt;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TaskCalendarItem &&
            other.id == id &&
            other.taskId == taskId &&
            other.title == title &&
            other.startAt == startAt &&
            other.endAt == endAt &&
            other.isAllDay == isAllDay &&
            other.colorHex == colorHex &&
            other.isCompleted == isCompleted &&
            other.priority == priority &&
            other.listId == listId &&
            other.reminderAt == reminderAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    taskId,
    title,
    startAt,
    endAt,
    isAllDay,
    colorHex,
    isCompleted,
    priority,
    listId,
    reminderAt,
  );
}

/// Projection of a note with a reminder or linked date (`notes` with `showInCalendar == true`).
final class NoteReminderCalendarItem extends CalendarItem {
  const NoteReminderCalendarItem({
    required this.id,
    required this.noteId,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.isAllDay,
    required this.colorHex,
    this.hasReminder = false,
    this.linkedEventId,
    this.previewText = '',
  });

  @override
  final String id;

  final String noteId;

  @override
  final String title;

  @override
  final DateTime startAt;

  @override
  final DateTime endAt;

  @override
  final bool isAllDay;

  @override
  final int colorHex;

  final bool hasReminder;

  final String? linkedEventId;

  final String previewText;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NoteReminderCalendarItem &&
            other.id == id &&
            other.noteId == noteId &&
            other.title == title &&
            other.startAt == startAt &&
            other.endAt == endAt &&
            other.isAllDay == isAllDay &&
            other.colorHex == colorHex &&
            other.hasReminder == hasReminder &&
            other.linkedEventId == linkedEventId &&
            other.previewText == previewText;
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    title,
    startAt,
    endAt,
    isAllDay,
    colorHex,
    hasReminder,
    linkedEventId,
    previewText,
  );
}

/// Projection of an offline national or regional public holiday (`holiday_cache`).
final class HolidayCalendarItem extends CalendarItem {
  const HolidayCalendarItem({
    required this.id,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.countryCode,
    this.regionCode,
    this.colorHex = defaultHolidayColorHex,
  });

  /// Default subtle coral-amber accent for public holidays.
  static const int defaultHolidayColorHex = 0xFFE57373;

  @override
  final String id;

  @override
  final String title;

  @override
  final DateTime startAt;

  @override
  final DateTime endAt;

  @override
  bool get isAllDay => true;

  @override
  final int colorHex;

  final String countryCode;

  final String? regionCode;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HolidayCalendarItem &&
            other.id == id &&
            other.title == title &&
            other.startAt == startAt &&
            other.endAt == endAt &&
            other.colorHex == colorHex &&
            other.countryCode == countryCode &&
            other.regionCode == regionCode;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, startAt, endAt, colorHex, countryCode, regionCode);
}

/// Projection of a contact birthday imported from the device address book.
final class ContactBirthdayCalendarItem extends CalendarItem {
  const ContactBirthdayCalendarItem({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.title,
    required this.startAt,
    required this.endAt,
    this.birthYear,
    this.age,
    this.colorHex = defaultBirthdayColorHex,
  });

  /// Default rose-pink accent for contact birthdays.
  static const int defaultBirthdayColorHex = 0xFFEC4899;

  @override
  final String id;

  final String contactId;

  final String contactName;

  @override
  final String title;

  @override
  final DateTime startAt;

  @override
  final DateTime endAt;

  @override
  bool get isAllDay => true;

  @override
  final int colorHex;

  final int? birthYear;

  final int? age;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ContactBirthdayCalendarItem &&
            other.id == id &&
            other.contactId == contactId &&
            other.contactName == contactName &&
            other.title == title &&
            other.startAt == startAt &&
            other.endAt == endAt &&
            other.birthYear == birthYear &&
            other.age == age &&
            other.colorHex == colorHex;
  }

  @override
  int get hashCode => Object.hash(
    id,
    contactId,
    contactName,
    title,
    startAt,
    endAt,
    birthYear,
    age,
    colorHex,
  );
}
