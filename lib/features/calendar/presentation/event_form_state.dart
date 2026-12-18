// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter/foundation.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';

/// The 4 Honor event creation modes displayed at the top of `EventFormSheet`
/// (`05-SPEC-CALENDRIER.md` section 3.1).
enum EventFormMode {
  defaultEvent,
  birthday,
  importantDay,
  taskShortcut;

  static EventFormMode fromEventType(CalendarEventType type) {
    return switch (type) {
      CalendarEventType.defaultEvent => EventFormMode.defaultEvent,
      CalendarEventType.birthday => EventFormMode.birthday,
      CalendarEventType.importantDay => EventFormMode.importantDay,
    };
  }
}

/// Family parameter passed to `eventFormControllerProvider` for create/edit routes.
@immutable
final class EventFormArgs {
  const EventFormArgs({
    this.eventId,
    this.initialStart,
    this.initialEnd,
    this.initialAllDay,
    this.occurrenceStart,
  });

  /// Non-null when editing an existing event (`/event/:id/edit`).
  final String? eventId;

  /// Optional pre-filled start timestamp (e.g. tapping an empty slot in Day/Week view).
  final DateTime? initialStart;

  /// Optional pre-filled end timestamp.
  final DateTime? initialEnd;

  /// Optional pre-filled all-day flag.
  final bool? initialAllDay;

  /// Specific occurrence start when editing a recurring series instance.
  final DateTime? occurrenceStart;

  bool get isEditing => eventId != null && eventId!.isNotEmpty;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EventFormArgs &&
            other.eventId == eventId &&
            other.initialStart == initialStart &&
            other.initialEnd == initialEnd &&
            other.initialAllDay == initialAllDay &&
            other.occurrenceStart == occurrenceStart;
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    initialStart,
    initialEnd,
    initialAllDay,
    occurrenceStart,
  );
}

/// Outcome returned by [EventFormController.save].
sealed class EventSaveOutcome {
  const EventSaveOutcome();
}

/// Event was persisted successfully (created or updated).
final class EventSavedOutcome extends EventSaveOutcome {
  const EventSavedOutcome(this.event);

  final CalendarEvent event;
}

/// Task was created via the Honor *À faire* shortcut inside the event form.
final class TaskShortcutSavedOutcome extends EventSaveOutcome {
  const TaskShortcutSavedOutcome(this.taskId);

  final String taskId;
}

/// Save failed validation or persistence.
final class EventSaveFailedOutcome extends EventSaveOutcome {
  const EventSaveFailedOutcome(this.message);

  final String message;
}

/// Immutable form state for adding or editing a [CalendarEvent].
@immutable
final class EventFormState {
  const EventFormState({
    this.isLoading = false,
    this.isSaving = false,
    this.isEditing = false,
    this.originalEvent,
    this.occurrenceStart,
    this.mode = EventFormMode.defaultEvent,
    this.title = '',
    this.emoji,
    this.isAllDay = false,
    required this.startLocal,
    required this.endLocal,
    this.rrule,
    this.timezoneId = 'UTC',
    this.reminderMinutes = const <int>[],
    this.location = '',
    required this.calendarId,
    this.priority = EventPriority.medium,
    this.attendees = const <EventAttendee>[],
    this.description = '',
    this.imagePath,
    this.newlyImportedImagePaths = const <String>[],
    this.hasCustomizedReminders = false,
    this.hasCustomizedTimezone = false,
    this.errorMessage,
  });

  /// Maximum number of reminders per event (`05-SPEC-CALENDRIER.md` section 3.2).
  static const int maxReminders = 5;

  final bool isLoading;
  final bool isSaving;
  final bool isEditing;
  final CalendarEvent? originalEvent;
  final DateTime? occurrenceStart;
  final EventFormMode mode;
  final String title;
  final String? emoji;
  final bool isAllDay;

  /// Wall-clock start date/time in [timezoneId] (date-only midnight when [isAllDay]).
  final DateTime startLocal;

  /// Wall-clock end date/time in [timezoneId].
  /// When [isAllDay] is `true`, this represents the **inclusive** final calendar day.
  final DateTime endLocal;

  final String? rrule;
  final String timezoneId;
  final List<int> reminderMinutes;
  final String location;
  final String calendarId;
  final EventPriority priority;
  final List<EventAttendee> attendees;
  final String description;
  final String? imagePath;

  /// Paths copied into `LocalMediaStorage` during the current editing session
  /// so unused files can be cleaned up on cancel or save.
  final List<String> newlyImportedImagePaths;

  /// Tracks whether the user manually added/removed reminders so switching to
  /// Birthday doesn't overwrite deliberate choices.
  final bool hasCustomizedReminders;

  /// Tracks whether the user manually picked a timezone so async device-timezone
  /// hydration doesn't overwrite it.
  final bool hasCustomizedTimezone;

  final String? errorMessage;

  /// Whether the Save (`✓`) button should be enabled.
  bool get canSave => !isLoading && !isSaving && title.trim().isNotEmpty;

  /// Whether the Honor *À faire* shortcut mode is selected.
  bool get isTaskMode => mode == EventFormMode.taskShortcut;

  /// Whether more reminders can be added (cap = 5).
  bool get canAddReminder => reminderMinutes.length < maxReminders;

  /// Whether saving an edit requires asking the user for recurrence scope.
  bool get requiresRecurrenceScopeOnSave =>
      isEditing && (originalEvent?.isRecurring ?? false);

  /// Maps the active Honor [mode] to its persistent [CalendarEventType].
  CalendarEventType get eventType {
    return switch (mode) {
      EventFormMode.birthday => CalendarEventType.birthday,
      EventFormMode.importantDay => CalendarEventType.importantDay,
      EventFormMode.defaultEvent ||
      EventFormMode.taskShortcut => CalendarEventType.defaultEvent,
    };
  }

  EventFormState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isEditing,
    CalendarEvent? originalEvent,
    DateTime? occurrenceStart,
    EventFormMode? mode,
    String? title,
    String? emoji,
    bool clearEmoji = false,
    bool? isAllDay,
    DateTime? startLocal,
    DateTime? endLocal,
    String? rrule,
    bool clearRrule = false,
    String? timezoneId,
    List<int>? reminderMinutes,
    String? location,
    String? calendarId,
    EventPriority? priority,
    List<EventAttendee>? attendees,
    String? description,
    String? imagePath,
    bool clearImagePath = false,
    List<String>? newlyImportedImagePaths,
    bool? hasCustomizedReminders,
    bool? hasCustomizedTimezone,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return EventFormState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isEditing: isEditing ?? this.isEditing,
      originalEvent: originalEvent ?? this.originalEvent,
      occurrenceStart: occurrenceStart ?? this.occurrenceStart,
      mode: mode ?? this.mode,
      title: title ?? this.title,
      emoji: clearEmoji ? null : (emoji ?? this.emoji),
      isAllDay: isAllDay ?? this.isAllDay,
      startLocal: startLocal ?? this.startLocal,
      endLocal: endLocal ?? this.endLocal,
      rrule: clearRrule ? null : (rrule ?? this.rrule),
      timezoneId: timezoneId ?? this.timezoneId,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      location: location ?? this.location,
      calendarId: calendarId ?? this.calendarId,
      priority: priority ?? this.priority,
      attendees: attendees ?? this.attendees,
      description: description ?? this.description,
      imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
      newlyImportedImagePaths:
          newlyImportedImagePaths ?? this.newlyImportedImagePaths,
      hasCustomizedReminders:
          hasCustomizedReminders ?? this.hasCustomizedReminders,
      hasCustomizedTimezone:
          hasCustomizedTimezone ?? this.hasCustomizedTimezone,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }
}
