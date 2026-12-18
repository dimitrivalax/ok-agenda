// SPDX-License-Identifier: EUPL-1.2

import 'dart:convert';

/// Android notification channels required by `01-ARCHITECTURE-TECHNIQUE.md` section 6.
enum NotificationChannelType {
  events(
    channelId: 'ok_agenda_events',
    channelName: 'Événements',
    channelDescription: "Rappels d'événements locaux et anniversaires",
  ),
  tasks(
    channelId: 'ok_agenda_tasks',
    channelName: 'À faire',
    channelDescription: 'Rappels de tâches',
  ),
  notes(
    channelId: 'ok_agenda_notes',
    channelName: 'Notes',
    channelDescription: 'Rappels de notes',
  );

  const NotificationChannelType({
    required this.channelId,
    required this.channelName,
    required this.channelDescription,
  });

  final String channelId;
  final String channelName;
  final String channelDescription;
}

/// Entity target type carried inside a notification tap routing payload.
enum NotificationTargetType {
  event('event'),
  task('task'),
  note('note');

  const NotificationTargetType(this.jsonValue);

  final String jsonValue;

  static NotificationTargetType? tryParse(String? value) {
    return switch (value) {
      'event' => NotificationTargetType.event,
      'task' => NotificationTargetType.task,
      'note' => NotificationTargetType.note,
      _ => null,
    };
  }
}

/// Typed JSON payload attached to every local notification for GoRouter navigation:
/// `{"type": "event"|"task"|"note", "id": "<uuid>"}`.
final class NotificationPayload {
  const NotificationPayload({required this.type, required this.id});

  final NotificationTargetType type;
  final String id;

  String toJsonString() {
    return jsonEncode(<String, String>{'type': type.jsonValue, 'id': id});
  }

  /// Resolves the GoRouter destination path defined in `01-ARCHITECTURE-TECHNIQUE.md` section 4.
  String toRoutePath() {
    return switch (type) {
      NotificationTargetType.event => '/calendar/event/$id',
      NotificationTargetType.task => '/tasks/$id',
      NotificationTargetType.note => '/notes/$id',
    };
  }

  /// Defensively parses a JSON payload string, returning `null` if invalid.
  static NotificationPayload? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      final type = NotificationTargetType.tryParse(decoded['type'] as String?);
      final id = (decoded['id'] as String?)?.trim();
      if (type == null || id == null || id.isEmpty) {
        return null;
      }
      return NotificationPayload(type: type, id: id);
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NotificationPayload && other.type == type && other.id == id;
  }

  @override
  int get hashCode => Object.hash(type, id);

  @override
  String toString() => 'NotificationPayload(type: ${type.jsonValue}, id: $id)';
}

/// Concrete local notification request scheduled on the platform adapter.
final class ScheduledNotificationRequest {
  const ScheduledNotificationRequest({
    required this.id,
    required this.channel,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.timezoneId,
    required this.payload,
  });

  final int id;
  final NotificationChannelType channel;
  final String title;
  final String body;

  /// Trigger timestamp in UTC.
  final DateTime scheduledAt;

  /// Target IANA timezone identifier for zoned scheduling.
  final String timezoneId;

  final NotificationPayload payload;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ScheduledNotificationRequest &&
            other.id == id &&
            other.channel == channel &&
            other.title == title &&
            other.body == body &&
            other.scheduledAt == scheduledAt &&
            other.timezoneId == timezoneId &&
            other.payload == payload;
  }

  @override
  int get hashCode =>
      Object.hash(id, channel, title, body, scheduledAt, timezoneId, payload);
}

/// Lightweight reminder input for a task scheduled by [LocalNotificationService].
final class TaskReminderSource {
  const TaskReminderSource({
    required this.taskId,
    required this.title,
    required this.reminderAt,
    this.body = '',
    this.notificationId,
    this.isCompleted = false,
  });

  final String taskId;
  final String title;
  final String body;
  final DateTime? reminderAt;
  final int? notificationId;
  final bool isCompleted;
}

/// Lightweight reminder input for a note scheduled by [LocalNotificationService].
final class NoteReminderSource {
  const NoteReminderSource({
    required this.noteId,
    required this.title,
    required this.reminderAt,
    this.body = '',
    this.reminderRrule,
    this.notificationId,
    this.isArchived = false,
  });

  final String noteId;
  final String title;
  final String body;
  final DateTime? reminderAt;
  final String? reminderRrule;
  final int? notificationId;
  final bool isArchived;
}
