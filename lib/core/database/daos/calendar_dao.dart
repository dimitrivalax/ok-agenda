// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/tables/tables.dart';

part 'calendar_dao.g.dart';

/// Reactive DAO for calendars, events, native event extensions, and reminders.
@DriftAccessor(tables: [LocalCalendars, Events, EventExtensions, Reminders])
class CalendarDao extends DatabaseAccessor<AppDatabase>
    with _$CalendarDaoMixin {
  CalendarDao(super.db);

  // ---------------------------------------------------------------------------
  // Local calendars
  // ---------------------------------------------------------------------------

  Stream<List<LocalCalendarRow>> watchCalendars() {
    return (select(localCalendars)..orderBy([
          (t) => OrderingTerm(expression: t.isDefault, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.name),
        ]))
        .watch();
  }

  Stream<List<LocalCalendarRow>> watchVisibleCalendars() {
    return (select(localCalendars)
          ..where((t) => t.isVisible.equals(true))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.isDefault, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.name),
          ]))
        .watch();
  }

  Future<List<LocalCalendarRow>> getCalendars() {
    return (select(localCalendars)..orderBy([
          (t) => OrderingTerm(expression: t.isDefault, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.name),
        ]))
        .get();
  }

  Future<LocalCalendarRow?> getCalendarById(String id) {
    return (select(
      localCalendars,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertCalendar(LocalCalendarsCompanion entry) {
    return into(localCalendars).insertOnConflictUpdate(entry);
  }

  Future<int> deleteCalendar(String id) {
    return (delete(localCalendars)..where((t) => t.id.equals(id))).go();
  }

  Future<int> setCalendarVisibility(String id, {required bool isVisible}) {
    return (update(localCalendars)..where((t) => t.id.equals(id))).write(
      LocalCalendarsCompanion(isVisible: Value(isVisible)),
    );
  }

  Future<int> setCalendarReadOnly(String id, {required bool isReadOnly}) {
    return (update(localCalendars)..where((t) => t.id.equals(id))).write(
      LocalCalendarsCompanion(isReadOnly: Value(isReadOnly)),
    );
  }

  // ---------------------------------------------------------------------------
  // Events
  // ---------------------------------------------------------------------------

  /// Watches events overlapping `[rangeStartMs, rangeEndMs]` or recurring events
  /// starting on or before [rangeEndMs].
  Stream<List<EventRow>> watchEventsInRange(
    int rangeStartMs,
    int rangeEndMs, {
    bool includeDeleted = false,
    bool includeIgnored = true,
  }) {
    final query = select(events)
      ..where((t) {
        final overlapsRange =
            t.startAt.isSmallerOrEqualValue(rangeEndMs) &
            t.endAt.isBiggerOrEqualValue(rangeStartMs);
        final recurringCandidate =
            t.rrule.isNotNull() & t.startAt.isSmallerOrEqualValue(rangeEndMs);
        Expression<bool> predicate = overlapsRange | recurringCandidate;
        if (!includeDeleted) {
          predicate = predicate & t.isDeleted.equals(false);
        }
        if (!includeIgnored) {
          predicate = predicate & t.isIgnored.equals(false);
        }
        return predicate;
      })
      ..orderBy([
        (t) => OrderingTerm(expression: t.startAt),
        (t) => OrderingTerm(expression: t.title),
      ]);
    return query.watch();
  }

  Stream<List<EventRow>> watchEventsByCalendar(String calendarId) {
    return (select(events)
          ..where(
            (t) => t.calendarId.equals(calendarId) & t.isDeleted.equals(false),
          )
          ..orderBy([(t) => OrderingTerm(expression: t.startAt)]))
        .watch();
  }

  Stream<EventRow?> watchEventById(String id) {
    return (select(events)..where((t) => t.id.equals(id))).watch().map(
      (rows) => rows.isEmpty ? null : rows.single,
    );
  }

  Future<EventRow?> getEventById(String id) {
    return (select(events)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<EventRow?> getEventByNativeId(
    String calendarId,
    String nativeEventId,
  ) {
    return (select(events)..where(
          (t) =>
              t.calendarId.equals(calendarId) &
              t.nativeEventId.equals(nativeEventId),
        ))
        .getSingleOrNull();
  }

  Future<List<EventRow>> getEventsForCalendar(
    String calendarId, {
    bool includeDeleted = false,
  }) {
    final query = select(events)
      ..where((t) {
        Expression<bool> predicate = t.calendarId.equals(calendarId);
        if (!includeDeleted) {
          predicate = predicate & t.isDeleted.equals(false);
        }
        return predicate;
      })
      ..orderBy([(t) => OrderingTerm(expression: t.startAt)]);
    return query.get();
  }

  Future<List<EventRow>> getAllActiveEvents({bool includeIgnored = false}) {
    final query = select(events)
      ..where((t) {
        Expression<bool> predicate = t.isDeleted.equals(false);
        if (!includeIgnored) {
          predicate = predicate & t.isIgnored.equals(false);
        }
        return predicate;
      })
      ..orderBy([(t) => OrderingTerm(expression: t.startAt)]);
    return query.get();
  }

  Future<List<EventExtensionRow>> getAllEventExtensions() {
    return select(eventExtensions).get();
  }

  Future<List<ReminderRow>> getAllReminders() {
    return select(reminders).get();
  }

  Future<void> upsertEvent(EventsCompanion entry) {
    return into(events).insertOnConflictUpdate(entry);
  }

  Future<int> softDeleteEvent(String id, int updatedAtMs) {
    return (update(events)..where((t) => t.id.equals(id))).write(
      EventsCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(updatedAtMs),
      ),
    );
  }

  Future<int> deleteEvent(String id) {
    return (delete(events)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Event extensions (native enrichment metadata)
  // ---------------------------------------------------------------------------

  Stream<EventExtensionRow?> watchEventExtension(String nativeKey) {
    return (select(eventExtensions)
          ..where((t) => t.nativeKey.equals(nativeKey)))
        .watch()
        .map((rows) => rows.isEmpty ? null : rows.single);
  }

  Future<EventExtensionRow?> getEventExtension(String nativeKey) {
    return (select(
      eventExtensions,
    )..where((t) => t.nativeKey.equals(nativeKey))).getSingleOrNull();
  }

  Future<void> upsertEventExtension(EventExtensionsCompanion entry) {
    return into(eventExtensions).insertOnConflictUpdate(entry);
  }

  Future<int> deleteEventExtension(String nativeKey) {
    return (delete(
      eventExtensions,
    )..where((t) => t.nativeKey.equals(nativeKey))).go();
  }

  // ---------------------------------------------------------------------------
  // Reminders
  // ---------------------------------------------------------------------------

  Stream<List<ReminderRow>> watchRemindersForEvent(String eventId) {
    return (select(reminders)
          ..where((t) => t.eventId.equals(eventId))
          ..orderBy([(t) => OrderingTerm(expression: t.minutesBefore)]))
        .watch();
  }

  Future<List<ReminderRow>> getRemindersForEvent(String eventId) {
    return (select(reminders)
          ..where((t) => t.eventId.equals(eventId))
          ..orderBy([(t) => OrderingTerm(expression: t.minutesBefore)]))
        .get();
  }

  Future<void> upsertReminder(RemindersCompanion entry) {
    return into(reminders).insertOnConflictUpdate(entry);
  }

  Future<void> replaceRemindersForEvent(
    String eventId,
    List<RemindersCompanion> entries,
  ) {
    return transaction(() async {
      await (delete(reminders)..where((t) => t.eventId.equals(eventId))).go();
      if (entries.isNotEmpty) {
        await batch((b) {
          b.insertAllOnConflictUpdate(reminders, entries);
        });
      }
    });
  }

  Future<int> deleteRemindersForEvent(String eventId) {
    return (delete(reminders)..where((t) => t.eventId.equals(eventId))).go();
  }
}
