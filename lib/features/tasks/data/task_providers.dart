// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/tasks/data/task_repository_impl.dart';
import 'package:ok_agenda/features/tasks/domain/task_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'task_providers.g.dart';

/// Provides the Drift-backed [TaskRepository] with recurrence & local notification hooks.
@Riverpod(keepAlive: true)
TaskRepository taskRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final clock = ref.watch(clockProvider);
  final rruleEngine = ref.watch(rruleEngineProvider);
  final calendarRepository = ref.watch(calendarRepositoryProvider);
  final notificationService = ref.watch(localNotificationServiceProvider);
  final settingsRepository = ref.watch(settingsRepositoryProvider);

  return TaskRepositoryImpl(
    taskDao: db.taskDao,
    rruleEngine: rruleEngine,
    clock: clock,
    calendarRepository: calendarRepository,
    onCancelNotifications: notificationService.cancelNotifications,
    onScheduleChanged: () async {
      final settings = await settingsRepository.getSettings();
      await notificationService.rescheduleFromDatabase(
        calendarDao: db.calendarDao,
        taskDao: db.taskDao,
        noteDao: db.noteDao,
        notificationsEnabled: settings.notificationsEnabled,
        allDayReminderMinutes: settings.allDayReminderMinutes,
      );
    },
  );
}
