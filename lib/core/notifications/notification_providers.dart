// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/notifications/flutter_local_notifications_adapter.dart';
import 'package:ok_agenda/core/notifications/local_notification_service.dart';
import 'package:ok_agenda/core/notifications/notification_platform_adapter.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_providers.g.dart';

/// Platform notification adapter provider (overridable with fakes in tests).
@Riverpod(keepAlive: true)
NotificationPlatformAdapter notificationPlatformAdapter(Ref ref) {
  final timezoneService = ref.watch(timezoneServiceProvider);
  return FlutterLocalNotificationsAdapter(timezoneService: timezoneService);
}

/// Singleton [LocalNotificationService] provider.
@Riverpod(keepAlive: true)
LocalNotificationService localNotificationService(Ref ref) {
  final adapter = ref.watch(notificationPlatformAdapterProvider);
  final clock = ref.watch(clockProvider);
  final deviceTimezoneProvider = ref.watch(deviceTimezoneProviderProvider);
  final timezoneService = ref.watch(timezoneServiceProvider);
  final rruleEngine = ref.watch(rruleEngineProvider);

  final service = LocalNotificationService(
    adapter: adapter,
    clock: clock,
    deviceTimezoneProvider: deviceTimezoneProvider,
    timezoneService: timezoneService,
    rruleEngine: rruleEngine,
  );
  ref.onDispose(() {
    unawaited(service.dispose());
  });
  return service;
}
