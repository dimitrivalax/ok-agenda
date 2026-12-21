// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/core/notifications/notification_platform_adapter.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:timezone/timezone.dart' as tz;

/// Production [NotificationPlatformAdapter] backed by `flutter_local_notifications`.
///
/// This adapter is the only file in the codebase allowed to import
/// `package:flutter_local_notifications/flutter_local_notifications.dart`.
final class FlutterLocalNotificationsAdapter
    implements NotificationPlatformAdapter {
  FlutterLocalNotificationsAdapter({
    FlutterLocalNotificationsPlugin? plugin,
    TimezoneService? timezoneService,
    this.androidDefaultIcon = '@mipmap/ic_launcher',
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _timezoneService = timezoneService ?? TimezoneService();

  final FlutterLocalNotificationsPlugin _plugin;
  final TimezoneService _timezoneService;
  final String androidDefaultIcon;

  @override
  Future<void> initialize({
    void Function(NotificationPayload payload)? onNotificationTapped,
  }) async {
    final settings = InitializationSettings(
      android: AndroidInitializationSettings(androidDefaultIcon),
      iOS: const DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
      macOS: const DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final parsed = NotificationPayload.tryParse(response.payload);
        if (parsed != null) {
          onNotificationTapped?.call(parsed);
        }
      },
    );

    // Register the 3 required high-importance Android notification channels.
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      for (final channel in NotificationChannelType.values) {
        await androidPlugin.createNotificationChannel(
          AndroidNotificationChannel(
            channel.channelId,
            channel.channelName,
            description: channel.channelDescription,
            importance: Importance.high,
          ),
        );
      }
    }
  }

  @override
  Future<bool> requestPermissions() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      return granted ?? true;
    }

    final iosPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (iosPlugin != null) {
      final granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  @override
  Future<void> schedule(ScheduledNotificationRequest request) async {
    final location = _timezoneService.resolveLocation(request.timezoneId);
    final zonedDate = tz.TZDateTime.from(request.scheduledAt.toUtc(), location);

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        request.channel.channelId,
        request.channel.channelName,
        channelDescription: request.channel.channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        presentBanner: true,
        presentList: true,
      ),
    );

    final scheduleMode = await _resolveAndroidScheduleMode();
    try {
      await _plugin.zonedSchedule(
        id: request.id,
        title: request.title,
        body: request.body,
        scheduledDate: zonedDate,
        notificationDetails: details,
        androidScheduleMode: scheduleMode,
        payload: request.payload.toJsonString(),
      );
    } catch (_) {
      if (scheduleMode == AndroidScheduleMode.inexactAllowWhileIdle) {
        rethrow;
      }
      await _plugin.zonedSchedule(
        id: request.id,
        title: request.title,
        body: request.body,
        scheduledDate: zonedDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: request.payload.toJsonString(),
      );
    }
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<NotificationPayload?> getLaunchNotificationPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) {
      return null;
    }
    return NotificationPayload.tryParse(details.notificationResponse?.payload);
  }

  @override
  Future<List<int>> getPendingNotificationIds() async {
    final pending = await _plugin.pendingNotificationRequests();
    return pending.map((p) => p.id).toList();
  }

  Future<AndroidScheduleMode> _resolveAndroidScheduleMode() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }
    try {
      final canScheduleExact = await androidPlugin
          .canScheduleExactNotifications();
      if (canScheduleExact ?? false) {
        return AndroidScheduleMode.exactAllowWhileIdle;
      }
    } catch (_) {
      // Fall back gracefully when exact alarm check is unavailable.
    }
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }
}
