// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/notifications/flutter_local_notifications_adapter.dart';
import 'package:ok_agenda/core/notifications/local_notification_service.dart';
import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/features/calendar/data/flutter_device_timezone_provider.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';

/// Native OS notification E2E test meant to run on a real Android emulator or
/// iOS simulator (`flutter test integration_test/native_notifications_e2e_test.dart -d <device>`).
///
/// Exercises the real [FlutterLocalNotificationsAdapter] (no fakes) to verify:
/// 1. Native plugin initialization & Android channel registration.
/// 2. Real `zonedSchedule` registration for both an event reminder and a task reminder.
/// 3. OS-reported `pendingNotificationRequests()` contains the scheduled IDs.
/// 4. Individual and global cancellation clears pending OS notifications cleanly.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Native E2E: schedules and cancels real OS local notifications for events and tasks',
    (tester) async {
      TimezoneService.ensureInitialized();
      final timezoneService = TimezoneService();
      final adapter = FlutterLocalNotificationsAdapter(
        timezoneService: timezoneService,
      );
      final service = LocalNotificationService(
        adapter: adapter,
        clock: const SystemClock(),
        deviceTimezoneProvider: const FlutterDeviceTimezoneProvider(),
        timezoneService: timezoneService,
      );
      addTearDown(() async {
        await service.cancelAll();
        await service.dispose();
      });

      await service.initialize();
      await service.cancelAll();

      final nowUtc = DateTime.now().toUtc();
      const eventNotifId = 71001;
      const taskNotifId = 71002;

      final scheduled = await service.rescheduleFromSources(
        notificationsEnabled: true,
        calendars: <CalendarAccount>[
          CalendarAccount(
            id: 'local-default',
            name: 'Mon agenda',
            colorHex: 0xFF2F7CF6,
            isVisible: true,
            createdAt: nowUtc,
          ),
        ],
        events: <CalendarEvent>[
          CalendarEvent(
            id: 'native-e2e-event',
            calendarId: 'local-default',
            title: 'Test Natif Événement',
            startAt: nowUtc.add(const Duration(minutes: 15)),
            endAt: nowUtc.add(const Duration(minutes: 45)),
            timezoneId: 'UTC',
            reminders: const <EventReminder>[
              EventReminder(
                id: 'rem-1',
                eventId: 'native-e2e-event',
                minutesBefore: 5,
                notificationId: eventNotifId,
              ),
            ],
            updatedAt: nowUtc,
          ),
        ],
        tasks: <TaskReminderSource>[
          TaskReminderSource(
            taskId: 'native-e2e-task',
            title: 'Test Natif Tâche',
            body: 'Rappel E2E natif',
            reminderAt: nowUtc.add(const Duration(minutes: 20)),
            notificationId: taskNotifId,
            isCompleted: false,
          ),
        ],
      );

      expect(scheduled, hasLength(2));

      // Verify OS actually registered both pending notifications.
      final pendingIds = await service.getPendingNotificationIds();
      expect(pendingIds, containsAll(<int>[eventNotifId, taskNotifId]));

      // Cancel a single notification and verify OS reflects removal.
      await service.cancelNotification(eventNotifId);
      final afterSingleCancel = await service.getPendingNotificationIds();
      expect(afterSingleCancel, isNot(contains(eventNotifId)));
      expect(afterSingleCancel, contains(taskNotifId));

      // Cancel all and verify queue is empty.
      await service.cancelAll();
      final afterCancelAll = await service.getPendingNotificationIds();
      expect(afterCancelAll, isEmpty);
    },
  );
}
