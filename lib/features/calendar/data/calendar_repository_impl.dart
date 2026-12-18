// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/daos/calendar_dao.dart';
import 'package:ok_agenda/core/database/daos/note_dao.dart';
import 'package:ok_agenda/core/database/daos/task_dao.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/features/calendar/data/calendar_mappers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/holiday_service.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:uuid/uuid.dart';

/// Callback invoked when local reminder notifications need to be canceled.
typedef CancelNotificationsCallback = Future<void> Function(
  List<int> notificationIds,
);

/// Callback invoked when local scheduleable entities change.
typedef RescheduleNotificationsCallback = Future<void> Function();

/// Hybrid Drift + Native OS implementation of [CalendarRepository] (`ADR-0003`).
final class CalendarRepositoryImpl implements CalendarRepository {
  CalendarRepositoryImpl({
    required this._calendarDao,
    required this._taskDao,
    required this._noteDao,
    required this._nativeCalendarGateway,
    required this._contactsGateway,
    required this._rruleEngine,
    required this._holidayService,
    required this._clock,
    this._birthdayProjector = const ContactBirthdayProjector(),
    this._orphanedAttachmentCleaner,
    this._onCancelNotifications,
    this._onScheduleChanged,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  static const int _defaultNoteCalendarColorHex = 0xFFF59E0B;

  final CalendarDao _calendarDao;
  final TaskDao _taskDao;
  final NoteDao _noteDao;
  final NativeCalendarGateway _nativeCalendarGateway;
  final ContactsGateway _contactsGateway;
  final RruleEngine _rruleEngine;
  final HolidayService _holidayService;
  final Clock _clock;
  final ContactBirthdayProjector _birthdayProjector;
  final OrphanedAttachmentCleaner? _orphanedAttachmentCleaner;
  final CancelNotificationsCallback? _onCancelNotifications;
  final RescheduleNotificationsCallback? _onScheduleChanged;
  final Uuid _uuid;

  // ---------------------------------------------------------------------------
  // Calendars
  // ---------------------------------------------------------------------------

  @override
  Stream<List<CalendarAccount>> watchCalendars() {
    return _calendarDao.watchCalendars().map(
      (rows) => rows.map(CalendarMappers.calendarFromRow).toList(),
    );
  }

  @override
  Future<List<CalendarAccount>> getCalendars() async {
    final rows = await _calendarDao.getCalendars();
    return rows.map(CalendarMappers.calendarFromRow).toList();
  }

  @override
  Future<void> setCalendarVisibility(
    String calendarId, {
    required bool isVisible,
  }) async {
    await _calendarDao.setCalendarVisibility(calendarId, isVisible: isVisible);
  }

  @override
  Future<void> upsertLocalCalendar(CalendarAccount calendar) {
    return _calendarDao.upsertCalendar(
      CalendarMappers.calendarToCompanion(calendar),
    );
  }

  @override
  Future<void> deleteLocalCalendar(String calendarId) async {
    if (calendarId == DatabaseDefaults.defaultCalendarId) {
      return;
    }
    await _calendarDao.deleteCalendar(calendarId);
  }

  // ---------------------------------------------------------------------------
  // Events CRUD & recurring series mutation
  // ---------------------------------------------------------------------------

  @override
  Stream<List<CalendarEvent>> watchEventsInRange(
    DateTime rangeStart,
    DateTime rangeEnd, {
    bool includeIgnored = true,
  }) {
    final startMs = rangeStart.toUtc().millisecondsSinceEpoch;
    final endMs = rangeEnd.toUtc().millisecondsSinceEpoch;
    return _calendarDao
        .watchEventsInRange(startMs, endMs, includeIgnored: includeIgnored)
        .asyncMap(_hydrateEventRows);
  }

  @override
  Stream<CalendarEvent?> watchEventById(String id) {
    return _calendarDao.watchEventById(id).asyncMap((row) async {
      if (row == null || row.isDeleted) {
        return null;
      }
      final reminders = await _calendarDao.getRemindersForEvent(row.id);
      return CalendarMappers.eventFromRow(
        row,
        reminders: reminders.map(CalendarMappers.reminderFromRow).toList(),
      );
    });
  }

  @override
  Future<CalendarEvent?> getEventById(String id) async {
    final row = await _calendarDao.getEventById(id);
    if (row == null || row.isDeleted) {
      return null;
    }
    final reminders = await _calendarDao.getRemindersForEvent(row.id);
    return CalendarMappers.eventFromRow(
      row,
      reminders: reminders.map(CalendarMappers.reminderFromRow).toList(),
    );
  }

  @override
  Future<CalendarEvent> saveEvent(CalendarEvent event) async {
    final nowUtc = _clock.now().toUtc();
    final calendar = await _calendarDao.getCalendarById(event.calendarId);
    final isNativeCalendar =
        calendar != null &&
        calendar.sourceType == DatabaseDefaults.sourceTypeNative &&
        calendar.nativeCalendarId != null;

    if (isNativeCalendar) {
      final nativeCalendarId = calendar.nativeCalendarId!;
      final input = NativeEventUpsertInput(
        nativeCalendarId: nativeCalendarId,
        title: event.title,
        startAt: event.startAt.toUtc(),
        endAt: event.endAt.toUtc(),
        isAllDay: event.isAllDay,
        description: event.description,
        location: event.location,
        timezoneId: event.timezoneId,
        rrule: event.rrule,
        reminderMinutes: event.reminders.map((r) => r.minutesBefore).toList(),
      );

      String nativeEventId;
      if (event.nativeEventId == null || event.nativeEventId!.isEmpty) {
        nativeEventId = await _nativeCalendarGateway.createEvent(input);
      } else {
        nativeEventId = event.nativeEventId!;
        await _nativeCalendarGateway.updateEvent(nativeEventId, input);
      }

      final nativeKey = EventExtension.buildNativeKey(
        nativeCalendarId,
        nativeEventId,
      );
      final extension = EventExtension(
        nativeKey: nativeKey,
        eventType: event.eventType,
        emoji: event.emoji,
        priority: event.priority,
        imagePath: event.imagePath,
        updatedAt: nowUtc,
      );
      if (extension.hasEnrichment) {
        await saveEventExtension(extension);
      } else {
        await _calendarDao.deleteEventExtension(nativeKey);
      }

      final savedEvent = event.copyWith(
        nativeEventId: nativeEventId,
        reminders: const <EventReminder>[],
        isDeleted: false,
        updatedAt: nowUtc,
      );
      await _calendarDao.upsertEvent(
        CalendarMappers.eventToCompanion(savedEvent),
      );
      return savedEvent;
    }

    // Local event: persist in Drift + reminders + trigger local notification sync.
    final previousReminders = await _calendarDao.getRemindersForEvent(event.id);
    final savedEvent = event.copyWith(isDeleted: false, updatedAt: nowUtc);
    await _calendarDao.upsertEvent(
      CalendarMappers.eventToCompanion(savedEvent),
    );
    await _calendarDao.replaceRemindersForEvent(
      savedEvent.id,
      savedEvent.reminders
          .map(
            (r) => CalendarMappers.reminderToCompanion(
              r.copyWith(eventId: savedEvent.id),
            ),
          )
          .toList(),
    );

    final newIds = savedEvent.reminders.map((r) => r.notificationId).toSet();
    final removedNotificationIds = previousReminders
        .map((r) => r.notificationId)
        .where((id) => !newIds.contains(id))
        .toList();
    if (removedNotificationIds.isNotEmpty) {
      await _onCancelNotifications?.call(removedNotificationIds);
    }
    await _onScheduleChanged?.call();

    return savedEvent;
  }

  @override
  Future<void> updateRecurringEvent({
    required CalendarEvent series,
    required DateTime occurrenceStart,
    required CalendarEvent modifiedEvent,
    required RecurrenceEditScope scope,
  }) async {
    final calendar = await _calendarDao.getCalendarById(series.calendarId);
    final isNativeCalendar =
        calendar != null &&
        calendar.sourceType == DatabaseDefaults.sourceTypeNative &&
        calendar.nativeCalendarId != null &&
        series.nativeEventId != null;

    if (isNativeCalendar) {
      final nativeCalendarId = calendar.nativeCalendarId!;
      final input = NativeEventUpsertInput(
        nativeCalendarId: nativeCalendarId,
        title: modifiedEvent.title,
        startAt: modifiedEvent.startAt.toUtc(),
        endAt: modifiedEvent.endAt.toUtc(),
        isAllDay: modifiedEvent.isAllDay,
        description: modifiedEvent.description,
        location: modifiedEvent.location,
        timezoneId: modifiedEvent.timezoneId,
        rrule: modifiedEvent.rrule,
        reminderMinutes: modifiedEvent.reminders
            .map((r) => r.minutesBefore)
            .toList(),
      );
      await _nativeCalendarGateway.updateEvent(
        series.nativeEventId!,
        input,
        scope: scope,
        occurrenceStart: occurrenceStart,
      );
      final nativeKey = EventExtension.buildNativeKey(
        nativeCalendarId,
        series.nativeEventId!,
      );
      final extension = EventExtension(
        nativeKey: nativeKey,
        eventType: modifiedEvent.eventType,
        emoji: modifiedEvent.emoji,
        priority: modifiedEvent.priority,
        imagePath: modifiedEvent.imagePath,
        updatedAt: _clock.now().toUtc(),
      );
      if (extension.hasEnrichment) {
        await saveEventExtension(extension);
      }
      if (scope == RecurrenceEditScope.allEvents) {
        await _calendarDao.upsertEvent(
          CalendarMappers.eventToCompanion(
            modifiedEvent.copyWith(
              id: series.id,
              nativeEventId: series.nativeEventId,
              updatedAt: _clock.now().toUtc(),
            ),
          ),
        );
      }
      return;
    }

    switch (scope) {
      case RecurrenceEditScope.allEvents:
        await saveEvent(modifiedEvent.copyWith(id: series.id));
      case RecurrenceEditScope.thisOnly:
        final split = _rruleEngine.splitThisOccurrence(
          series: series,
          occurrenceStart: occurrenceStart,
          modifiedOccurrence: modifiedEvent,
          detachedEventId: _uuid.v4(),
        );
        await saveEvent(split.updatedSeries);
        await saveEvent(split.detachedEvent);
      case RecurrenceEditScope.thisAndFollowing:
        final split = _rruleEngine.splitThisAndFollowing(
          series: series,
          splitOccurrenceStart: occurrenceStart,
          modifiedFromHere: modifiedEvent,
          newSeriesId: _uuid.v4(),
        );
        if (split.updatedParentSeries != null) {
          await saveEvent(split.updatedParentSeries!);
        }
        await saveEvent(split.newSeries);
    }
  }

  @override
  Future<void> deleteEvent(
    String eventId, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  }) async {
    final existing = await getEventById(eventId);
    if (existing == null) {
      return;
    }

    final calendar = await _calendarDao.getCalendarById(existing.calendarId);
    final isNativeCalendar =
        calendar != null &&
        calendar.sourceType == DatabaseDefaults.sourceTypeNative &&
        calendar.nativeCalendarId != null &&
        existing.nativeEventId != null;

    if (isNativeCalendar) {
      await _nativeCalendarGateway.deleteEvent(
        existing.nativeEventId!,
        scope: scope,
        occurrenceStart: occurrenceStart,
      );
      if (scope == RecurrenceEditScope.allEvents) {
        final nowMs = _clock.now().toUtc().millisecondsSinceEpoch;
        await _calendarDao.softDeleteEvent(existing.id, nowMs);
        final nativeKey = EventExtension.buildNativeKey(
          calendar.nativeCalendarId!,
          existing.nativeEventId!,
        );
        final ext = await _calendarDao.getEventExtension(nativeKey);
        if (ext?.imagePath != null && ext!.imagePath!.isNotEmpty) {
          await _orphanedAttachmentCleaner?.call(ext.imagePath!);
        }
        await _calendarDao.deleteEventExtension(nativeKey);
      } else if (scope == RecurrenceEditScope.thisOnly &&
          occurrenceStart != null) {
        final updated = _rruleEngine.excludeOccurrence(
          existing,
          occurrenceStart,
        );
        await _calendarDao.upsertEvent(
          CalendarMappers.eventToCompanion(
            updated.copyWith(updatedAt: _clock.now().toUtc()),
          ),
        );
      } else if (scope == RecurrenceEditScope.thisAndFollowing &&
          occurrenceStart != null) {
        final truncated = _rruleEngine.truncateSeriesBefore(
          existing,
          occurrenceStart,
        );
        if (truncated == null) {
          await _calendarDao.softDeleteEvent(
            existing.id,
            _clock.now().toUtc().millisecondsSinceEpoch,
          );
        } else {
          await _calendarDao.upsertEvent(
            CalendarMappers.eventToCompanion(
              truncated.copyWith(updatedAt: _clock.now().toUtc()),
            ),
          );
        }
      }
      return;
    }

    // Local event deletion.
    if (existing.isRecurring && occurrenceStart != null) {
      if (scope == RecurrenceEditScope.thisOnly) {
        final updated = _rruleEngine.excludeOccurrence(
          existing,
          occurrenceStart,
        );
        await saveEvent(updated);
        return;
      }
      if (scope == RecurrenceEditScope.thisAndFollowing) {
        final truncated = _rruleEngine.truncateSeriesBefore(
          existing,
          occurrenceStart,
        );
        if (truncated != null) {
          await saveEvent(truncated);
          return;
        }
      }
    }

    final reminderNotificationIds = existing.reminders
        .map((r) => r.notificationId)
        .toList();
    if (reminderNotificationIds.isNotEmpty) {
      await _onCancelNotifications?.call(reminderNotificationIds);
    }
    if (existing.imagePath != null && existing.imagePath!.isNotEmpty) {
      await _orphanedAttachmentCleaner?.call(existing.imagePath!);
    }
    await _calendarDao.deleteEvent(existing.id);
    await _onScheduleChanged?.call();
  }

  @override
  Future<void> setEventIgnored(
    String eventId, {
    required bool isIgnored,
  }) async {
    final existing = await getEventById(eventId);
    if (existing == null) {
      return;
    }
    final updated = existing.copyWith(
      isIgnored: isIgnored,
      updatedAt: _clock.now().toUtc(),
    );
    await _calendarDao.upsertEvent(CalendarMappers.eventToCompanion(updated));
    if (isIgnored && existing.reminders.isNotEmpty) {
      await _onCancelNotifications?.call(
        existing.reminders.map((r) => r.notificationId).toList(),
      );
    }
    await _onScheduleChanged?.call();
  }

  // ---------------------------------------------------------------------------
  // Event extensions (native enrichment metadata)
  // ---------------------------------------------------------------------------

  @override
  Future<EventExtension?> getEventExtension(
    String nativeCalendarId,
    String nativeEventId,
  ) async {
    final nativeKey = EventExtension.buildNativeKey(
      nativeCalendarId,
      nativeEventId,
    );
    final row = await _calendarDao.getEventExtension(nativeKey);
    return row == null ? null : CalendarMappers.extensionFromRow(row);
  }

  @override
  Future<void> saveEventExtension(EventExtension extension) async {
    await _calendarDao.upsertEventExtension(
      CalendarMappers.extensionToCompanion(extension),
    );
    // Reflect enrichment immediately on any cached mirror event row.
    final separator = extension.nativeKey.indexOf('::');
    if (separator > 0) {
      final nativeCalendarId = extension.nativeKey.substring(0, separator);
      final nativeEventId = extension.nativeKey.substring(separator + 2);
      final localCalendarId = CalendarAccount.buildNativeLocalId(
        nativeCalendarId,
      );
      final cachedRow = await _calendarDao.getEventByNativeId(
        localCalendarId,
        nativeEventId,
      );
      if (cachedRow != null && !cachedRow.isDeleted) {
        final merged = CalendarMappers.eventFromRow(cachedRow).copyWith(
          eventType: extension.eventType,
          emoji: extension.emoji,
          priority: extension.priority,
          imagePath: extension.imagePath,
          updatedAt: extension.updatedAt,
        );
        await _calendarDao.upsertEvent(
          CalendarMappers.eventToCompanion(merged),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Hybrid native synchronization & reconciliation (`ADR-0003`)
  // ---------------------------------------------------------------------------

  @override
  Future<NativeSyncResult> syncNativeCalendars(
    DateTime rangeStart,
    DateTime rangeEnd,
  ) async {
    final nowUtc = _clock.now().toUtc();
    final nowMs = nowUtc.millisecondsSinceEpoch;

    bool permitted;
    try {
      permitted = await _nativeCalendarGateway.hasPermissions();
    } catch (_) {
      permitted = false;
    }

    if (!permitted) {
      // Keep cached native events readable (read-only) while local calendars
      // remain 100% writable (`01-ARCHITECTURE-TECHNIQUE.md` section 5).
      final existingCalendars = await _calendarDao.getCalendars();
      for (final cal in existingCalendars) {
        if (cal.sourceType == DatabaseDefaults.sourceTypeNative &&
            !cal.isReadOnly) {
          await _calendarDao.setCalendarReadOnly(cal.id, isReadOnly: true);
        }
      }
      return const NativeSyncResult.permissionDenied();
    }

    try {
      final nativeCalendars = await _nativeCalendarGateway.listCalendars();
      final existingCalendars = await _calendarDao.getCalendars();
      final existingById = <String, LocalCalendarRow>{
        for (final row in existingCalendars) row.id: row,
      };

      final activeNativeLocalIds = <String>{};
      for (final nativeCal in nativeCalendars) {
        final localId = CalendarAccount.buildNativeLocalId(
          nativeCal.nativeCalendarId,
        );
        activeNativeLocalIds.add(localId);
        final existing = existingById[localId];
        await _calendarDao.upsertCalendar(
          LocalCalendarsCompanion(
            id: Value(localId),
            name: Value(nativeCal.name),
            colorHex: Value(nativeCal.colorHex),
            sourceType: const Value(DatabaseDefaults.sourceTypeNative),
            nativeCalendarId: Value(nativeCal.nativeCalendarId),
            accountName: Value(nativeCal.accountName),
            isVisible: Value(existing?.isVisible ?? true),
            isDefault: Value(existing?.isDefault ?? false),
            isReadOnly: Value(nativeCal.isReadOnly),
            createdAt: Value(existing?.createdAt ?? nowMs),
          ),
        );
      }

      final cleanedImagePaths = <String>[];
      var orphansRemoved = 0;

      // Reconcile native calendars that disappeared from the OS.
      for (final existing in existingCalendars) {
        if (existing.sourceType != DatabaseDefaults.sourceTypeNative) {
          continue;
        }
        if (activeNativeLocalIds.contains(existing.id)) {
          continue;
        }
        final vanishedEvents = await _calendarDao.getEventsForCalendar(
          existing.id,
        );
        for (final row in vanishedEvents) {
          if (existing.nativeCalendarId != null && row.nativeEventId != null) {
            final cleaned = await _cleanupOrphanExtension(
              existing.nativeCalendarId!,
              row.nativeEventId!,
            );
            if (cleaned != null) {
              cleanedImagePaths.add(cleaned);
            }
          }
          await _calendarDao.softDeleteEvent(row.id, nowMs);
          orphansRemoved++;
        }
        await _calendarDao.deleteCalendar(existing.id);
      }

      // Fetch native events in [rangeStart, rangeEnd] and merge with `event_extensions`.
      final nativeCalendarIds = nativeCalendars
          .map((c) => c.nativeCalendarId)
          .toList();
      final fetchedEvents = nativeCalendarIds.isEmpty
          ? const <NativeCalendarEventData>[]
          : await _nativeCalendarGateway.fetchEvents(
              rangeStart,
              rangeEnd,
              calendarIds: nativeCalendarIds,
            );

      final extensions = await _calendarDao.getAllEventExtensions();
      final extensionsByKey = <String, EventExtensionRow>{
        for (final ext in extensions) ext.nativeKey: ext,
      };

      final seenKeys = <String>{};
      var eventsUpserted = 0;

      for (final nativeEvent in fetchedEvents) {
        final localCalendarId = CalendarAccount.buildNativeLocalId(
          nativeEvent.nativeCalendarId,
        );
        if (!activeNativeLocalIds.contains(localCalendarId)) {
          continue;
        }

        final nativeKey = EventExtension.buildNativeKey(
          nativeEvent.nativeCalendarId,
          nativeEvent.nativeEventId,
        );
        seenKeys.add(nativeKey);

        final existingRow = await _calendarDao.getEventByNativeId(
          localCalendarId,
          nativeEvent.nativeEventId,
        );
        final extension = extensionsByKey[nativeKey];

        final mergedEvent = CalendarEvent(
          id: existingRow?.id ?? _uuid.v4(),
          calendarId: localCalendarId,
          nativeEventId: nativeEvent.nativeEventId,
          eventType: extension != null
              ? CalendarEventType.fromStorage(extension.eventType)
              : CalendarEventType.defaultEvent,
          title: nativeEvent.title,
          emoji: extension?.emoji,
          description: nativeEvent.description,
          location: nativeEvent.location,
          isAllDay: nativeEvent.isAllDay,
          startAt: nativeEvent.startAt.toUtc(),
          endAt: nativeEvent.endAt.toUtc(),
          timezoneId: nativeEvent.timezoneId,
          rrule: nativeEvent.rrule,
          exdates: existingRow != null
              ? CalendarMappers.decodeExdates(existingRow.exdatesJson)
              : const <String>[],
          priority: extension != null
              ? EventPriority.fromStorage(extension.priority)
              : EventPriority.medium,
          imagePath: extension?.imagePath,
          attendees: nativeEvent.attendees,
          isIgnored:
              nativeEvent.isDeclined || (existingRow?.isIgnored ?? false),
          isDeleted: false,
          updatedAt: nowUtc,
        );

        await _calendarDao.upsertEvent(
          CalendarMappers.eventToCompanion(mergedEvent),
        );
        eventsUpserted++;
      }

      // Clean up externally deleted native events within [rangeStart, rangeEnd].
      final rangeStartUtc = rangeStart.toUtc();
      final rangeEndUtc = rangeEnd.toUtc();
      for (final nativeCal in nativeCalendars) {
        final localCalendarId = CalendarAccount.buildNativeLocalId(
          nativeCal.nativeCalendarId,
        );
        final cachedRows = await _calendarDao.getEventsForCalendar(
          localCalendarId,
        );
        for (final row in cachedRows) {
          final nativeEventId = row.nativeEventId;
          if (nativeEventId == null) {
            continue;
          }
          final nativeKey = EventExtension.buildNativeKey(
            nativeCal.nativeCalendarId,
            nativeEventId,
          );
          if (seenKeys.contains(nativeKey)) {
            continue;
          }

          final cachedEvent = CalendarMappers.eventFromRow(row);
          final overlapsSyncedWindow = _rruleEngine
              .expand(cachedEvent, rangeStartUtc, rangeEndUtc)
              .isNotEmpty;
          if (!overlapsSyncedWindow) {
            continue;
          }

          await _calendarDao.softDeleteEvent(row.id, nowMs);
          final cleaned = await _cleanupOrphanExtension(
            nativeCal.nativeCalendarId,
            nativeEventId,
          );
          if (cleaned != null) {
            cleanedImagePaths.add(cleaned);
          }
          orphansRemoved++;
        }
      }

      return NativeSyncResult(
        status: NativeSyncStatus.synced,
        calendarsSynced: nativeCalendars.length,
        eventsUpserted: eventsUpserted,
        orphansRemoved: orphansRemoved,
        cleanedImagePaths: cleanedImagePaths,
      );
    } catch (error) {
      return NativeSyncResult(
        status: NativeSyncStatus.error,
        errorMessage: error.toString(),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Unified CalendarItem reactive stream
  // ---------------------------------------------------------------------------

  @override
  Stream<List<CalendarItem>> watchCalendarItems(
    DateTime rangeStart,
    DateTime rangeEnd, {
    CalendarItemsFilter filter = const CalendarItemsFilter(),
  }) {
    final rangeStartUtc = rangeStart.toUtc();
    final rangeEndUtc = rangeEnd.toUtc();
    final startMs = rangeStartUtc.millisecondsSinceEpoch;
    final endMs = rangeEndUtc.millisecondsSinceEpoch;

    late final StreamController<List<CalendarItem>> controller;
    final subscriptions = <StreamSubscription<Object?>>[];

    List<LocalCalendarRow>? latestCalendars;
    List<EventRow>? latestEvents;
    List<TaskRow>? latestTasks;
    List<TaskListRow>? latestTaskLists;
    List<NoteRow>? latestNotes;
    List<NoteFolderRow>? latestNoteFolders;
    List<ContactBirthday> latestBirthdays = const <ContactBirthday>[];
    var birthdaysLoaded = !filter.showContactBirthdays;

    final holidayItems = filter.showHolidays
        ? _holidayService.getHolidayItemsInRange(
            rangeStartUtc,
            rangeEndUtc,
            countryCode: filter.holidayCountryCode,
            regionCode: filter.holidayRegionCode,
          )
        : const <HolidayCalendarItem>[];

    void emitIfReady() {
      if (controller.isClosed) {
        return;
      }
      if (latestCalendars == null || latestEvents == null) {
        return;
      }
      if (filter.showTasks &&
          (latestTasks == null || latestTaskLists == null)) {
        return;
      }
      if (filter.showNotes &&
          (latestNotes == null || latestNoteFolders == null)) {
        return;
      }
      if (!birthdaysLoaded) {
        return;
      }

      final items = _buildUnifiedItems(
        rangeStartUtc: rangeStartUtc,
        rangeEndUtc: rangeEndUtc,
        filter: filter,
        calendars: latestCalendars!,
        events: latestEvents!,
        tasks: latestTasks ?? const <TaskRow>[],
        taskLists: latestTaskLists ?? const <TaskListRow>[],
        notes: latestNotes ?? const <NoteRow>[],
        noteFolders: latestNoteFolders ?? const <NoteFolderRow>[],
        holidays: holidayItems,
        birthdays: latestBirthdays,
      );
      controller.add(items);
    }

    controller = StreamController<List<CalendarItem>>(
      onListen: () {
        subscriptions.add(
          _calendarDao.watchCalendars().listen((rows) {
            latestCalendars = rows;
            emitIfReady();
          }, onError: controller.addError),
        );

        subscriptions.add(
          _calendarDao
              .watchEventsInRange(
                startMs,
                endMs,
                includeIgnored: filter.showIgnoredEvents,
              )
              .listen((rows) {
                latestEvents = rows;
                emitIfReady();
              }, onError: controller.addError),
        );

        if (filter.showTasks) {
          subscriptions.add(
            _taskDao.watchTasksInRange(startMs, endMs).listen((rows) {
              latestTasks = rows;
              emitIfReady();
            }, onError: controller.addError),
          );
          subscriptions.add(
            _taskDao.watchTaskLists().listen((rows) {
              latestTaskLists = rows;
              emitIfReady();
            }, onError: controller.addError),
          );
        }

        if (filter.showNotes) {
          subscriptions.add(
            _noteDao.watchCalendarNotesInRange(startMs, endMs).listen((rows) {
              latestNotes = rows;
              emitIfReady();
            }, onError: controller.addError),
          );
          subscriptions.add(
            _noteDao.watchFolders().listen((rows) {
              latestNoteFolders = rows;
              emitIfReady();
            }, onError: controller.addError),
          );
        }

        if (filter.showContactBirthdays) {
          unawaited(
            _contactsGateway
                .fetchBirthdays()
                .then((birthdays) {
                  latestBirthdays = birthdays;
                  birthdaysLoaded = true;
                  emitIfReady();
                })
                .catchError((Object _) {
                  latestBirthdays = const <ContactBirthday>[];
                  birthdaysLoaded = true;
                  emitIfReady();
                }),
          );
        }
      },
      onCancel: () async {
        for (final sub in subscriptions) {
          await sub.cancel();
        }
        subscriptions.clear();
        await controller.close();
      },
    );

    return controller.stream;
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<List<CalendarEvent>> _hydrateEventRows(List<EventRow> rows) async {
    if (rows.isEmpty) {
      return const <CalendarEvent>[];
    }
    final allReminders = await _calendarDao.getAllReminders();
    final remindersByEvent = <String, List<EventReminder>>{};
    for (final row in allReminders) {
      remindersByEvent
          .putIfAbsent(row.eventId, () => <EventReminder>[])
          .add(CalendarMappers.reminderFromRow(row));
    }
    return rows
        .map(
          (row) => CalendarMappers.eventFromRow(
            row,
            reminders: remindersByEvent[row.id] ?? const <EventReminder>[],
          ),
        )
        .toList();
  }

  Future<String?> _cleanupOrphanExtension(
    String nativeCalendarId,
    String nativeEventId,
  ) async {
    final nativeKey = EventExtension.buildNativeKey(
      nativeCalendarId,
      nativeEventId,
    );
    final ext = await _calendarDao.getEventExtension(nativeKey);
    String? cleanedPath;
    if (ext != null) {
      if (ext.imagePath != null && ext.imagePath!.isNotEmpty) {
        cleanedPath = ext.imagePath;
        await _orphanedAttachmentCleaner?.call(ext.imagePath!);
      }
      await _calendarDao.deleteEventExtension(nativeKey);
    }
    return cleanedPath;
  }

  List<CalendarItem> _buildUnifiedItems({
    required DateTime rangeStartUtc,
    required DateTime rangeEndUtc,
    required CalendarItemsFilter filter,
    required List<LocalCalendarRow> calendars,
    required List<EventRow> events,
    required List<TaskRow> tasks,
    required List<TaskListRow> taskLists,
    required List<NoteRow> notes,
    required List<NoteFolderRow> noteFolders,
    required List<HolidayCalendarItem> holidays,
    required List<ContactBirthday> birthdays,
  }) {
    final calendarsById = <String, LocalCalendarRow>{
      for (final cal in calendars) cal.id: cal,
    };
    final visibleIds =
        filter.visibleCalendarIds ??
        calendars.where((c) => c.isVisible).map((c) => c.id).toSet();

    final items = <CalendarItem>[];

    // 1. Expanded local & native events.
    for (final row in events) {
      if (!visibleIds.contains(row.calendarId)) {
        continue;
      }
      final cal = calendarsById[row.calendarId];
      final event = CalendarMappers.eventFromRow(row);
      final occurrences = _rruleEngine.expand(
        event,
        rangeStartUtc,
        rangeEndUtc,
      );
      for (final occurrence in occurrences) {
        items.add(
          EventCalendarItem.fromOccurrence(
            event: event,
            occurrenceStartAt: occurrence.startAt,
            occurrenceEndAt: occurrence.endAt,
            colorHex: cal?.colorHex ?? DatabaseDefaults.defaultCalendarColorHex,
            isNativeCalendar:
                cal?.sourceType == DatabaseDefaults.sourceTypeNative,
            calendarName: cal?.name ?? '',
          ),
        );
      }
    }

    // 2. Tasks with dueAt in range.
    if (filter.showTasks) {
      final listColorById = <String, int>{
        for (final list in taskLists) list.id: list.colorHex,
      };
      for (final task in tasks) {
        final dueMs = task.dueAt;
        if (dueMs == null) {
          continue;
        }
        final start = DateTime.fromMillisecondsSinceEpoch(dueMs, isUtc: true);
        final end = task.hasDueTime
            ? start.add(const Duration(minutes: 30))
            : DateTime.utc(
                start.year,
                start.month,
                start.day,
              ).add(const Duration(days: 1));
        items.add(
          TaskCalendarItem(
            id: 'task:${task.id}',
            taskId: task.id,
            title: task.title,
            startAt: start,
            endAt: end,
            isAllDay: !task.hasDueTime,
            colorHex:
                (task.listId != null ? listColorById[task.listId!] : null) ??
                DatabaseDefaults.defaultTaskListPersonalColorHex,
            isCompleted: task.isCompleted,
            priority: EventPriority.fromStorage(task.priority),
            listId: task.listId,
            reminderAt: task.reminderAt != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    task.reminderAt!,
                    isUtc: true,
                  )
                : null,
          ),
        );
      }
    }

    // 3. Notes with reminderAt (one-shot or recurring) or linkedDate in range.
    if (filter.showNotes) {
      final folderColorById = <String, int>{
        for (final folder in noteFolders) folder.id: folder.colorHex,
      };
      for (final note in notes) {
        final resolvedColor =
            note.colorHex ??
            (note.folderId != null ? folderColorById[note.folderId!] : null) ??
            _defaultNoteCalendarColorHex;
        final resolvedTitle = _resolveNoteCalendarTitle(note);

        if (note.reminderAt != null) {
          final reminderStart = DateTime.fromMillisecondsSinceEpoch(
            note.reminderAt!,
            isUtc: true,
          );
          final trimmedRrule = note.reminderRrule?.trim();
          if (trimmedRrule != null && trimmedRrule.isNotEmpty) {
            final synthetic = CalendarEvent(
              id: 'note:${note.id}',
              calendarId: 'notes',
              title: resolvedTitle,
              startAt: reminderStart,
              endAt: reminderStart.add(const Duration(minutes: 30)),
              timezoneId: 'UTC',
              rrule: trimmedRrule,
              updatedAt: reminderStart,
            );
            final occurrences = _rruleEngine.expand(
              synthetic,
              rangeStartUtc,
              rangeEndUtc,
            );
            for (final occurrence in occurrences) {
              items.add(
                NoteReminderCalendarItem(
                  id: 'note:${note.id}@${occurrence.startAt.toUtc().millisecondsSinceEpoch}',
                  noteId: note.id,
                  title: resolvedTitle,
                  startAt: occurrence.startAt,
                  endAt: occurrence.endAt,
                  isAllDay: false,
                  colorHex: resolvedColor,
                  hasReminder: true,
                  linkedEventId: note.linkedEventId,
                  previewText: note.plainText,
                ),
              );
            }
          } else {
            final end = reminderStart.add(const Duration(minutes: 30));
            if (!reminderStart.isAfter(rangeEndUtc) &&
                !end.isBefore(rangeStartUtc)) {
              items.add(
                NoteReminderCalendarItem(
                  id: 'note:${note.id}',
                  noteId: note.id,
                  title: resolvedTitle,
                  startAt: reminderStart,
                  endAt: end,
                  isAllDay: false,
                  colorHex: resolvedColor,
                  hasReminder: true,
                  linkedEventId: note.linkedEventId,
                  previewText: note.plainText,
                ),
              );
            }
          }
          continue;
        }

        if (note.linkedDate != null) {
          final start = DateTime.fromMillisecondsSinceEpoch(
            note.linkedDate!,
            isUtc: true,
          );
          final dayStart = DateTime.utc(start.year, start.month, start.day);
          final end = dayStart.add(const Duration(days: 1));
          items.add(
            NoteReminderCalendarItem(
              id: 'note:${note.id}',
              noteId: note.id,
              title: resolvedTitle,
              startAt: dayStart,
              endAt: end,
              isAllDay: true,
              colorHex: resolvedColor,
              hasReminder: false,
              linkedEventId: note.linkedEventId,
              previewText: note.plainText,
            ),
          );
        }
      }
    }

    // 4. Offline holidays.
    if (filter.showHolidays) {
      items.addAll(holidays);
    }

    // 5. Contact birthdays.
    if (filter.showContactBirthdays && birthdays.isNotEmpty) {
      items.addAll(
        _birthdayProjector.projectToRange(
          birthdays,
          rangeStartUtc,
          rangeEndUtc,
        ),
      );
    }

    items.sort((a, b) {
      final startCmp = a.startAt.compareTo(b.startAt);
      if (startCmp != 0) {
        return startCmp;
      }
      if (a.isAllDay != b.isAllDay) {
        return a.isAllDay ? -1 : 1;
      }
      return a.title.compareTo(b.title);
    });
    return items;
  }

  static String _resolveNoteCalendarTitle(NoteRow note) {
    final cleanTitle = note.title.trim();
    if (cleanTitle.isNotEmpty) {
      return cleanTitle;
    }
    final firstLine = note.plainText
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => '');
    return firstLine;
  }
}
