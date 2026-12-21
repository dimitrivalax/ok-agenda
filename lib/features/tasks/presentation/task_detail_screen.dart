// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/permissions/notification_permission_helper.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_grouped_card.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/event_form_pickers.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/tasks/data/task_providers.dart';
import 'package:ok_agenda/features/tasks/domain/task_grouping_engine.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/presentation/tasks_controller.dart';
import 'package:ok_agenda/features/tasks/presentation/widgets/task_icon_catalog.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Complete task detail & editor screen (`/tasks/:id`, `07-SPEC-A-FAIRE.md` section 4)
/// supporting title/description editing, checkable/reorderable subtasks, due date/time,
/// local reminders, recurrence, list assignment, priority, duplicate, and conversion to event.
class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _newSubtaskController = TextEditingController();
  bool _controllersInitialized = false;
  bool _hasPendingTextEdits = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _newSubtaskController.dispose();
    super.dispose();
  }

  void _syncControllers(TaskItem task) {
    if (_controllersInitialized && _hasPendingTextEdits) {
      return;
    }
    if (_titleController.text != task.title) {
      _titleController.text = task.title;
    }
    final desc = task.description ?? '';
    if (_descController.text != desc) {
      _descController.text = desc;
    }
    _controllersInitialized = true;
  }

  Future<void> _saveTextEdits(TaskItem task) async {
    final nextTitle = _titleController.text.trim();
    if (nextTitle.isEmpty) {
      return;
    }
    final nextDesc = _descController.text.trim();
    final normalizedDesc = nextDesc.isEmpty ? null : nextDesc;
    if (nextTitle == task.title && normalizedDesc == task.description) {
      _hasPendingTextEdits = false;
      return;
    }
    await ref
        .read(taskRepositoryProvider)
        .saveTask(task.copyWith(title: nextTitle, description: normalizedDesc));
    if (mounted) {
      setState(() => _hasPendingTextEdits = false);
    } else {
      _hasPendingTextEdits = false;
    }
  }

  Future<void> _toggleCompleted(TaskItem task) async {
    await _saveTextEdits(task);
    final result = await ref
        .read(taskRepositoryProvider)
        .toggleTaskCompleted(task.id);
    if (!mounted || result == null) {
      return;
    }
    if (result.task.isCompleted && result.nextRecurringTask != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.taskRecurringCompletedSnackbar)),
      );
    }
  }

  Future<void> _addSubtask(TaskItem task) async {
    final text = _newSubtaskController.text.trim();
    if (text.isEmpty) {
      return;
    }
    _newSubtaskController.clear();
    await ref.read(taskRepositoryProvider).addSubtask(task.id, text);
  }

  Future<void> _reorderSubtasks(
    TaskItem task,
    int oldIndex,
    int newIndex,
  ) async {
    final ids = task.subtasks.map((s) => s.id).toList();
    if (oldIndex < 0 || oldIndex >= ids.length) {
      return;
    }
    final moved = ids.removeAt(oldIndex);
    final clampedIndex = newIndex.clamp(0, ids.length);
    ids.insert(clampedIndex, moved);
    await ref.read(taskRepositoryProvider).reorderSubtasks(task.id, ids);
  }

  Future<void> _pickDueDate(TaskItem task) async {
    final now = ref.read(clockProvider).now();
    final initial =
        TaskGroupingEngine.dueLocalDay(task) ??
        CalendarDateUtils.stripTime(now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000, 1, 1),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked == null || !mounted) {
      return;
    }
    final DateTime nextDueUtc;
    if (task.hasDueTime && task.dueAt != null) {
      final localTime = task.dueAt!.toLocal();
      nextDueUtc = DateTime(
        picked.year,
        picked.month,
        picked.day,
        localTime.hour,
        localTime.minute,
      ).toUtc();
    } else {
      nextDueUtc = DateTime.utc(picked.year, picked.month, picked.day);
    }
    await ref
        .read(taskRepositoryProvider)
        .saveTask(task.copyWith(dueAt: nextDueUtc));
  }

  Future<void> _pickDueTime(TaskItem task) async {
    final initial = task.hasDueTime && task.dueAt != null
        ? TimeOfDay.fromDateTime(task.dueAt!.toLocal())
        : const TimeOfDay(hour: 9, minute: 0);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) {
      return;
    }
    final baseDay =
        TaskGroupingEngine.dueLocalDay(task) ??
        CalendarDateUtils.stripTime(ref.read(clockProvider).now());
    final nextDueUtc = DateTime(
      baseDay.year,
      baseDay.month,
      baseDay.day,
      picked.hour,
      picked.minute,
    ).toUtc();
    await ref
        .read(taskRepositoryProvider)
        .saveTask(task.copyWith(dueAt: nextDueUtc, hasDueTime: true));
  }

  Future<void> _editSubtaskTitle(SubTask subtask) async {
    final updated = await showDialog<String>(
      context: context,
      builder: (dialogContext) =>
          _SubtaskEditDialog(initialTitle: subtask.title),
    );
    if (updated == null || updated.trim().isEmpty || !mounted) {
      return;
    }
    await ref
        .read(taskRepositoryProvider)
        .updateSubtaskTitle(subtask.id, updated);
  }

  Future<void> _clearDueTime(TaskItem task) async {
    final dueDay = TaskGroupingEngine.dueLocalDay(task);
    if (dueDay == null) {
      return;
    }
    final dateOnlyUtc = DateTime.utc(dueDay.year, dueDay.month, dueDay.day);
    await ref
        .read(taskRepositoryProvider)
        .saveTask(task.copyWith(dueAt: dateOnlyUtc, hasDueTime: false));
  }

  Future<void> _clearDueDate(TaskItem task) async {
    await ref
        .read(taskRepositoryProvider)
        .saveTask(
          task.copyWith(dueAt: null, hasDueTime: false, reminderAt: null),
        );
  }

  Future<void> _pickReminder(TaskItem task) async {
    final now = ref.read(clockProvider).now();
    final baseDay =
        TaskGroupingEngine.dueLocalDay(task) ??
        CalendarDateUtils.stripTime(now);
    final initialTime = task.reminderAt != null
        ? TimeOfDay.fromDateTime(task.reminderAt!.toLocal())
        : (task.hasDueTime && task.dueAt != null
              ? TimeOfDay.fromDateTime(task.dueAt!.toLocal())
              : const TimeOfDay(hour: 9, minute: 0));
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked == null || !mounted) {
      return;
    }
    await ensureNotificationPermissionForReminder(context, ref);
    if (!mounted) {
      return;
    }
    final reminderUtc = DateTime(
      baseDay.year,
      baseDay.month,
      baseDay.day,
      picked.hour,
      picked.minute,
    ).toUtc();
    await ref
        .read(taskRepositoryProvider)
        .saveTask(task.copyWith(reminderAt: reminderUtc));
  }

  Future<void> _clearReminder(TaskItem task) async {
    await ref
        .read(taskRepositoryProvider)
        .saveTask(task.copyWith(reminderAt: null));
  }

  Future<void> _pickRecurrence(TaskItem task) async {
    final settings =
        ref.read(appSettingsProvider).asData?.value ?? const AppSettings();
    final anchor =
        TaskGroupingEngine.dueLocalDay(task) ?? ref.read(clockProvider).now();
    final picked = await showTaskRecurrencePickerSheet(
      context,
      currentRrule: task.rrule,
      anchorDate: anchor,
      firstDayOfWeek: settings.firstDayOfWeek,
    );
    if (picked == null || !mounted) {
      return;
    }
    final nextRrule = picked == kClearRruleSentinel ? null : picked;
    await ref
        .read(taskRepositoryProvider)
        .saveTask(task.copyWith(rrule: nextRrule));
  }

  Future<void> _pickList(TaskItem task, List<TaskList> lists) async {
    final picked = await showMoveTaskListSheet(
      context,
      lists: lists,
      selectedListId: task.listId,
    );
    if (picked == null || !mounted) {
      return;
    }
    final nextListId = picked == kUncategorizedListSentinel ? null : picked;
    await ref
        .read(taskRepositoryProvider)
        .saveTask(task.copyWith(listId: nextListId));
  }

  Future<void> _handleMenuAction(String action, TaskItem task) async {
    await _saveTextEdits(task);
    if (!mounted) {
      return;
    }
    final repo = ref.read(taskRepositoryProvider);
    final l10n = context.l10n;
    switch (action) {
      case 'duplicate':
        await repo.duplicateTask(task.id);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.taskDuplicatedMessage)));
        }
      case 'convert':
        final eventId = await repo.convertTaskToEvent(task.id);
        if (mounted && eventId != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.taskConvertedToEventMessage)),
          );
          await context.push('/calendar/event/${Uri.encodeComponent(eventId)}');
        }
      case 'delete':
        await repo.deleteTask(task.id);
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.taskDeletedSnackbar)));
          context.pop();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final taskAsync = ref.watch(taskDetailProvider(widget.taskId));
    final lists =
        ref.watch(taskListsProvider).asData?.value ?? const <TaskList>[];
    final now = ref.watch(clockProvider).now();

    return taskAsync.when(
      loading: () => Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(backgroundColor: colors.background, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(backgroundColor: colors.background, elevation: 0),
        body: Center(
          child: Text(l10n.taskNotFound, style: AppTypography.body(colors)),
        ),
      ),
      data: (task) {
        if (task == null) {
          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(backgroundColor: colors.background, elevation: 0),
            body: Center(
              child: Text(l10n.taskNotFound, style: AppTypography.body(colors)),
            ),
          );
        }

        _syncControllers(task);

        TaskList? currentList;
        if (task.listId != null) {
          for (final l in lists) {
            if (l.id == task.listId) {
              currentList = l;
              break;
            }
          }
        }

        return PopScope(
          onPopInvokedWithResult: (didPop, result) {
            if (_hasPendingTextEdits) {
              _saveTextEdits(task);
            }
          },
          child: Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(
              backgroundColor: colors.background,
              elevation: 0,
              scrolledUnderElevation: 0,
              title: Text(
                l10n.taskDetailTitle,
                style: AppTypography.cardTitle(colors)
                    .copyWith(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              actions: <Widget>[
                if (_hasPendingTextEdits)
                  IconButton(
                    key: const ValueKey<String>('task_detail_save_button'),
                    tooltip: l10n.actionSave,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () => _saveTextEdits(task),
                    icon: Icon(Icons.check_rounded, color: colors.brandPrimary),
                  ),
                IconButton(
                  key: const ValueKey<String>('task_detail_checkbox'),
                  tooltip: task.isCompleted
                      ? l10n.taskMarkIncomplete
                      : l10n.taskMarkCompleted,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => _toggleCompleted(task),
                  icon: Icon(
                    task.isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: task.isCompleted
                        ? colors.success
                        : taskPriorityBorderColor(task.priority, colors),
                  ),
                ),
                PopupMenuButton<String>(
                  key: const ValueKey<String>('task_detail_more_button'),
                  tooltip: l10n.actionMore,
                  onSelected: (value) => _handleMenuAction(value, task),
                  itemBuilder: (menuContext) => <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('task_detail_menu_duplicate'),
                      value: 'duplicate',
                      child: Text(l10n.actionDuplicate),
                    ),
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('task_detail_menu_convert'),
                      value: 'convert',
                      child: Text(l10n.taskConvertToEvent),
                    ),
                    PopupMenuItem<String>(
                      key: const ValueKey<String>('task_detail_menu_delete'),
                      value: 'delete',
                      child: Text(
                        l10n.actionDelete,
                        style: TextStyle(color: colors.danger),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            body: ListView(
              key: const ValueKey<String>('task_detail_scroll'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
                AppSpacing.screenHorizontal,
                AppSpacing.xl * 2,
              ),
              children: <Widget>[
                _TaskTitleDescriptionCard(
                  titleController: _titleController,
                  descController: _descController,
                  isCompleted: task.isCompleted,
                  onChanged: () {
                    if (!_hasPendingTextEdits) {
                      setState(() => _hasPendingTextEdits = true);
                    }
                  },
                  onCommit: () => _saveTextEdits(task),
                ),
                const SizedBox(height: AppSpacing.cardGap),
                _TaskSubtasksCard(
                  task: task,
                  newSubtaskController: _newSubtaskController,
                  onAddSubtask: () => _addSubtask(task),
                  onToggleSubtask: (subtask) => ref
                      .read(taskRepositoryProvider)
                      .toggleSubtask(
                        subtask.id,
                        isCompleted: !subtask.isCompleted,
                      ),
                  onEditSubtask: _editSubtaskTitle,
                  onDeleteSubtask: (subtask) => ref
                      .read(taskRepositoryProvider)
                      .deleteSubtask(subtask.id),
                  onReorder: (oldIndex, newIndex) =>
                      _reorderSubtasks(task, oldIndex, newIndex),
                ),
                const SizedBox(height: AppSpacing.cardGap),
                _TaskScheduleCard(
                  task: task,
                  now: now,
                  locale: locale,
                  onPickDueDate: () => _pickDueDate(task),
                  onPickDueTime: () => _pickDueTime(task),
                  onClearDueDate: () => _clearDueDate(task),
                  onClearDueTime: () => _clearDueTime(task),
                  onPickReminder: () => _pickReminder(task),
                  onClearReminder: () => _clearReminder(task),
                  onPickRecurrence: () => _pickRecurrence(task),
                ),
                const SizedBox(height: AppSpacing.cardGap),
                _TaskListAndPriorityCard(
                  task: task,
                  currentList: currentList,
                  onPickList: () => _pickList(task, lists),
                  onPriorityChanged: (priority) => ref
                      .read(taskRepositoryProvider)
                      .saveTask(task.copyWith(priority: priority)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TaskTitleDescriptionCard extends StatelessWidget {
  const _TaskTitleDescriptionCard({
    required this.titleController,
    required this.descController,
    required this.isCompleted,
    required this.onChanged,
    required this.onCommit,
  });

  final TextEditingController titleController;
  final TextEditingController descController;
  final bool isCompleted;
  final VoidCallback onChanged;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return OkGroupedCard(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: 4,
          ),
          child: TextField(
            key: const ValueKey<String>('task_detail_title_input'),
            controller: titleController,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => onChanged(),
            onEditingComplete: onCommit,
            onTapOutside: (_) => onCommit(),
            style: AppTypography.cardTitle(colors).copyWith(
              fontSize: 18,
              decoration: isCompleted ? TextDecoration.lineThrough : null,
              color: isCompleted ? colors.textSecondary : colors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: l10n.taskQuickAddTitleHint,
              border: InputBorder.none,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: 4,
          ),
          child: TextField(
            key: const ValueKey<String>('task_detail_description_input'),
            controller: descController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 5,
            minLines: 2,
            onChanged: (_) => onChanged(),
            onEditingComplete: onCommit,
            onTapOutside: (_) => onCommit(),
            style: AppTypography.body(colors),
            decoration: InputDecoration(
              hintText: l10n.taskQuickAddDescHint,
              hintStyle: AppTypography.body(colors)
                  .copyWith(color: colors.textTertiary),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskSubtasksCard extends StatelessWidget {
  const _TaskSubtasksCard({
    required this.task,
    required this.newSubtaskController,
    required this.onAddSubtask,
    required this.onToggleSubtask,
    required this.onEditSubtask,
    required this.onDeleteSubtask,
    required this.onReorder,
  });

  final TaskItem task;
  final TextEditingController newSubtaskController;
  final VoidCallback onAddSubtask;
  final ValueChanged<SubTask> onToggleSubtask;
  final ValueChanged<SubTask> onEditSubtask;
  final ValueChanged<SubTask> onDeleteSubtask;
  final ReorderCallback onReorder;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return OkGroupedCard(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.cardPaddingHorizontal,
            AppSpacing.cardPaddingVertical,
            AppSpacing.cardPaddingHorizontal,
            AppSpacing.sm,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.checklist_rounded,
                size: 20,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.taskSubtasksTitle,
                  style: AppTypography.cardTitle(colors),
                ),
              ),
              if (task.hasSubtasks)
                Text(
                  l10n.taskSubtasksProgress(
                    task.completedSubtaskCount,
                    task.totalSubtaskCount,
                  ),
                  style: AppTypography.caption(colors),
                ),
            ],
          ),
        ),
        if (task.subtasks.isNotEmpty)
          ReorderableListView.builder(
            key: const ValueKey<String>('task_subtasks_reorderable_list'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: task.subtasks.length,
            onReorderItem: onReorder,
            itemBuilder: (context, index) {
              final subtask = task.subtasks[index];
              return Padding(
                key: ValueKey<String>('subtask_row_${subtask.id}'),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Row(
                  children: <Widget>[
                    ReorderableDragStartListener(
                      index: index,
                      child: Semantics(
                        label: l10n.taskReorderSubtaskSemantic,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            Icons.drag_indicator_rounded,
                            size: 18,
                            color: colors.textTertiary,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      key: ValueKey<String>('subtask_checkbox_${subtask.id}'),
                      tooltip: subtask.isCompleted
                          ? l10n.taskMarkIncomplete
                          : l10n.taskMarkCompleted,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: () => onToggleSubtask(subtask),
                      icon: Icon(
                        subtask.isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 20,
                        color: subtask.isCompleted
                            ? colors.success
                            : colors.textSecondary,
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        key: ValueKey<String>('subtask_edit_${subtask.id}'),
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onEditSubtask(subtask),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 10,
                          ),
                          child: Text(
                            subtask.title,
                            style: AppTypography.body(colors).copyWith(
                              color: subtask.isCompleted
                                  ? colors.textSecondary
                                  : colors.textPrimary,
                              decoration: subtask.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      key: ValueKey<String>('subtask_delete_${subtask.id}'),
                      tooltip: l10n.actionDelete,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: () => onDeleteSubtask(subtask),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: colors.textTertiary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.cardPaddingHorizontal,
            4,
            AppSpacing.xs,
            4,
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.add_rounded, size: 20, color: colors.brandPrimary),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  key: const ValueKey<String>('task_detail_add_subtask_input'),
                  controller: newSubtaskController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => onAddSubtask(),
                  style: AppTypography.body(colors),
                  decoration: InputDecoration(
                    hintText: l10n.taskAddSubtaskHint,
                    hintStyle: AppTypography.body(colors)
                        .copyWith(color: colors.textTertiary),
                    border: InputBorder.none,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey<String>('task_detail_add_subtask_button'),
                tooltip: l10n.actionAdd,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onAddSubtask,
                icon: Icon(Icons.check_rounded, color: colors.brandPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TaskScheduleCard extends StatelessWidget {
  const _TaskScheduleCard({
    required this.task,
    required this.now,
    required this.locale,
    required this.onPickDueDate,
    required this.onPickDueTime,
    required this.onClearDueDate,
    required this.onClearDueTime,
    required this.onPickReminder,
    required this.onClearReminder,
    required this.onPickRecurrence,
  });

  final TaskItem task;
  final DateTime now;
  final Locale locale;
  final VoidCallback onPickDueDate;
  final VoidCallback onPickDueTime;
  final VoidCallback onClearDueDate;
  final VoidCallback onClearDueTime;
  final VoidCallback onPickReminder;
  final VoidCallback onClearReminder;
  final VoidCallback onPickRecurrence;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final dueDay = TaskGroupingEngine.dueLocalDay(task);
    final dueText = dueDay != null
        ? CalendarDateUtils.formatLongDate(dueDay, locale)
        : l10n.tasksSectionNoDate;
    final timeText = task.hasDueTime && task.dueAt != null
        ? CalendarDateUtils.formatTime(task.dueAt!.toLocal())
        : l10n.taskAddTime;
    final String reminderText;
    if (task.reminderAt == null) {
      reminderText = l10n.taskNoReminder;
    } else {
      final remLocal = task.reminderAt!.toLocal();
      final remDay = CalendarDateUtils.stripTime(remLocal);
      if (dueDay != null && CalendarDateUtils.isSameDay(remDay, dueDay)) {
        reminderText = CalendarDateUtils.formatTime(remLocal);
      } else {
        reminderText =
            '${CalendarDateUtils.formatLongDate(remDay, locale)} · ${CalendarDateUtils.formatTime(remLocal)}';
      }
    }
    final recurrenceText = humanizeDetailedRrule(task.rrule, locale, l10n);

    return OkGroupedCard(
      children: <Widget>[
        _TaskDetailRow(
          rowKey: const ValueKey<String>('task_detail_due_date_tile'),
          icon: Icons.calendar_today_outlined,
          label: l10n.eventDueDateLabel,
          value: dueText,
          onTap: onPickDueDate,
          trailingAction: dueDay != null
              ? IconButton(
                  key: const ValueKey<String>('task_detail_clear_due_button'),
                  tooltip: l10n.taskClearDate,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: onClearDueDate,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: colors.textTertiary,
                  ),
                )
              : null,
        ),
        _TaskDetailRow(
          rowKey: const ValueKey<String>('task_detail_due_time_tile'),
          icon: Icons.access_time_rounded,
          label: l10n.taskTimeLabel,
          value: timeText,
          onTap: onPickDueTime,
          trailingAction: task.hasDueTime && task.dueAt != null
              ? IconButton(
                  key: const ValueKey<String>('task_detail_clear_time_button'),
                  tooltip: l10n.taskClearTime,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: onClearDueTime,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: colors.textTertiary,
                  ),
                )
              : null,
        ),
        _TaskDetailRow(
          rowKey: const ValueKey<String>('task_detail_reminder_tile'),
          icon: Icons.notifications_none_rounded,
          label: l10n.taskReminderLabel,
          value: reminderText,
          onTap: onPickReminder,
          trailingAction: task.reminderAt != null
              ? IconButton(
                  key: const ValueKey<String>(
                    'task_detail_clear_reminder_button',
                  ),
                  tooltip: l10n.taskClearReminder,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: onClearReminder,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: colors.textTertiary,
                  ),
                )
              : null,
        ),
        _TaskDetailRow(
          rowKey: const ValueKey<String>('task_detail_recurrence_tile'),
          icon: Icons.repeat_rounded,
          label: l10n.eventRecurrenceLabel,
          value: recurrenceText,
          onTap: onPickRecurrence,
        ),
      ],
    );
  }
}

class _TaskListAndPriorityCard extends StatelessWidget {
  const _TaskListAndPriorityCard({
    required this.task,
    required this.currentList,
    required this.onPickList,
    required this.onPriorityChanged,
  });

  final TaskItem task;
  final TaskList? currentList;
  final VoidCallback onPickList;
  final ValueChanged<EventPriority> onPriorityChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return OkGroupedCard(
      children: <Widget>[
        _TaskDetailRow(
          rowKey: const ValueKey<String>('task_detail_list_tile'),
          icon: currentList != null
              ? resolveTaskListIcon(currentList!.iconName)
              : Icons.inbox_outlined,
          iconColor: currentList != null
              ? Color(currentList!.colorHex)
              : colors.textSecondary,
          label: l10n.taskListLabel,
          value: currentList?.name ?? l10n.tasksUncategorized,
          onTap: onPickList,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.flag_outlined,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.eventPriorityLabel,
                      style: AppTypography.body(colors),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  for (final entry
                      in <({EventPriority value, String label, String key})>[
                        (
                          value: EventPriority.low,
                          label: l10n.priorityLow,
                          key: 'task_detail_priority_low',
                        ),
                        (
                          value: EventPriority.medium,
                          label: l10n.priorityMedium,
                          key: 'task_detail_priority_medium',
                        ),
                        (
                          value: EventPriority.high,
                          label: l10n.priorityHigh,
                          key: 'task_detail_priority_high',
                        ),
                      ])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: entry.value == EventPriority.high ? 0 : 8,
                        ),
                        child: _TaskPriorityButton(
                          buttonKey: ValueKey<String>(entry.key),
                          label: entry.label,
                          accent: priorityAccentColor(entry.value, colors),
                          selected: task.priority == entry.value,
                          onTap: () => onPriorityChanged(entry.value),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TaskDetailRow extends StatelessWidget {
  const _TaskDetailRow({
    required this.rowKey,
    required this.icon,
    this.iconColor,
    required this.label,
    required this.value,
    required this.onTap,
    this.trailingAction,
  });

  final Key rowKey;
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return InkWell(
      key: rowKey,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.cardPaddingHorizontal,
          12,
          AppSpacing.sm,
          12,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: iconColor ?? colors.textSecondary),
            const SizedBox(width: 12),
            Text(label, style: AppTypography.body(colors)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(colors)
                    .copyWith(color: colors.textSecondary),
              ),
            ),
            trailingAction ??
                Padding(
                  padding: const EdgeInsets.only(left: 4, right: 4),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: colors.textTertiary,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _TaskPriorityButton extends StatelessWidget {
  const _TaskPriorityButton({
    required this.buttonKey,
    required this.label,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final Key buttonKey;
  final String label;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Material(
      color: selected ? accent.withValues(alpha: 0.16) : colors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: buttonKey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? accent : colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubtaskEditDialog extends StatefulWidget {
  const _SubtaskEditDialog({required this.initialTitle});

  final String initialTitle;

  @override
  State<_SubtaskEditDialog> createState() => _SubtaskEditDialogState();
}

class _SubtaskEditDialogState extends State<_SubtaskEditDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final canSave = _controller.text.trim().isNotEmpty;

    return AlertDialog(
      title: Text(l10n.taskEditSubtaskTitle),
      content: TextField(
        key: const ValueKey<String>('task_subtask_edit_input'),
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          hintText: l10n.taskAddSubtaskHint,
          filled: true,
          fillColor: colors.surfaceVariant,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          key: const ValueKey<String>('task_subtask_edit_save'),
          onPressed: canSave ? _submit : null,
          child: Text(
            l10n.actionSave,
            style: TextStyle(
              color: canSave ? colors.brandPrimary : colors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}
