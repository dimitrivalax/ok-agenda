// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/notifications/notification_models.dart';

/// Platform abstraction isolating `flutter_local_notifications` so scheduling
/// logic stays 100 % unit-testable with fakes/mocks.
abstract interface class NotificationPlatformAdapter {
  /// Initializes the platform notification plugin and registers Android channels.
  Future<void> initialize({
    void Function(NotificationPayload payload)? onNotificationTapped,
  });

  /// Requests OS notification permission (Android 13+ / iOS).
  Future<bool> requestPermissions();

  /// Schedules a single zoned local notification.
  Future<void> schedule(ScheduledNotificationRequest request);

  /// Cancels a single notification by its integer [id].
  Future<void> cancel(int id);

  /// Cancels all scheduled and active notifications.
  Future<void> cancelAll();

  /// Returns the notification payload that cold-launched the app, if any.
  Future<NotificationPayload?> getLaunchNotificationPayload();

  /// Returns IDs of all currently pending scheduled notifications.
  Future<List<int>> getPendingNotificationIds();
}
