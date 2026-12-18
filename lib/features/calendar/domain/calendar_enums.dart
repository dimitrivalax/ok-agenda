// SPDX-License-Identifier: EUPL-1.2

/// Category of a calendar event matching the Honor / Ok-Agenda event types.
enum CalendarEventType {
  defaultEvent('defaultEvent'),
  birthday('birthday'),
  importantDay('importantDay');

  const CalendarEventType(this.storageValue);

  final String storageValue;

  static CalendarEventType fromStorage(String? value) {
    return switch (value) {
      'birthday' => CalendarEventType.birthday,
      'importantDay' => CalendarEventType.importantDay,
      _ => CalendarEventType.defaultEvent,
    };
  }
}

/// Priority level shared by events and tasks (`low`, `medium`, `high`).
enum EventPriority {
  low('low'),
  medium('medium'),
  high('high');

  const EventPriority(this.storageValue);

  final String storageValue;

  static EventPriority fromStorage(String? value) {
    return switch (value) {
      'low' => EventPriority.low,
      'high' => EventPriority.high,
      _ => EventPriority.medium,
    };
  }
}

/// Origin of a calendar (`local` SQLite or `native` OS EventKit/CalendarContract).
enum CalendarSourceType {
  local('local'),
  native('native');

  const CalendarSourceType(this.storageValue);

  final String storageValue;

  static CalendarSourceType fromStorage(String? value) {
    return switch (value) {
      'native' => CalendarSourceType.native,
      _ => CalendarSourceType.local,
    };
  }
}

/// RSVP status of an event attendee.
enum AttendeeResponseStatus {
  accepted('accepted'),
  declined('declined'),
  tentative('tentative'),
  pending('pending'),
  none('none');

  const AttendeeResponseStatus(this.storageValue);

  final String storageValue;

  static AttendeeResponseStatus fromStorage(String? value) {
    return switch (value) {
      'accepted' => AttendeeResponseStatus.accepted,
      'declined' => AttendeeResponseStatus.declined,
      'tentative' => AttendeeResponseStatus.tentative,
      'pending' => AttendeeResponseStatus.pending,
      _ => AttendeeResponseStatus.none,
    };
  }
}

/// Edit or delete scope when mutating a recurring event series (`ADR-0006`).
enum RecurrenceEditScope {
  /// Affects only the targeted occurrence (`exdate` + detached event on edit).
  thisOnly,

  /// Truncates the original series before the occurrence and starts a new series.
  thisAndFollowing,

  /// Mutates the entire recurring series.
  allEvents,
}
