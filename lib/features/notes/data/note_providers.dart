// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/features/notes/data/note_repository_impl.dart';
import 'package:ok_agenda/features/notes/domain/note_repository.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/tasks/data/task_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'note_providers.g.dart';

/// Provides the Drift-backed [NoteRepository] with local media storage,
/// task conversion, and local notification hooks.
@Riverpod(keepAlive: true)
NoteRepository noteRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final clock = ref.watch(clockProvider);
  final mediaStorage = ref.watch(localMediaStorageProvider);
  final taskRepository = ref.watch(taskRepositoryProvider);
  final notificationService = ref.watch(localNotificationServiceProvider);
  final settingsRepository = ref.watch(settingsRepositoryProvider);

  return NoteRepositoryImpl(
    noteDao: db.noteDao,
    clock: clock,
    mediaStorage: mediaStorage,
    taskRepository: taskRepository,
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
