// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/daos/task_dao.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/notifications/local_notification_service.dart';
import 'package:ok_agenda/features/calendar/data/calendar_repository_impl.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/tasks/data/task_mappers.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/domain/task_repository.dart';
import 'package:uuid/uuid.dart';

/// Drift-backed implementation of [TaskRepository] (`07-SPEC-A-FAIRE.md`).
final class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl({
    required this._taskDao,
    required this._rruleEngine,
    required this._clock,
    this._calendarRepository,
    this._onCancelNotifications,
    this._onScheduleChanged,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final TaskDao _taskDao;
  final RruleEngine _rruleEngine;
  final Clock _clock;
  final CalendarRepository? _calendarRepository;
  final CancelNotificationsCallback? _onCancelNotifications;
  final RescheduleNotificationsCallback? _onScheduleChanged;
  final Uuid _uuid;

  // ---------------------------------------------------------------------------
  // Task lists
  // ---------------------------------------------------------------------------

  @override
  Stream<List<TaskList>> watchTaskLists() {
    return _taskDao.watchTaskLists().map(
      (rows) => rows.map(TaskMappers.taskListFromRow).toList(),
    );
  }

  @override
  Future<List<TaskList>> getTaskLists() async {
    final rows = await _taskDao.getTaskLists();
    return rows.map(TaskMappers.taskListFromRow).toList();
  }

  @override
  Future<TaskList> saveTaskList(TaskList list) async {
    final normalized = list.id.trim().isEmpty
        ? list.copyWith(id: _uuid.v4(), createdAt: _clock.now().toUtc())
        : list;
    await _taskDao.upsertTaskList(TaskMappers.taskListToCompanion(normalized));
    return normalized;
  }

  @override
  Future<void> deleteTaskList(String listId, {bool deleteTasks = false}) async {
    if (deleteTasks) {
      final listTasks = await _taskDao.getTasksForList(listId);
      final notifIds = listTasks
          .map((t) => t.notificationId)
          .whereType<int>()
          .toList();
      if (notifIds.isNotEmpty) {
        await _onCancelNotifications?.call(notifIds);
      }
      await _taskDao.deleteTasksForList(listId);
    }
    // Foreign key `ON DELETE SET NULL` keeps remaining tasks uncategorized.
    await _taskDao.deleteTaskList(listId);
    if (deleteTasks) {
      await _onScheduleChanged?.call();
    }
  }

  // ---------------------------------------------------------------------------
  // Tasks
  // ---------------------------------------------------------------------------

  @override
  Stream<List<TaskItem>> watchAllTasks() {
    late final StreamController<List<TaskItem>> controller;
    StreamSubscription<List<TaskRow>>? tasksSub;
    StreamSubscription<List<SubtaskRow>>? subtasksSub;

    List<TaskRow>? latestTasks;
    List<SubtaskRow>? latestSubtasks;

    void emitIfReady() {
      if (controller.isClosed ||
          latestTasks == null ||
          latestSubtasks == null) {
        return;
      }
      final subtasksByTask = <String, List<SubTask>>{};
      for (final row in latestSubtasks!) {
        subtasksByTask
            .putIfAbsent(row.taskId, () => <SubTask>[])
            .add(TaskMappers.subtaskFromRow(row));
      }
      final items = latestTasks!
          .map(
            (row) => TaskMappers.taskFromRow(
              row,
              subtasks: subtasksByTask[row.id] ?? const <SubTask>[],
            ),
          )
          .toList();
      controller.add(items);
    }

    controller = StreamController<List<TaskItem>>(
      onListen: () {
        tasksSub = _taskDao.watchTasks().listen((rows) {
          latestTasks = rows;
          emitIfReady();
        }, onError: controller.addError);
        subtasksSub = _taskDao.watchAllSubtasks().listen((rows) {
          latestSubtasks = rows;
          emitIfReady();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await tasksSub?.cancel();
        await subtasksSub?.cancel();
        await controller.close();
      },
    );

    return controller.stream;
  }

  @override
  Stream<TaskItem?> watchTaskById(String taskId) {
    late final StreamController<TaskItem?> controller;
    StreamSubscription<TaskRow?>? taskSub;
    StreamSubscription<List<SubtaskRow>>? subtasksSub;

    TaskRow? latestTask;
    var taskLoaded = false;
    List<SubtaskRow>? latestSubtasks;

    void emitIfReady() {
      if (controller.isClosed || !taskLoaded) {
        return;
      }
      if (latestTask == null) {
        controller.add(null);
        return;
      }
      if (latestSubtasks == null) {
        return;
      }
      controller.add(
        TaskMappers.taskFromRow(
          latestTask!,
          subtasks: latestSubtasks!.map(TaskMappers.subtaskFromRow).toList(),
        ),
      );
    }

    controller = StreamController<TaskItem?>(
      onListen: () {
        taskSub = _taskDao.watchTaskById(taskId).listen((row) {
          latestTask = row;
          taskLoaded = true;
          emitIfReady();
        }, onError: controller.addError);
        subtasksSub = _taskDao.watchSubtasksForTask(taskId).listen((rows) {
          latestSubtasks = rows;
          emitIfReady();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await taskSub?.cancel();
        await subtasksSub?.cancel();
        await controller.close();
      },
    );

    return controller.stream;
  }

  @override
  Future<TaskItem?> getTaskById(String taskId) async {
    final row = await _taskDao.getTaskById(taskId);
    if (row == null) {
      return null;
    }
    final subtaskRows = await _taskDao.getSubtasksForTask(taskId);
    return TaskMappers.taskFromRow(
      row,
      subtasks: subtaskRows.map(TaskMappers.subtaskFromRow).toList(),
    );
  }

  @override
  Future<TaskItem> saveTask(TaskItem task) async {
    final nowUtc = _clock.now().toUtc();
    final taskId = task.id.trim().isEmpty ? _uuid.v4() : task.id;
    final previous = await _taskDao.getTaskById(taskId);

    final int? effectiveNotificationId;
    if (task.reminderAt != null && !task.isCompleted) {
      effectiveNotificationId =
          task.notificationId ??
          previous?.notificationId ??
          buildTaskNotificationId(taskId);
    } else {
      effectiveNotificationId = null;
    }

    final normalizedSubtasks = <SubTask>[
      for (var i = 0; i < task.subtasks.length; i++)
        task.subtasks[i].copyWith(
          id: task.subtasks[i].id.trim().isEmpty
              ? _uuid.v4()
              : task.subtasks[i].id,
          taskId: taskId,
          sortOrder: i,
        ),
    ];

    final saved = task.copyWith(
      id: taskId,
      title: task.title.trim(),
      description: task.description?.trim().isEmpty == true
          ? null
          : task.description?.trim(),
      rrule: task.rrule?.trim().isEmpty == true ? null : task.rrule?.trim(),
      notificationId: effectiveNotificationId,
      updatedAt: nowUtc,
      subtasks: normalizedSubtasks,
    );

    await _taskDao.upsertTask(TaskMappers.taskToCompanion(saved));
    await _taskDao.replaceSubtasksForTask(
      taskId,
      normalizedSubtasks.map(TaskMappers.subtaskToCompanion).toList(),
    );

    if (previous?.notificationId != null &&
        previous!.notificationId != effectiveNotificationId) {
      await _onCancelNotifications?.call(<int>[previous.notificationId!]);
    }
    await _onScheduleChanged?.call();

    return saved;
  }

  @override
  Future<TaskCompletionResult?> toggleTaskCompleted(
    String taskId, {
    bool? forceCompleted,
  }) async {
    final existing = await getTaskById(taskId);
    if (existing == null) {
      return null;
    }

    final nowUtc = _clock.now().toUtc();
    final nextCompleted = forceCompleted ?? !existing.isCompleted;
    if (nextCompleted == existing.isCompleted) {
      return TaskCompletionResult(task: existing);
    }

    final updatedTask = existing.copyWith(
      isCompleted: nextCompleted,
      completedAt: nextCompleted ? nowUtc : null,
      notificationId: !nextCompleted && existing.reminderAt != null
          ? (existing.notificationId ?? buildTaskNotificationId(existing.id))
          : existing.notificationId,
      updatedAt: nowUtc,
    );

    if (!nextCompleted &&
        existing.reminderAt != null &&
        existing.notificationId == null) {
      await _taskDao.upsertTask(TaskMappers.taskToCompanion(updatedTask));
    } else {
      await _taskDao.setTaskCompleted(
        existing.id,
        isCompleted: nextCompleted,
        updatedAtMs: nowUtc.millisecondsSinceEpoch,
        completedAtMs: nextCompleted ? nowUtc.millisecondsSinceEpoch : null,
      );
    }

    if (nextCompleted && existing.notificationId != null) {
      await _onCancelNotifications?.call(<int>[existing.notificationId!]);
    }

    TaskItem? nextOccurrence;
    if (nextCompleted && existing.isRecurring) {
      nextOccurrence = _buildNextRecurringOccurrence(existing, nowUtc);
      if (nextOccurrence != null) {
        await _taskDao.upsertTask(TaskMappers.taskToCompanion(nextOccurrence));
        if (nextOccurrence.subtasks.isNotEmpty) {
          await _taskDao.replaceSubtasksForTask(
            nextOccurrence.id,
            nextOccurrence.subtasks
                .map(TaskMappers.subtaskToCompanion)
                .toList(),
          );
        }
      }
    }

    await _onScheduleChanged?.call();
    return TaskCompletionResult(
      task: updatedTask,
      nextRecurringTask: nextOccurrence,
      previousCompletedAt: existing.completedAt,
    );
  }

  @override
  Future<void> undoTaskCompletion(TaskCompletionResult result) async {
    final nowUtc = _clock.now().toUtc();
    final previousCompleted = !result.task.isCompleted;
    await _taskDao.setTaskCompleted(
      result.task.id,
      isCompleted: previousCompleted,
      updatedAtMs: nowUtc.millisecondsSinceEpoch,
      completedAtMs: previousCompleted
          ? (result.previousCompletedAt ?? nowUtc)
                .toUtc()
                .millisecondsSinceEpoch
          : null,
    );

    final spawned = result.nextRecurringTask;
    if (spawned != null) {
      if (spawned.notificationId != null) {
        await _onCancelNotifications?.call(<int>[spawned.notificationId!]);
      }
      await _taskDao.deleteTask(spawned.id);
    }

    await _onScheduleChanged?.call();
  }

  @override
  Future<void> postponeTask(
    String taskId,
    DateTime newDueAt, {
    bool? hasDueTime,
  }) async {
    final existing = await getTaskById(taskId);
    if (existing == null) {
      return;
    }

    final nextHasDueTime = hasDueTime ?? existing.hasDueTime;
    final normalizedDueUtc = nextHasDueTime
        ? newDueAt.toUtc()
        : DateTime.utc(newDueAt.year, newDueAt.month, newDueAt.day);

    DateTime? nextReminderAt = existing.reminderAt;
    if (existing.reminderAt != null && existing.dueAt != null) {
      final offset = existing.dueAt!.toUtc().difference(
        existing.reminderAt!.toUtc(),
      );
      nextReminderAt = normalizedDueUtc.subtract(offset);
    }

    await saveTask(
      existing.copyWith(
        dueAt: normalizedDueUtc,
        hasDueTime: nextHasDueTime,
        reminderAt: nextReminderAt,
      ),
    );
  }

  @override
  Future<void> moveTaskToList(String taskId, String? listId) async {
    final existing = await getTaskById(taskId);
    if (existing == null) {
      return;
    }
    await saveTask(existing.copyWith(listId: listId));
  }

  @override
  Future<TaskItem?> deleteTask(String taskId) async {
    final existing = await getTaskById(taskId);
    if (existing == null) {
      return null;
    }
    if (existing.notificationId != null) {
      await _onCancelNotifications?.call(<int>[existing.notificationId!]);
    }
    await _taskDao.deleteTask(taskId);
    await _onScheduleChanged?.call();
    return existing;
  }

  @override
  Future<void> restoreTask(TaskItem snapshot) async {
    await saveTask(snapshot);
  }

  @override
  Future<TaskItem?> duplicateTask(String taskId) async {
    final existing = await getTaskById(taskId);
    if (existing == null) {
      return null;
    }
    final nowUtc = _clock.now().toUtc();
    final newId = _uuid.v4();
    final copiedSubtasks = <SubTask>[
      for (var i = 0; i < existing.subtasks.length; i++)
        SubTask(
          id: _uuid.v4(),
          taskId: newId,
          title: existing.subtasks[i].title,
          isCompleted: false,
          sortOrder: i,
        ),
    ];

    final duplicate = existing.copyWith(
      id: newId,
      isCompleted: false,
      completedAt: null,
      notificationId: existing.reminderAt != null
          ? buildTaskNotificationId(newId)
          : null,
      createdAt: nowUtc,
      updatedAt: nowUtc,
      subtasks: copiedSubtasks,
    );
    return saveTask(duplicate);
  }

  @override
  Future<String?> convertTaskToEvent(
    String taskId, {
    String? calendarId,
  }) async {
    final calendarRepo = _calendarRepository;
    if (calendarRepo == null) {
      return null;
    }
    final task = await getTaskById(taskId);
    if (task == null) {
      return null;
    }

    final nowUtc = _clock.now().toUtc();
    final isAllDay = task.dueAt == null || !task.hasDueTime;
    final DateTime startAt;
    final DateTime endAt;

    if (isAllDay) {
      final base = task.dueAt?.toUtc() ?? nowUtc;
      startAt = DateTime.utc(base.year, base.month, base.day);
      endAt = startAt.add(const Duration(days: 1));
    } else {
      startAt = task.dueAt!.toUtc();
      endAt = startAt.add(const Duration(hours: 1));
    }

    final eventId = _uuid.v4();
    final reminders = <EventReminder>[];
    if (task.reminderAt != null) {
      final minutesBefore = startAt
          .difference(task.reminderAt!.toUtc())
          .inMinutes;
      final clamped = minutesBefore < 0 ? 0 : minutesBefore;
      reminders.add(
        EventReminder(
          id: _uuid.v4(),
          eventId: eventId,
          minutesBefore: clamped,
          notificationId: buildTaskNotificationId('$eventId:$clamped'),
        ),
      );
    }

    final event = CalendarEvent(
      id: eventId,
      calendarId: calendarId ?? DatabaseDefaults.defaultCalendarId,
      eventType: CalendarEventType.defaultEvent,
      title: task.title,
      description: task.description,
      isAllDay: isAllDay,
      startAt: startAt,
      endAt: endAt,
      timezoneId: 'UTC',
      rrule: task.rrule,
      priority: task.priority,
      reminders: reminders,
      updatedAt: nowUtc,
    );

    final saved = await calendarRepo.saveEvent(event);
    return saved.id;
  }

  // ---------------------------------------------------------------------------
  // Subtasks
  // ---------------------------------------------------------------------------

  @override
  Future<SubTask> addSubtask(String taskId, String title) async {
    final trimmed = title.trim();
    final existing = await _taskDao.getSubtasksForTask(taskId);
    final nextOrder = existing.isEmpty ? 0 : existing.last.sortOrder + 1;
    final subtask = SubTask(
      id: _uuid.v4(),
      taskId: taskId,
      title: trimmed,
      isCompleted: false,
      sortOrder: nextOrder,
    );
    await _taskDao.upsertSubtask(TaskMappers.subtaskToCompanion(subtask));
    return subtask;
  }

  @override
  Future<void> toggleSubtask(
    String subtaskId, {
    required bool isCompleted,
  }) async {
    final row = await _taskDao.getSubtaskById(subtaskId);
    if (row == null) {
      return;
    }
    await _taskDao.upsertSubtask(
      TaskMappers.subtaskToCompanion(
        TaskMappers.subtaskFromRow(row).copyWith(isCompleted: isCompleted),
      ),
    );
  }

  @override
  Future<void> updateSubtaskTitle(String subtaskId, String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final row = await _taskDao.getSubtaskById(subtaskId);
    if (row == null) {
      return;
    }
    await _taskDao.upsertSubtask(
      TaskMappers.subtaskToCompanion(
        TaskMappers.subtaskFromRow(row).copyWith(title: trimmed),
      ),
    );
  }

  @override
  Future<void> deleteSubtask(String subtaskId) async {
    await _taskDao.deleteSubtask(subtaskId);
  }

  @override
  Future<void> reorderSubtasks(
    String taskId,
    List<String> orderedSubtaskIds,
  ) async {
    final existing = await _taskDao.getSubtasksForTask(taskId);
    if (existing.isEmpty) {
      return;
    }
    final byId = <String, SubTask>{
      for (final row in existing) row.id: TaskMappers.subtaskFromRow(row),
    };
    final reordered = <SubTask>[];
    final seen = <String>{};
    for (final id in orderedSubtaskIds) {
      final item = byId[id];
      if (item != null && seen.add(id)) {
        reordered.add(item.copyWith(sortOrder: reordered.length));
      }
    }
    // Append any subtasks missing from orderedSubtaskIds to guarantee zero data loss.
    for (final row in existing) {
      if (seen.add(row.id)) {
        reordered.add(
          TaskMappers.subtaskFromRow(row).copyWith(sortOrder: reordered.length),
        );
      }
    }
    await _taskDao.replaceSubtasksForTask(
      taskId,
      reordered.map(TaskMappers.subtaskToCompanion).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  TaskItem? _buildNextRecurringOccurrence(TaskItem completed, DateTime nowUtc) {
    final spec = RruleSpec.tryParse(completed.rrule);
    if (spec == null) {
      return null;
    }
    if (spec.count != null && spec.count! <= 1) {
      return null;
    }

    final anchorUtc =
        completed.dueAt?.toUtc() ??
        DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
    final synthetic = CalendarEvent(
      id: completed.id,
      calendarId: DatabaseDefaults.defaultCalendarId,
      title: completed.title,
      isAllDay: !completed.hasDueTime,
      startAt: anchorUtc,
      endAt: anchorUtc.add(const Duration(hours: 1)),
      timezoneId: 'UTC',
      rrule: completed.rrule,
      updatedAt: nowUtc,
    );

    final horizonEnd = anchorUtc.add(const Duration(days: 366 * 5));
    final occurrences = _rruleEngine.expand(synthetic, anchorUtc, horizonEnd);
    EventOccurrence? nextOcc;
    for (final occ in occurrences) {
      if (occ.startAt.isAfter(anchorUtc)) {
        nextOcc = occ;
        break;
      }
    }
    if (nextOcc == null) {
      return null;
    }

    final nextRrule = spec.count != null
        ? spec.copyWith(count: spec.count! - 1).toRruleString()
        : completed.rrule;

    final nextDueUtc = nextOcc.startAt.toUtc();
    DateTime? nextReminderAt;
    if (completed.reminderAt != null && completed.dueAt != null) {
      final offset = completed.dueAt!.toUtc().difference(
        completed.reminderAt!.toUtc(),
      );
      nextReminderAt = nextDueUtc.subtract(offset);
    }

    final nextId = _uuid.v4();
    final resetSubtasks = <SubTask>[
      for (var i = 0; i < completed.subtasks.length; i++)
        SubTask(
          id: _uuid.v4(),
          taskId: nextId,
          title: completed.subtasks[i].title,
          isCompleted: false,
          sortOrder: i,
        ),
    ];

    return completed.copyWith(
      id: nextId,
      isCompleted: false,
      completedAt: null,
      dueAt: nextDueUtc,
      reminderAt: nextReminderAt,
      notificationId: nextReminderAt != null
          ? buildTaskNotificationId(nextId)
          : null,
      rrule: nextRrule,
      createdAt: nowUtc,
      updatedAt: nowUtc,
      subtasks: resetSubtasks,
    );
  }

  /// Generates a stable positive 31-bit notification identifier for a task,
  /// consistent with [LocalNotificationService.generateNotificationId].
  static int buildTaskNotificationId(String key) {
    return LocalNotificationService.generateNotificationId('task:$key');
  }
}
