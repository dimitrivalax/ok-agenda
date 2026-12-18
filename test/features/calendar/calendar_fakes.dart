// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/core/notifications/notification_platform_adapter.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';

/// Deterministic in-memory [NativeCalendarGateway] for unit, widget, and E2E tests.
final class FakeNativeCalendarGateway implements NativeCalendarGateway {
  FakeNativeCalendarGateway({
    this.permissionGranted = true,
    List<NativeCalendarInfo>? calendars,
    List<NativeCalendarEventData>? events,
  }) : calendars = List<NativeCalendarInfo>.of(
         calendars ?? const <NativeCalendarInfo>[],
       ),
       events = List<NativeCalendarEventData>.of(
         events ?? const <NativeCalendarEventData>[],
       );

  bool permissionGranted;
  final List<NativeCalendarInfo> calendars;
  final List<NativeCalendarEventData> events;

  int _nextId = 1;
  final List<String> deletedNativeEventIds = <String>[];
  final List<NativeEventUpsertInput> createdInputs = <NativeEventUpsertInput>[];
  final List<NativeEventUpsertInput> updatedInputs = <NativeEventUpsertInput>[];

  @override
  Future<bool> hasPermissions() async => permissionGranted;

  @override
  Future<bool> requestPermissions() async => permissionGranted;

  @override
  Future<List<NativeCalendarInfo>> listCalendars() async {
    if (!permissionGranted) {
      throw StateError('Calendar permission denied');
    }
    return List<NativeCalendarInfo>.of(calendars);
  }

  @override
  Future<List<NativeCalendarEventData>> fetchEvents(
    DateTime rangeStart,
    DateTime rangeEnd, {
    List<String>? calendarIds,
  }) async {
    if (!permissionGranted) {
      throw StateError('Calendar permission denied');
    }
    final allowedCalendars = calendarIds?.toSet();
    final startUtc = rangeStart.toUtc();
    final endUtc = rangeEnd.toUtc();
    return events.where((event) {
      if (allowedCalendars != null &&
          allowedCalendars.isNotEmpty &&
          !allowedCalendars.contains(event.nativeCalendarId)) {
        return false;
      }
      final overlaps =
          !event.startAt.toUtc().isAfter(endUtc) &&
          !event.endAt.toUtc().isBefore(startUtc);
      final recurringCandidate =
          event.rrule != null && !event.startAt.toUtc().isAfter(endUtc);
      return overlaps || recurringCandidate;
    }).toList();
  }

  @override
  Future<String> createEvent(NativeEventUpsertInput input) async {
    createdInputs.add(input);
    final newId = 'native-evt-${_nextId++}';
    events.add(
      NativeCalendarEventData(
        nativeEventId: newId,
        nativeCalendarId: input.nativeCalendarId,
        title: input.title,
        startAt: input.startAt,
        endAt: input.endAt,
        isAllDay: input.isAllDay,
        description: input.description,
        location: input.location,
        timezoneId: input.timezoneId ?? 'UTC',
        rrule: input.rrule,
        reminderMinutes: input.reminderMinutes,
      ),
    );
    return newId;
  }

  @override
  Future<void> updateEvent(
    String nativeEventId,
    NativeEventUpsertInput input, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  }) async {
    updatedInputs.add(input);
    final index = events.indexWhere((e) => e.nativeEventId == nativeEventId);
    if (index >= 0) {
      events[index] = NativeCalendarEventData(
        nativeEventId: nativeEventId,
        nativeCalendarId: input.nativeCalendarId,
        title: input.title,
        startAt: input.startAt,
        endAt: input.endAt,
        isAllDay: input.isAllDay,
        description: input.description,
        location: input.location,
        timezoneId: input.timezoneId ?? 'UTC',
        rrule: input.rrule,
        reminderMinutes: input.reminderMinutes,
      );
    }
  }

  @override
  Future<void> deleteEvent(
    String nativeEventId, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  }) async {
    deletedNativeEventIds.add(nativeEventId);
    if (scope == RecurrenceEditScope.allEvents) {
      events.removeWhere((e) => e.nativeEventId == nativeEventId);
    }
  }
}

/// Deterministic in-memory [ContactsGateway] for unit, widget, and E2E tests.
final class FakeContactsGateway implements ContactsGateway {
  FakeContactsGateway({
    this.permissionGranted = true,
    this.birthdays = const <ContactBirthday>[],
    this.participants = const <ContactParticipant>[],
  });

  bool permissionGranted;
  List<ContactBirthday> birthdays;
  List<ContactParticipant> participants;

  @override
  Future<bool> hasPermission() async => permissionGranted;

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<List<ContactBirthday>> fetchBirthdays() async {
    if (!permissionGranted) {
      return const <ContactBirthday>[];
    }
    return birthdays;
  }

  @override
  Future<List<ContactParticipant>> searchContacts(String query) async {
    if (!permissionGranted) {
      return const <ContactParticipant>[];
    }
    final q = query.trim().toLowerCase();
    return participants
        .where(
          (p) =>
              p.displayName.toLowerCase().contains(q) ||
              p.email.toLowerCase().contains(q),
        )
        .toList();
  }
}

/// Deterministic in-memory [NotificationPlatformAdapter] recording scheduled/canceled alerts.
final class FakeNotificationPlatformAdapter
    implements NotificationPlatformAdapter {
  bool initialized = false;
  bool permissionGranted = true;
  void Function(NotificationPayload payload)? _tapHandler;

  final Map<int, ScheduledNotificationRequest> scheduled =
      <int, ScheduledNotificationRequest>{};
  final List<int> canceledIds = <int>[];
  int cancelAllCount = 0;

  void simulateTap(NotificationPayload payload) {
    _tapHandler?.call(payload);
  }

  @override
  Future<void> initialize({
    void Function(NotificationPayload payload)? onNotificationTapped,
  }) async {
    initialized = true;
    _tapHandler = onNotificationTapped;
  }

  @override
  Future<bool> requestPermissions() async => permissionGranted;

  @override
  Future<void> schedule(ScheduledNotificationRequest request) async {
    scheduled[request.id] = request;
  }

  @override
  Future<void> cancel(int id) async {
    canceledIds.add(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    scheduled.clear();
  }

  @override
  Future<List<int>> getPendingNotificationIds() async {
    return scheduled.keys.toList();
  }
}
