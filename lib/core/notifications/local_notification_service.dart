// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/daos/calendar_dao.dart';
import 'package:ok_agenda/core/database/daos/note_dao.dart';
import 'package:ok_agenda/core/database/daos/task_dao.dart';
import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/core/notifications/notification_platform_adapter.dart';
import 'package:ok_agenda/features/calendar/data/calendar_mappers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:timezone/timezone.dart' as tz;

/// Central local notification scheduler implementing `01-ARCHITECTURE-TECHNIQUE.md`
/// section 6:
/// - 3 high-importance Android channels (`ok_agenda_events`, `ok_agenda_tasks`, `ok_agenda_notes`)
/// - Sliding window strictly capped at [maxScheduledNotifications] (60 ≤ iOS 64 limit)
/// - Strict non-duplication for native OS calendar events
/// - Typed JSON tap routing payload (`{"type": ..., "id": ...}`)
final class LocalNotificationService {
  LocalNotificationService({
    required this._adapter,
    required this._clock,
    required this._deviceTimezoneProvider,
    RruleEngine? rruleEngine,
    TimezoneService? timezoneService,
    this._birthdayProjector = const ContactBirthdayProjector(),
  }) : _timezoneService = timezoneService ?? TimezoneService(),
       _rruleEngine =
           rruleEngine ??
           RruleEngine(timezoneService: timezoneService ?? TimezoneService());

  /// Hard cap respecting iOS's 64 pending local notifications limit (`01-ARCHITECTURE-TECHNIQUE.md`).
  static const int maxScheduledNotifications = 60;

  /// Default time-of-day offset in minutes for all-day reminders (`540` = 09:00).
  static const int defaultAllDayReminderMinutes = 540;

  /// Default forward lookahead window when expanding recurring reminders.
  static const Duration defaultHorizon = Duration(days: 365);

  final NotificationPlatformAdapter _adapter;
  final Clock _clock;
  final DeviceTimezoneProvider _deviceTimezoneProvider;
  final TimezoneService _timezoneService;
  final RruleEngine _rruleEngine;
  final ContactBirthdayProjector _birthdayProjector;

  final StreamController<NotificationPayload> _tapController =
      StreamController<NotificationPayload>.broadcast();

  bool _initialized = false;
  Future<void>? _initializingFuture;

  /// Emits parsed routing payloads whenever the user taps a local notification.
  Stream<NotificationPayload> get onNotificationTapped => _tapController.stream;

  /// Initializes the platform notification adapter once.
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    final inFlight = _initializingFuture;
    if (inFlight != null) {
      return inFlight;
    }
    final future = () async {
      await _adapter.initialize(
        onNotificationTapped: (payload) {
          if (!_tapController.isClosed) {
            _tapController.add(payload);
          }
        },
      );
      _initialized = true;
    }();
    _initializingFuture = future;
    try {
      await future;
    } finally {
      _initializingFuture = null;
    }
  }

  /// Returns the notification payload that cold-launched the app, if any.
  Future<NotificationPayload?> getLaunchNotificationPayload() async {
    await initialize();
    return _adapter.getLaunchNotificationPayload();
  }

  /// Requests OS notification permissions.
  Future<bool> requestPermissions() => _adapter.requestPermissions();

  /// Computes the exact UTC trigger instant for an event reminder.
  ///
  /// - For **timed events**: `occurrenceStartAt - minutesBefore`.
  /// - For **all-day events**: `(day at 00:00 + allDayReminderMinutes) - minutesBefore`
  ///   evaluated in [timezoneId] (default `allDayReminderMinutes = 540` → 09:00 same day
  ///   when `minutesBefore = 0`, or 09:00 the day before when `minutesBefore = 1440`).
  DateTime computeEventReminderTriggerAt({
    required DateTime occurrenceStartAt,
    required bool isAllDay,
    required int minutesBefore,
    required String timezoneId,
    int allDayReminderMinutes = defaultAllDayReminderMinutes,
  }) {
    final startUtc = occurrenceStartAt.toUtc();
    if (!isAllDay) {
      return startUtc.subtract(Duration(minutes: minutesBefore));
    }

    final location = _timezoneService.resolveLocation(timezoneId);
    final dayStartLocal = tz.TZDateTime(
      location,
      startUtc.year,
      startUtc.month,
      startUtc.day,
    );
    return dayStartLocal
        .add(Duration(minutes: allDayReminderMinutes))
        .subtract(Duration(minutes: minutesBefore))
        .toUtc();
  }

  /// Builds, filters, sorts, caps (≤ 60), and schedules all upcoming local notifications
  /// from the provided domain sources.
  ///
  /// Native calendar events are explicitly excluded so OS notifications are never duplicated.
  Future<List<ScheduledNotificationRequest>> rescheduleFromSources({
    required bool notificationsEnabled,
    required List<CalendarAccount> calendars,
    required List<CalendarEvent> events,
    List<ContactBirthday> birthdays = const <ContactBirthday>[],
    List<TaskReminderSource> tasks = const <TaskReminderSource>[],
    List<NoteReminderSource> notes = const <NoteReminderSource>[],
    int allDayReminderMinutes = defaultAllDayReminderMinutes,
    String? deviceTimezoneId,
    Duration horizon = defaultHorizon,
  }) async {
    await initialize();
    await _adapter.cancelAll();
    if (!notificationsEnabled) {
      return const <ScheduledNotificationRequest>[];
    }

    final nowUtc = _clock.now().toUtc();
    final horizonEndUtc = nowUtc.add(horizon);
    final resolvedDeviceTz =
        deviceTimezoneId ?? await _deviceTimezoneProvider.getLocalTimezoneId();

    final calendarsById = <String, CalendarAccount>{
      for (final cal in calendars) cal.id: cal,
    };

    final candidates = <ScheduledNotificationRequest>[];

    // 1. Local calendar events (strictly skip native calendar events to avoid duplication).
    for (final event in events) {
      if (event.isDeleted || event.isIgnored || event.isNative) {
        continue;
      }
      final calendar = calendarsById[event.calendarId];
      if (calendar != null && calendar.isNative) {
        continue;
      }
      if (event.reminders.isEmpty) {
        continue;
      }

      // Expand occurrences slightly beyond horizonStart to catch events starting
      // soon whose reminders haven't fired yet.
      final occurrences = _rruleEngine.expand(event, nowUtc, horizonEndUtc);
      final targetTimezone = event.isAllDay
          ? resolvedDeviceTz
          : (_timezoneService.isValidTimezone(event.timezoneId)
                ? event.timezoneId
                : resolvedDeviceTz);

      for (final occurrence in occurrences) {
        for (final reminder in event.reminders) {
          final triggerAt = computeEventReminderTriggerAt(
            occurrenceStartAt: occurrence.startAt,
            isAllDay: event.isAllDay,
            minutesBefore: reminder.minutesBefore,
            timezoneId: targetTimezone,
            allDayReminderMinutes: allDayReminderMinutes,
          );
          if (!triggerAt.isAfter(nowUtc)) {
            continue;
          }

          final notificationId = event.isRecurring
              ? generateNotificationId(
                  'event:${event.id}:${occurrence.dateIso}:${reminder.minutesBefore}',
                )
              : reminder.notificationId;

          candidates.add(
            ScheduledNotificationRequest(
              id: notificationId,
              channel: NotificationChannelType.events,
              title: event.emoji != null && event.emoji!.isNotEmpty
                  ? '${event.emoji} ${event.title}'
                  : event.title,
              body: event.location ?? event.description ?? '',
              scheduledAt: triggerAt,
              timezoneId: targetTimezone,
              payload: NotificationPayload(
                type: NotificationTargetType.event,
                id: event.id,
              ),
            ),
          );
        }
      }
    }

    // 2. Contact birthdays (if enabled & provided).
    if (birthdays.isNotEmpty) {
      final projectedBirthdays = _birthdayProjector.projectToRange(
        birthdays,
        nowUtc,
        horizonEndUtc,
      );
      for (final birthdayItem in projectedBirthdays) {
        final triggerAt = computeEventReminderTriggerAt(
          occurrenceStartAt: birthdayItem.startAt,
          isAllDay: true,
          minutesBefore: 0,
          timezoneId: resolvedDeviceTz,
          allDayReminderMinutes: allDayReminderMinutes,
        );
        if (!triggerAt.isAfter(nowUtc)) {
          continue;
        }
        candidates.add(
          ScheduledNotificationRequest(
            id: generateNotificationId(birthdayItem.id),
            channel: NotificationChannelType.events,
            title: birthdayItem.title,
            body: '',
            scheduledAt: triggerAt,
            timezoneId: resolvedDeviceTz,
            payload: NotificationPayload(
              type: NotificationTargetType.event,
              id: birthdayItem.id,
            ),
          ),
        );
      }
    }

    // 3. Tasks with active reminder.
    for (final task in tasks) {
      final reminderAt = task.reminderAt?.toUtc();
      if (task.isCompleted ||
          reminderAt == null ||
          !reminderAt.isAfter(nowUtc)) {
        continue;
      }
      candidates.add(
        ScheduledNotificationRequest(
          id:
              task.notificationId ??
              generateNotificationId('task:${task.taskId}'),
          channel: NotificationChannelType.tasks,
          title: task.title,
          body: task.body,
          scheduledAt: reminderAt,
          timezoneId: resolvedDeviceTz,
          payload: NotificationPayload(
            type: NotificationTargetType.task,
            id: task.taskId,
          ),
        ),
      );
    }

    // 4. Notes with active reminder (single-shot or recurring via `reminderRrule`).
    for (final note in notes) {
      final reminderAt = note.reminderAt?.toUtc();
      if (note.isArchived || reminderAt == null) {
        continue;
      }
      final trimmedRrule = note.reminderRrule?.trim();
      final isRecurring = trimmedRrule != null && trimmedRrule.isNotEmpty;
      final displayTitle = note.title.trim().isNotEmpty
          ? note.title.trim()
          : 'Note';

      if (isRecurring) {
        final syntheticEvent = CalendarEvent(
          id: 'note:${note.noteId}',
          calendarId: 'notes',
          title: displayTitle,
          startAt: reminderAt,
          endAt: reminderAt.add(const Duration(minutes: 30)),
          timezoneId: resolvedDeviceTz,
          rrule: trimmedRrule,
          updatedAt: nowUtc,
        );
        final occurrences = _rruleEngine.expand(
          syntheticEvent,
          nowUtc,
          horizonEndUtc,
        );
        for (final occurrence in occurrences) {
          final triggerAt = occurrence.startAt.toUtc();
          if (!triggerAt.isAfter(nowUtc)) {
            continue;
          }
          candidates.add(
            ScheduledNotificationRequest(
              id: generateNotificationId(
                'note:${note.noteId}:${occurrence.dateIso}',
              ),
              channel: NotificationChannelType.notes,
              title: displayTitle,
              body: note.body,
              scheduledAt: triggerAt,
              timezoneId: resolvedDeviceTz,
              payload: NotificationPayload(
                type: NotificationTargetType.note,
                id: note.noteId,
              ),
            ),
          );
        }
        continue;
      }

      if (!reminderAt.isAfter(nowUtc)) {
        continue;
      }
      candidates.add(
        ScheduledNotificationRequest(
          id:
              note.notificationId ??
              generateNotificationId('note:${note.noteId}'),
          channel: NotificationChannelType.notes,
          title: displayTitle,
          body: note.body,
          scheduledAt: reminderAt,
          timezoneId: resolvedDeviceTz,
          payload: NotificationPayload(
            type: NotificationTargetType.note,
            id: note.noteId,
          ),
        ),
      );
    }

    // Sort chronologically and apply sliding window cap (≤ 60).
    candidates.sort((a, b) {
      final timeCmp = a.scheduledAt.compareTo(b.scheduledAt);
      return timeCmp != 0 ? timeCmp : a.id.compareTo(b.id);
    });

    final selected = candidates.take(maxScheduledNotifications).toList();
    for (final request in selected) {
      await _adapter.schedule(request);
    }
    return selected;
  }

  /// Convenience resynchronizer reading directly from Drift DAOs (app startup / BOOT_COMPLETED).
  Future<List<ScheduledNotificationRequest>> rescheduleFromDatabase({
    required CalendarDao calendarDao,
    required TaskDao taskDao,
    required NoteDao noteDao,
    required bool notificationsEnabled,
    int allDayReminderMinutes = defaultAllDayReminderMinutes,
    List<ContactBirthday> birthdays = const <ContactBirthday>[],
  }) async {
    await initialize();
    if (!notificationsEnabled) {
      await _adapter.cancelAll();
      return const <ScheduledNotificationRequest>[];
    }

    final calendarRows = await calendarDao.getCalendars();
    final eventRows = await calendarDao.getAllActiveEvents();
    final reminderRows = await calendarDao.getAllReminders();
    final taskRows = await taskDao.getTasksWithReminders();
    final noteRows = await noteDao.getNotesWithReminders();

    final remindersByEvent = <String, List<EventReminder>>{};
    for (final row in reminderRows) {
      remindersByEvent
          .putIfAbsent(row.eventId, () => <EventReminder>[])
          .add(CalendarMappers.reminderFromRow(row));
    }

    final calendars = calendarRows
        .map(CalendarMappers.calendarFromRow)
        .toList();
    final events = eventRows
        .map(
          (row) => CalendarMappers.eventFromRow(
            row,
            reminders: remindersByEvent[row.id] ?? const <EventReminder>[],
          ),
        )
        .toList();

    final tasks = taskRows
        .map(
          (t) => TaskReminderSource(
            taskId: t.id,
            title: t.title,
            body: t.description ?? '',
            reminderAt: t.reminderAt != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    t.reminderAt!,
                    isUtc: true,
                  )
                : null,
            notificationId: t.notificationId,
            isCompleted: t.isCompleted,
          ),
        )
        .toList();

    final notes = noteRows
        .map(
          (n) => NoteReminderSource(
            noteId: n.id,
            title: n.title,
            body: n.plainText,
            reminderAt: n.reminderAt != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    n.reminderAt!,
                    isUtc: true,
                  )
                : null,
            reminderRrule: n.reminderRrule,
            notificationId: n.notificationId,
            isArchived: n.isArchived,
          ),
        )
        .toList();

    return rescheduleFromSources(
      notificationsEnabled: notificationsEnabled,
      calendars: calendars,
      events: events,
      birthdays: birthdays,
      tasks: tasks,
      notes: notes,
      allDayReminderMinutes: allDayReminderMinutes,
    );
  }

  /// Cancels a single notification by its integer ID.
  Future<void> cancelNotification(int notificationId) async {
    await initialize();
    return _adapter.cancel(notificationId);
  }

  /// Cancels multiple notifications (e.g. when deleting an event with multi-reminders).
  Future<void> cancelNotifications(Iterable<int> notificationIds) async {
    await initialize();
    for (final id in notificationIds) {
      await _adapter.cancel(id);
    }
  }

  /// Cancels all pending notifications.
  Future<void> cancelAll() async {
    await initialize();
    return _adapter.cancelAll();
  }

  /// Returns the currently scheduled notification IDs reported by the platform.
  Future<List<int>> getPendingNotificationIds() {
    return _adapter.getPendingNotificationIds();
  }

  /// Releases internal stream resources.
  Future<void> dispose() => _tapController.close();

  /// Generates a stable positive 31-bit integer notification ID from a string [seed]
  /// using FNV-1a 32-bit hashing (compatible with Android & iOS 32-bit signed int IDs).
  static int generateNotificationId(String seed) {
    var hash = 0x811c9dc5;
    for (final unit in seed.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    final positive = hash & 0x7FFFFFFF;
    return positive == 0 ? 1 : positive;
  }
}
