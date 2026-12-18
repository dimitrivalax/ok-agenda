// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';

/// Filter configuration applied to [CalendarRepository.watchCalendarItems].
final class CalendarItemsFilter {
  const CalendarItemsFilter({
    this.showIgnoredEvents = true,
    this.showTasks = true,
    this.showNotes = true,
    this.showHolidays = true,
    this.holidayCountryCode = 'FR',
    this.holidayRegionCode,
    this.showContactBirthdays = false,
    this.visibleCalendarIds,
  });

  final bool showIgnoredEvents;
  final bool showTasks;
  final bool showNotes;
  final bool showHolidays;
  final String holidayCountryCode;
  final String? holidayRegionCode;
  final bool showContactBirthdays;

  /// Optional explicit override of visible calendar IDs.
  /// When `null`, visibility comes from `local_calendars.is_visible`.
  final Set<String>? visibleCalendarIds;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! CalendarItemsFilter) {
      return false;
    }
    if (other.showIgnoredEvents != showIgnoredEvents ||
        other.showTasks != showTasks ||
        other.showNotes != showNotes ||
        other.showHolidays != showHolidays ||
        other.holidayCountryCode != holidayCountryCode ||
        other.holidayRegionCode != holidayRegionCode ||
        other.showContactBirthdays != showContactBirthdays) {
      return false;
    }
    final a = visibleCalendarIds;
    final b = other.visibleCalendarIds;
    if (a == null && b == null) {
      return true;
    }
    if (a == null || b == null || a.length != b.length) {
      return false;
    }
    return a.containsAll(b);
  }

  @override
  int get hashCode => Object.hash(
    showIgnoredEvents,
    showTasks,
    showNotes,
    showHolidays,
    holidayCountryCode,
    holidayRegionCode,
    showContactBirthdays,
    visibleCalendarIds == null
        ? null
        : Object.hashAllUnordered(visibleCalendarIds!),
  );
}

/// Outcome of a hybrid native-to-local calendar reconciliation pass.
enum NativeSyncStatus { synced, permissionDenied, error }

/// Summary returned by [CalendarRepository.syncNativeCalendars].
final class NativeSyncResult {
  const NativeSyncResult({
    required this.status,
    this.calendarsSynced = 0,
    this.eventsUpserted = 0,
    this.orphansRemoved = 0,
    this.cleanedImagePaths = const <String>[],
    this.errorMessage,
  });

  const NativeSyncResult.permissionDenied()
    : status = NativeSyncStatus.permissionDenied,
      calendarsSynced = 0,
      eventsUpserted = 0,
      orphansRemoved = 0,
      cleanedImagePaths = const <String>[],
      errorMessage = null;

  final NativeSyncStatus status;
  final int calendarsSynced;
  final int eventsUpserted;
  final int orphansRemoved;
  final List<String> cleanedImagePaths;
  final String? errorMessage;
}

/// Optional callback invoked when an orphaned native extension had a local image attachment.
typedef OrphanedAttachmentCleaner = Future<void> Function(String imagePath);

/// Domain repository contract for calendars, events, hybrid sync, and unified items.
abstract interface class CalendarRepository {
  /// Watches all local and mirrored native calendars.
  Stream<List<CalendarAccount>> watchCalendars();

  /// Loads all local and mirrored native calendars once.
  Future<List<CalendarAccount>> getCalendars();

  /// Updates visibility of a local or native calendar.
  Future<void> setCalendarVisibility(
    String calendarId, {
    required bool isVisible,
  });

  /// Creates or updates a local calendar.
  Future<void> upsertLocalCalendar(CalendarAccount calendar);

  /// Deletes a local calendar (refuses to delete the default seeded calendar).
  Future<void> deleteLocalCalendar(String calendarId);

  /// Watches raw (unexpanded) events overlapping `[rangeStart, rangeEnd]`
  /// plus recurring events starting on or before [rangeEnd].
  Stream<List<CalendarEvent>> watchEventsInRange(
    DateTime rangeStart,
    DateTime rangeEnd, {
    bool includeIgnored = true,
  });

  /// Watches a single event by local ID (with its reminders loaded).
  Stream<CalendarEvent?> watchEventById(String id);

  /// Reads a single event by local ID once (with its reminders loaded).
  Future<CalendarEvent?> getEventById(String id);

  /// Creates or updates an event (routing standard fields to the native OS
  /// calendar when targeting a native calendar, and persisting enriched
  /// metadata in `event_extensions`).
  Future<CalendarEvent> saveEvent(CalendarEvent event);

  /// Edits a recurring event according to [scope] (`thisOnly`, `thisAndFollowing`, `allEvents`).
  Future<void> updateRecurringEvent({
    required CalendarEvent series,
    required DateTime occurrenceStart,
    required CalendarEvent modifiedEvent,
    required RecurrenceEditScope scope,
  });

  /// Deletes an event (or a single occurrence / tail of a recurring series).
  Future<void> deleteEvent(
    String eventId, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  });

  /// Marks an event as ignored or active.
  Future<void> setEventIgnored(String eventId, {required bool isIgnored});

  /// Reads persistent enrichment metadata for a native event.
  Future<EventExtension?> getEventExtension(
    String nativeCalendarId,
    String nativeEventId,
  );

  /// Persists Honor/Ok-Agenda enrichment metadata (`priority`, `emoji`,
  /// `imagePath`, `eventType`) for a native event.
  Future<void> saveEventExtension(EventExtension extension);

  /// Synchronizes native calendars and events in `[rangeStart, rangeEnd]`,
  /// reconciling `event_extensions` and cleaning up vanished orphans.
  Future<NativeSyncResult> syncNativeCalendars(
    DateTime rangeStart,
    DateTime rangeEnd,
  );

  /// Watches the unified list of [CalendarItem]s (expanded events, tasks,
  /// note reminders, holidays, and contact birthdays) over `[rangeStart, rangeEnd]`.
  Stream<List<CalendarItem>> watchCalendarItems(
    DateTime rangeStart,
    DateTime rangeEnd, {
    CalendarItemsFilter filter = const CalendarItemsFilter(),
  });
}
