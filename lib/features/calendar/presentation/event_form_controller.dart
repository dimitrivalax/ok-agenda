// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/storage/image_picker_gateway.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_state.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

part 'event_form_controller.g.dart';

/// Controller managing the state, validation, date invariants, media lifecycle,
/// and persistence of `EventFormSheet` (`/event/new` and `/event/:id/edit`).
@riverpod
class EventFormController extends _$EventFormController {
  static const Uuid _uuid = Uuid();

  /// Basic RFC-inspired email format validator for free-text attendee entry.
  static final RegExp emailRegExp = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  /// Remembers the user's previous timed clock hours/minutes when toggling All-day.
  (int hour, int minute) _savedStartTime = (9, 0);
  (int hour, int minute) _savedEndTime = (10, 0);

  @override
  EventFormState build(EventFormArgs args) {
    final now = ref.read(clockProvider).now();
    final settings =
        ref.read(appSettingsProvider).asData?.value ?? const AppSettings();
    final tzService = ref.read(timezoneServiceProvider);
    final selectedDay = ref.read(calendarControllerProvider).selectedDate;

    final initialAllDay = args.initialAllDay ?? false;
    final DateTime initialStart;
    final DateTime initialEnd;

    if (args.initialStart != null) {
      final s = args.initialStart!.toLocal();
      initialStart = initialAllDay
          ? CalendarDateUtils.stripTime(s)
          : DateTime(s.year, s.month, s.day, s.hour, s.minute);
      if (args.initialEnd != null) {
        final e = args.initialEnd!.toLocal();
        final normalizedEnd = initialAllDay
            ? _exclusiveToInclusiveEndDay(initialStart, e)
            : DateTime(e.year, e.month, e.day, e.hour, e.minute);
        initialEnd = normalizedEnd.isBefore(initialStart)
            ? (initialAllDay
                  ? initialStart
                  : initialStart.add(const Duration(hours: 1)))
            : normalizedEnd;
      } else {
        initialEnd = initialAllDay
            ? initialStart
            : initialStart.add(const Duration(hours: 1));
      }
    } else {
      // Default to selected calendar day at the next whole hour from clock.now().
      final roundedStart = DateTime(
        selectedDay.year,
        selectedDay.month,
        selectedDay.day,
        now.hour,
      ).add(const Duration(hours: 1));
      initialStart = initialAllDay
          ? CalendarDateUtils.stripTime(selectedDay)
          : roundedStart;
      initialEnd = initialAllDay
          ? initialStart
          : roundedStart.add(const Duration(hours: 1));
    }

    if (!initialAllDay) {
      _savedStartTime = (initialStart.hour, initialStart.minute);
      _savedEndTime = (initialEnd.hour, initialEnd.minute);
    }

    final initialTimezone =
        settings.lockTimezone &&
            tzService.isValidTimezone(settings.lockedTimezoneId)
        ? settings.lockedTimezoneId!.trim()
        : (ref.read(deviceTimezoneIdProvider).asData?.value ?? 'UTC');

    final defaultReminders = settings.defaultReminderMinutes >= 0
        ? <int>[settings.defaultReminderMinutes]
        : const <int>[];

    final initialState = EventFormState(
      isLoading: args.isEditing,
      isEditing: args.isEditing,
      occurrenceStart: args.occurrenceStart,
      isAllDay: initialAllDay,
      startLocal: initialStart,
      endLocal: initialEnd,
      timezoneId: tzService.isValidTimezone(initialTimezone)
          ? initialTimezone
          : 'UTC',
      reminderMinutes: defaultReminders,
      calendarId: DatabaseDefaults.defaultCalendarId,
    );

    if (args.isEditing) {
      unawaited(_hydrateExistingEvent(args.eventId!, args.occurrenceStart));
    } else if (!settings.lockTimezone) {
      unawaited(_hydrateDeviceTimezone());
    }

    return initialState;
  }

  Future<void> _hydrateDeviceTimezone() async {
    final tzService = ref.read(timezoneServiceProvider);
    final resolved = await ref.read(deviceTimezoneIdProvider.future);
    if (!ref.mounted || state.hasCustomizedTimezone || state.isEditing) {
      return;
    }
    if (tzService.isValidTimezone(resolved) && resolved != state.timezoneId) {
      state = state.copyWith(timezoneId: resolved);
    }
  }

  Future<void> _hydrateExistingEvent(
    String eventId,
    DateTime? occurrenceStart,
  ) async {
    final repo = ref.read(calendarRepositoryProvider);
    final tzService = ref.read(timezoneServiceProvider);
    final event = await repo.getEventById(eventId);
    if (!ref.mounted) {
      return;
    }
    if (event == null) {
      state = state.copyWith(isLoading: false, errorMessage: 'event_not_found');
      return;
    }

    final effectiveStartUtc = (occurrenceStart ?? event.startAt).toUtc();
    final effectiveEndUtc = occurrenceStart != null
        ? effectiveStartUtc.add(event.duration)
        : event.endAt.toUtc();

    final DateTime startLocal;
    final DateTime endLocal;
    if (event.isAllDay) {
      startLocal = DateTime(
        effectiveStartUtc.year,
        effectiveStartUtc.month,
        effectiveStartUtc.day,
      );
      final rawEnd = DateTime(
        effectiveEndUtc.year,
        effectiveEndUtc.month,
        effectiveEndUtc.day,
        effectiveEndUtc.hour,
        effectiveEndUtc.minute,
        effectiveEndUtc.second,
      );
      endLocal = _exclusiveToInclusiveEndDay(startLocal, rawEnd);
    } else {
      final location = tzService.resolveLocation(event.timezoneId);
      final tzStart = tz.TZDateTime.from(effectiveStartUtc, location);
      final tzEnd = tz.TZDateTime.from(effectiveEndUtc, location);
      startLocal = DateTime(
        tzStart.year,
        tzStart.month,
        tzStart.day,
        tzStart.hour,
        tzStart.minute,
      );
      endLocal = DateTime(
        tzEnd.year,
        tzEnd.month,
        tzEnd.day,
        tzEnd.hour,
        tzEnd.minute,
      );
      _savedStartTime = (startLocal.hour, startLocal.minute);
      _savedEndTime = (endLocal.hour, endLocal.minute);
    }

    final reminders =
        event.reminders.map((r) => r.minutesBefore).toSet().toList()..sort();

    state = state.copyWith(
      isLoading: false,
      isEditing: true,
      originalEvent: event,
      occurrenceStart: occurrenceStart ?? event.startAt,
      mode: EventFormMode.fromEventType(event.eventType),
      title: event.title,
      emoji: event.emoji,
      clearEmoji: event.emoji == null || event.emoji!.isEmpty,
      isAllDay: event.isAllDay,
      startLocal: startLocal,
      endLocal: endLocal.isBefore(startLocal) ? startLocal : endLocal,
      rrule: event.rrule,
      clearRrule: event.rrule == null || event.rrule!.trim().isEmpty,
      timezoneId: tzService.isValidTimezone(event.timezoneId)
          ? event.timezoneId
          : 'UTC',
      reminderMinutes: reminders.take(EventFormState.maxReminders).toList(),
      location: event.location ?? '',
      calendarId: event.calendarId,
      priority: event.priority,
      attendees: List<EventAttendee>.of(event.attendees),
      description: event.description ?? '',
      imagePath: event.imagePath,
      clearImagePath: event.imagePath == null || event.imagePath!.isEmpty,
      hasCustomizedReminders: true,
      hasCustomizedTimezone: true,
      clearErrorMessage: true,
    );
  }

  /// Switches between the 4 Honor modes (`par défaut`, `Anniversaires`,
  /// `Jours importants`, `À faire`).
  void setMode(EventFormMode nextMode) {
    if (state.isEditing && nextMode == EventFormMode.taskShortcut) {
      return;
    }
    if (state.mode == nextMode) {
      return;
    }

    if (nextMode == EventFormMode.birthday) {
      final startDay = CalendarDateUtils.stripTime(state.startLocal);
      final nextReminders = state.hasCustomizedReminders
          ? state.reminderMinutes
          : const <int>[0];
      state = state.copyWith(
        mode: nextMode,
        isAllDay: true,
        startLocal: startDay,
        endLocal: startDay,
        rrule: 'FREQ=YEARLY',
        reminderMinutes: nextReminders,
        clearErrorMessage: true,
      );
      return;
    }

    state = state.copyWith(mode: nextMode, clearErrorMessage: true);
  }

  void setTitle(String title) {
    if (state.title == title) {
      return;
    }
    state = state.copyWith(title: title, clearErrorMessage: true);
  }

  void setEmoji(String? emoji) {
    final trimmed = emoji?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      state = state.copyWith(clearEmoji: true);
    } else {
      state = state.copyWith(emoji: trimmed);
    }
  }

  void setAllDay(bool isAllDay) {
    if (state.isAllDay == isAllDay) {
      return;
    }
    if (isAllDay) {
      _savedStartTime = (state.startLocal.hour, state.startLocal.minute);
      _savedEndTime = (state.endLocal.hour, state.endLocal.minute);
      final startDay = CalendarDateUtils.stripTime(state.startLocal);
      var endDay = CalendarDateUtils.stripTime(state.endLocal);
      if (endDay.isBefore(startDay)) {
        endDay = startDay;
      }
      state = state.copyWith(
        isAllDay: true,
        startLocal: startDay,
        endLocal: endDay,
      );
    } else {
      final (sh, sm) = _savedStartTime;
      final (eh, em) = _savedEndTime;
      final start = DateTime(
        state.startLocal.year,
        state.startLocal.month,
        state.startLocal.day,
        sh,
        sm,
      );
      var end = DateTime(
        state.endLocal.year,
        state.endLocal.month,
        state.endLocal.day,
        eh,
        em,
      );
      if (end.isBefore(start)) {
        end = start.add(const Duration(hours: 1));
      }
      state = state.copyWith(isAllDay: false, startLocal: start, endLocal: end);
    }
  }

  /// Updates the start date, shifting [endLocal] forward to preserve duration
  /// whenever the new start moves past the current end (`end >= start`).
  void setStartDate(DateTime date) {
    final nextStart = state.isAllDay
        ? CalendarDateUtils.stripTime(date)
        : DateTime(
            date.year,
            date.month,
            date.day,
            state.startLocal.hour,
            state.startLocal.minute,
          );
    _applyStartMaintainingDuration(nextStart);
  }

  /// Updates the start time (for timed events), preserving duration if start > end.
  void setStartTime(int hour, int minute) {
    if (state.isAllDay) {
      return;
    }
    _savedStartTime = (hour, minute);
    final nextStart = DateTime(
      state.startLocal.year,
      state.startLocal.month,
      state.startLocal.day,
      hour,
      minute,
    );
    _applyStartMaintainingDuration(nextStart);
  }

  void _applyStartMaintainingDuration(DateTime nextStart) {
    final previousDuration = state.endLocal.difference(state.startLocal);
    var nextEnd = state.endLocal;
    if (nextStart.isAfter(state.endLocal)) {
      final safeDuration = previousDuration.isNegative
          ? (state.isAllDay ? Duration.zero : const Duration(hours: 1))
          : previousDuration;
      nextEnd = nextStart.add(safeDuration);
      if (state.isAllDay) {
        nextEnd = CalendarDateUtils.stripTime(nextEnd);
      }
    }
    state = state.copyWith(startLocal: nextStart, endLocal: nextEnd);
  }

  /// Updates the end date, clamping to guarantee `endLocal >= startLocal`.
  void setEndDate(DateTime date) {
    var nextEnd = state.isAllDay
        ? CalendarDateUtils.stripTime(date)
        : DateTime(
            date.year,
            date.month,
            date.day,
            state.endLocal.hour,
            state.endLocal.minute,
          );
    if (nextEnd.isBefore(state.startLocal)) {
      nextEnd = state.startLocal;
    }
    state = state.copyWith(endLocal: nextEnd);
  }

  /// Updates the end time (for timed events), clamping to guarantee `endLocal >= startLocal`.
  void setEndTime(int hour, int minute) {
    if (state.isAllDay) {
      return;
    }
    var nextEnd = DateTime(
      state.endLocal.year,
      state.endLocal.month,
      state.endLocal.day,
      hour,
      minute,
    );
    if (nextEnd.isBefore(state.startLocal)) {
      nextEnd = state.startLocal;
    }
    _savedEndTime = (nextEnd.hour, nextEnd.minute);
    state = state.copyWith(endLocal: nextEnd);
  }

  void setRrule(String? rrule) {
    final trimmed = rrule?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      state = state.copyWith(clearRrule: true);
    } else {
      state = state.copyWith(rrule: trimmed);
    }
  }

  void setTimezoneId(String timezoneId) {
    final tzService = ref.read(timezoneServiceProvider);
    if (!tzService.isValidTimezone(timezoneId)) {
      return;
    }
    state = state.copyWith(
      timezoneId: timezoneId.trim(),
      hasCustomizedTimezone: true,
    );
  }

  /// Adds a reminder offset in minutes before the event (capped at 5, deduplicated).
  bool addReminder(int minutesBefore) {
    if (minutesBefore < 0 || !state.canAddReminder) {
      return false;
    }
    if (state.reminderMinutes.contains(minutesBefore)) {
      return false;
    }
    final next = <int>[...state.reminderMinutes, minutesBefore]..sort();
    state = state.copyWith(reminderMinutes: next, hasCustomizedReminders: true);
    return true;
  }

  void removeReminder(int minutesBefore) {
    final next = state.reminderMinutes
        .where((m) => m != minutesBefore)
        .toList();
    state = state.copyWith(reminderMinutes: next, hasCustomizedReminders: true);
  }

  void setLocation(String location) {
    state = state.copyWith(location: location);
  }

  void setCalendarId(String calendarId) {
    if (calendarId.trim().isEmpty) {
      return;
    }
    state = state.copyWith(calendarId: calendarId);
  }

  void setPriority(EventPriority priority) {
    state = state.copyWith(priority: priority);
  }

  /// Validates and adds an attendee by free-text email address.
  bool addAttendeeEmail(String rawEmail, {String? name}) {
    final email = rawEmail.trim();
    if (!emailRegExp.hasMatch(email)) {
      return false;
    }
    return addAttendee(
      EventAttendee(
        name: name?.trim().isNotEmpty == true ? name!.trim() : null,
        email: email,
      ),
    );
  }

  /// Adds an attendee if not already present (case-insensitive email comparison).
  bool addAttendee(EventAttendee attendee) {
    final email = attendee.email?.trim().toLowerCase();
    if (email == null || email.isEmpty) {
      return false;
    }
    final alreadyExists = state.attendees.any(
      (a) => a.email?.trim().toLowerCase() == email,
    );
    if (alreadyExists) {
      return false;
    }
    state = state.copyWith(
      attendees: <EventAttendee>[...state.attendees, attendee],
    );
    return true;
  }

  void removeAttendee(EventAttendee attendee) {
    final targetEmail = attendee.email?.trim().toLowerCase();
    final next = state.attendees.where((a) {
      if (targetEmail != null && targetEmail.isNotEmpty) {
        return a.email?.trim().toLowerCase() != targetEmail;
      }
      return a != attendee;
    }).toList();
    state = state.copyWith(attendees: next);
  }

  void setDescription(String description) {
    state = state.copyWith(description: description);
  }

  /// Picks an image from [source] via [ImagePickerGateway] and copies it into [LocalMediaStorage].
  Future<bool> attachImageFromSource(MediaPickSource source) async {
    final picker = ref.read(imagePickerGatewayProvider);
    final pickedPath = await picker.pickImage(source);
    if (!ref.mounted || pickedPath == null || pickedPath.trim().isEmpty) {
      return false;
    }
    return attachImageFromPath(pickedPath);
  }

  /// Copies an existing image file at [sourcePath] into [LocalMediaStorage] and attaches it.
  Future<bool> attachImageFromPath(String sourcePath) async {
    final mediaStorage = ref.read(localMediaStorageProvider);
    try {
      final storedPath = await mediaStorage.copyImageToStorage(
        sourcePath,
        subdirectory: 'events',
      );
      if (!ref.mounted) {
        await mediaStorage.deleteImage(storedPath);
        return false;
      }
      state = state.copyWith(
        imagePath: storedPath,
        newlyImportedImagePaths: <String>[
          ...state.newlyImportedImagePaths,
          storedPath,
        ],
        clearErrorMessage: true,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Removes the currently attached image from the form (deleted on save/discard).
  void removeImage() {
    state = state.copyWith(clearImagePath: true);
  }

  /// Cleans up any newly imported images when the user cancels without saving.
  Future<void> discardChanges() async {
    final mediaStorage = ref.read(localMediaStorageProvider);
    for (final path in state.newlyImportedImagePaths) {
      await mediaStorage.deleteImage(path);
    }
  }

  /// Persists the event (or task shortcut) and cleans up obsolete media files.
  Future<EventSaveOutcome> save({RecurrenceEditScope? recurrenceScope}) async {
    final trimmedTitle = state.title.trim();
    if (trimmedTitle.isEmpty) {
      state = state.copyWith(errorMessage: 'title_required');
      return const EventSaveFailedOutcome('title_required');
    }

    state = state.copyWith(isSaving: true, clearErrorMessage: true);
    try {
      if (state.isTaskMode) {
        final taskId = await _saveAsTask(trimmedTitle);
        await _cleanupUnusedImportedImages(keepPath: null);
        if (ref.mounted) {
          state = state.copyWith(isSaving: false);
        }
        return TaskShortcutSavedOutcome(taskId);
      }

      final savedEvent = await _saveAsEvent(
        trimmedTitle,
        recurrenceScope: recurrenceScope,
      );
      if (ref.mounted) {
        state = state.copyWith(isSaving: false);
      }
      return EventSavedOutcome(savedEvent);
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(isSaving: false, errorMessage: error.toString());
      }
      return EventSaveFailedOutcome(error.toString());
    }
  }

  Future<String> _saveAsTask(String trimmedTitle) async {
    final db = ref.read(appDatabaseProvider);
    final clock = ref.read(clockProvider);
    final tzService = ref.read(timezoneServiceProvider);
    final settingsRepo = ref.read(settingsRepositoryProvider);
    final notificationService = ref.read(localNotificationServiceProvider);

    final nowUtc = clock.now().toUtc();
    final nowMs = nowUtc.millisecondsSinceEpoch;
    final taskId = _uuid.v4();

    final DateTime dueUtc;
    if (state.isAllDay) {
      dueUtc = DateTime.utc(
        state.startLocal.year,
        state.startLocal.month,
        state.startLocal.day,
      );
    } else {
      final location = tzService.resolveLocation(state.timezoneId);
      dueUtc = tz.TZDateTime(
        location,
        state.startLocal.year,
        state.startLocal.month,
        state.startLocal.day,
        state.startLocal.hour,
        state.startLocal.minute,
      ).toUtc();
    }

    int? reminderAtMs;
    int? notificationId;
    if (state.reminderMinutes.isNotEmpty) {
      final firstMinutes = state.reminderMinutes.first;
      final settings = await settingsRepo.getSettings();
      final triggerUtc = notificationService.computeEventReminderTriggerAt(
        occurrenceStartAt: dueUtc,
        isAllDay: state.isAllDay,
        minutesBefore: firstMinutes,
        timezoneId: state.timezoneId,
        allDayReminderMinutes: settings.allDayReminderMinutes,
      );
      reminderAtMs = triggerUtc.millisecondsSinceEpoch;
      notificationId = buildNotificationId(taskId, firstMinutes);
    }

    final trimmedDesc = state.description.trim();
    await db.taskDao.upsertTask(
      TasksCompanion(
        id: Value(taskId),
        listId: const Value(null),
        title: Value(trimmedTitle),
        description: Value(trimmedDesc.isEmpty ? null : trimmedDesc),
        isCompleted: const Value(false),
        dueAt: Value(dueUtc.millisecondsSinceEpoch),
        hasDueTime: Value(!state.isAllDay),
        reminderAt: Value(reminderAtMs),
        notificationId: Value(notificationId),
        rrule: Value(state.rrule),
        priority: Value(state.priority.storageValue),
        createdAt: Value(nowMs),
        updatedAt: Value(nowMs),
      ),
    );

    final settings = await settingsRepo.getSettings();
    await notificationService.rescheduleFromDatabase(
      calendarDao: db.calendarDao,
      taskDao: db.taskDao,
      noteDao: db.noteDao,
      notificationsEnabled: settings.notificationsEnabled,
      allDayReminderMinutes: settings.allDayReminderMinutes,
    );
    return taskId;
  }

  Future<CalendarEvent> _saveAsEvent(
    String trimmedTitle, {
    RecurrenceEditScope? recurrenceScope,
  }) async {
    final repo = ref.read(calendarRepositoryProvider);
    final clock = ref.read(clockProvider);
    final tzService = ref.read(timezoneServiceProvider);
    final nowUtc = clock.now().toUtc();

    final existing = state.originalEvent;
    final eventId = existing?.id ?? _uuid.v4();

    final DateTime startAtUtc;
    final DateTime endAtUtc;
    if (state.isAllDay) {
      startAtUtc = DateTime.utc(
        state.startLocal.year,
        state.startLocal.month,
        state.startLocal.day,
      );
      final endDay = state.endLocal.isBefore(state.startLocal)
          ? state.startLocal
          : state.endLocal;
      // All-day events are persisted with exclusive midnight end (`+1 day`).
      endAtUtc = DateTime.utc(
        endDay.year,
        endDay.month,
        endDay.day,
      ).add(const Duration(days: 1));
    } else {
      final location = tzService.resolveLocation(state.timezoneId);
      final tzStart = tz.TZDateTime(
        location,
        state.startLocal.year,
        state.startLocal.month,
        state.startLocal.day,
        state.startLocal.hour,
        state.startLocal.minute,
      );
      var tzEnd = tz.TZDateTime(
        location,
        state.endLocal.year,
        state.endLocal.month,
        state.endLocal.day,
        state.endLocal.hour,
        state.endLocal.minute,
      );
      if (tzEnd.isBefore(tzStart)) {
        tzEnd = tzStart;
      }
      startAtUtc = tzStart.toUtc();
      endAtUtc = tzEnd.toUtc();
    }

    final existingRemindersByOffset = <int, EventReminder>{
      if (existing != null)
        for (final r in existing.reminders) r.minutesBefore: r,
    };

    final reminders = state.reminderMinutes.map((minutes) {
      final reused = existingRemindersByOffset[minutes];
      if (reused != null) {
        return reused.copyWith(eventId: eventId);
      }
      return EventReminder(
        id: _uuid.v4(),
        eventId: eventId,
        minutesBefore: minutes,
        notificationId: buildNotificationId(eventId, minutes),
      );
    }).toList();

    final trimmedLocation = state.location.trim();
    final trimmedDescription = state.description.trim();

    final draftEvent = CalendarEvent(
      id: eventId,
      calendarId: state.calendarId,
      nativeEventId: existing?.nativeEventId,
      eventType: state.eventType,
      title: trimmedTitle,
      emoji: state.emoji,
      description: trimmedDescription.isEmpty ? null : trimmedDescription,
      location: trimmedLocation.isEmpty ? null : trimmedLocation,
      isAllDay: state.isAllDay,
      startAt: startAtUtc,
      endAt: endAtUtc,
      timezoneId: state.timezoneId,
      rrule: state.rrule,
      exdates: existing?.exdates ?? const <String>[],
      priority: state.priority,
      imagePath: state.imagePath,
      attendees: state.attendees,
      reminders: reminders,
      isIgnored: existing?.isIgnored ?? false,
      isDeleted: false,
      updatedAt: nowUtc,
    );

    final CalendarEvent result;
    final effectiveScope = recurrenceScope ?? RecurrenceEditScope.allEvents;
    if (state.requiresRecurrenceScopeOnSave && existing != null) {
      await repo.updateRecurringEvent(
        series: existing,
        occurrenceStart: state.occurrenceStart ?? existing.startAt,
        modifiedEvent: draftEvent,
        scope: effectiveScope,
      );
      result = draftEvent;
    } else {
      result = await repo.saveEvent(draftEvent);
    }

    // Clean up any temporary imported images that were replaced before save.
    await _cleanupUnusedImportedImages(keepPath: state.imagePath);

    // Clean up replaced/removed original image if no parent series still owns it.
    final originalImage = existing?.imagePath;
    final parentSeriesStillKeepsOriginal =
        state.requiresRecurrenceScopeOnSave &&
        effectiveScope != RecurrenceEditScope.allEvents;
    if (originalImage != null &&
        originalImage.isNotEmpty &&
        originalImage != state.imagePath &&
        !parentSeriesStillKeepsOriginal) {
      await ref.read(localMediaStorageProvider).deleteImage(originalImage);
    }

    return result;
  }

  Future<void> _cleanupUnusedImportedImages({String? keepPath}) async {
    final mediaStorage = ref.read(localMediaStorageProvider);
    for (final path in state.newlyImportedImagePaths) {
      if (path != keepPath) {
        await mediaStorage.deleteImage(path);
      }
    }
  }

  /// Converts an exclusive all-day end timestamp into an inclusive calendar date.
  static DateTime _exclusiveToInclusiveEndDay(
    DateTime startDay,
    DateTime rawEnd,
  ) {
    final normalizedStart = CalendarDateUtils.stripTime(startDay);
    var endDay = CalendarDateUtils.stripTime(rawEnd);
    if (rawEnd.hour == 0 &&
        rawEnd.minute == 0 &&
        rawEnd.second == 0 &&
        endDay.isAfter(normalizedStart)) {
      endDay = DateTime(endDay.year, endDay.month, endDay.day - 1);
    }
    return endDay.isBefore(normalizedStart) ? normalizedStart : endDay;
  }

  /// Computes a stable positive 31-bit notification ID for a reminder.
  static int buildNotificationId(String entityId, int minutesBefore) {
    var hash = 0x811C9DC5;
    final input = '$entityId:$minutesBefore';
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7FFFFFFF;
    }
    return hash == 0 ? 1 : hash;
  }
}
