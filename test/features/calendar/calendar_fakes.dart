// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/core/notifications/notification_platform_adapter.dart';
import 'package:ok_agenda/core/storage/image_picker_gateway.dart';
import 'package:ok_agenda/core/storage/local_media_storage.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';
import 'package:path/path.dart' as p;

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
  NotificationPayload? launchPayload;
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
  Future<NotificationPayload?> getLaunchNotificationPayload() async {
    final payload = launchPayload;
    launchPayload = null;
    return payload;
  }

  @override
  Future<List<int>> getPendingNotificationIds() async {
    return scheduled.keys.toList();
  }
}

/// Deterministic [ImagePickerGateway] returning configured file paths in tests.
final class FakeImagePickerGateway implements ImagePickerGateway {
  FakeImagePickerGateway({this.nextImagePath});

  String? nextImagePath;
  final List<MediaPickSource> requestedSources = <MediaPickSource>[];

  @override
  Future<String?> pickImage(MediaPickSource source) async {
    requestedSources.add(source);
    return nextImagePath;
  }
}

/// FakeAsync-safe [LocalMediaStorage] backed by synchronous `dart:io` calls
/// so `testWidgets` never blocks on real I/O event-loop futures.
final class FakeLocalMediaStorage implements LocalMediaStorage {
  FakeLocalMediaStorage(this.rootDir);

  final Directory rootDir;
  int _counter = 0;

  @override
  Future<String> copyImageToStorage(
    String sourcePath, {
    String subdirectory = 'events',
  }) async {
    final targetDir = Directory(p.join(rootDir.path, 'media', subdirectory));
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }
    final ext = p.extension(sourcePath).isEmpty
        ? '.png'
        : p.extension(sourcePath);
    final dest = p.join(targetDir.path, 'img_${++_counter}$ext');
    File(sourcePath).copySync(dest);
    return dest;
  }

  @override
  Future<bool> deleteImage(String storedPath) async {
    final file = File(storedPath);
    if (!file.existsSync()) {
      return false;
    }
    file.deleteSync();
    return true;
  }

  @override
  Future<bool> exists(String storedPath) async => File(storedPath).existsSync();

  @override
  Future<int> cleanupOrphanedImages(
    Set<String> referencedPaths, {
    String? subdirectory,
  }) async => 0;
}
