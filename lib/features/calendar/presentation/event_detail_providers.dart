// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter/foundation.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'event_detail_providers.g.dart';

/// Lightweight UI projection of a note linked to a calendar event.
@immutable
final class LinkedEventNote {
  const LinkedEventNote({
    required this.id,
    required this.title,
    required this.plainText,
    required this.isPinned,
  });

  final String id;
  final String title;
  final String plainText;
  final bool isPinned;
}

/// Reactive stream of a single [CalendarEvent] by ID for `EventDetailScreen`.
@riverpod
Stream<CalendarEvent?> eventDetail(Ref ref, String eventId) {
  return ref.watch(calendarRepositoryProvider).watchEventById(eventId);
}

/// Reactive stream of non-archived notes linked to [eventId] (`notes.linked_event_id`).
@riverpod
Stream<List<LinkedEventNote>> linkedNotesForEvent(Ref ref, String eventId) {
  return ref
      .watch(appDatabaseProvider)
      .noteDao
      .watchNotesForEvent(eventId)
      .map(
        (rows) => rows
            .map(
              (row) => LinkedEventNote(
                id: row.id,
                title: row.title,
                plainText: row.plainText,
                isPinned: row.isPinned,
              ),
            )
            .toList(),
      );
}

/// Action controller encapsulating Duplicate, Ignore/Unignore, and Delete mutations
/// triggered from `EventDetailScreen`.
@riverpod
class EventDetailActions extends _$EventDetailActions {
  static const Uuid _uuid = Uuid();

  @override
  void build() {}

  /// Creates an independent duplicate of [event] (including copying any local image).
  Future<CalendarEvent> duplicateEvent(CalendarEvent event) async {
    final repo = ref.read(calendarRepositoryProvider);
    final clock = ref.read(clockProvider);
    final mediaStorage = ref.read(localMediaStorageProvider);
    final newEventId = _uuid.v4();

    String? copiedImagePath;
    if (event.imagePath != null && event.imagePath!.trim().isNotEmpty) {
      if (await mediaStorage.exists(event.imagePath!)) {
        try {
          copiedImagePath = await mediaStorage.copyImageToStorage(
            event.imagePath!,
            subdirectory: 'events',
          );
        } catch (_) {
          copiedImagePath = null;
        }
      }
    }

    final copiedReminders = event.reminders.map((r) {
      return EventReminder(
        id: _uuid.v4(),
        eventId: newEventId,
        minutesBefore: r.minutesBefore,
        notificationId: EventFormController.buildNotificationId(
          newEventId,
          r.minutesBefore,
        ),
      );
    }).toList();

    final duplicate = event.copyWith(
      id: newEventId,
      nativeEventId: null,
      imagePath: copiedImagePath,
      reminders: copiedReminders,
      isIgnored: false,
      isDeleted: false,
      updatedAt: clock.now().toUtc(),
    );
    return repo.saveEvent(duplicate);
  }

  /// Toggles the `isIgnored` state of [event].
  Future<void> toggleIgnored(CalendarEvent event) {
    return ref
        .read(calendarRepositoryProvider)
        .setEventIgnored(event.id, isIgnored: !event.isIgnored);
  }

  /// Deletes [event] (or a single occurrence / tail of a recurring series).
  Future<void> deleteEvent(
    CalendarEvent event, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  }) {
    return ref
        .read(calendarRepositoryProvider)
        .deleteEvent(
          event.id,
          scope: scope,
          occurrenceStart: occurrenceStart ?? event.startAt,
        );
  }
}
