// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/event_form_pickers.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/presentation/tasks_controller.dart';
import 'package:ok_agenda/features/tasks/presentation/widgets/task_icon_catalog.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Opens the Honor quick-add task bottom sheet anchored directly above the keyboard
/// (`07-SPEC-A-FAIRE.md` section 3).
Future<TaskItem?> showTaskQuickAddSheet(
  BuildContext context, {
  String? initialListId,
}) {
  return showModalBottomSheet<TaskItem>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => TaskQuickAddSheet(initialListId: initialListId),
  );
}

/// Quick-add task bottom sheet (`task_quick_add_input`, `task_quick_add_desc`,
/// `task_quick_add_due_button`, `task_quick_add_more_button`, `task_quick_add_submit`).
class TaskQuickAddSheet extends ConsumerStatefulWidget {
  const TaskQuickAddSheet({super.key, this.initialListId});

  final String? initialListId;

  @override
  ConsumerState<TaskQuickAddSheet> createState() => _TaskQuickAddSheetState();
}

class _TaskQuickAddSheetState extends ConsumerState<TaskQuickAddSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _subtaskController = TextEditingController();

  final List<String> _pendingSubtasks = <String>[];
  DateTime? _dueDateLocal;
  TimeOfDay? _dueTime;
  bool _enableReminder = false;
  bool _showMoreOptions = false;
  String? _selectedListId;
  EventPriority _priority = EventPriority.medium;
  String? _rrule;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedListId =
        widget.initialListId ??
        ref.read(tasksControllerProvider).selectedListId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  void _addPendingSubtask() {
    final text = _subtaskController.text.trim();
    if (text.isEmpty) {
      return;
    }
    setState(() {
      _pendingSubtasks.add(text);
      _subtaskController.clear();
    });
  }

  Future<void> _openDuePicker() async {
    final now = ref.read(clockProvider).now();
    final result = await showModalBottomSheet<_QuickDueResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.okColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (sheetContext) => _QuickDuePickerSheet(
        now: now,
        initialDate: _dueDateLocal,
        initialTime: _dueTime,
        initialReminder: _enableReminder,
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _dueDateLocal = result.date;
        _dueTime = result.time;
        _enableReminder = result.reminder;
      });
    }
  }

  Future<void> _pickList() async {
    final lists =
        ref.read(taskListsProvider).asData?.value ?? const <TaskList>[];
    final picked = await showMoveTaskListSheet(
      context,
      lists: lists,
      selectedListId: _selectedListId,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedListId = picked == kUncategorizedListSentinel ? null : picked;
      });
    }
  }

  Future<void> _pickRecurrence() async {
    final settings =
        ref.read(appSettingsProvider).asData?.value ?? const AppSettings();
    final now = ref.read(clockProvider).now();
    final picked = await showTaskRecurrencePickerSheet(
      context,
      currentRrule: _rrule,
      anchorDate: _dueDateLocal ?? now,
      firstDayOfWeek: settings.firstDayOfWeek,
    );
    if (picked != null && mounted) {
      setState(() {
        _rrule = picked == kClearRruleSentinel ? null : picked;
      });
    }
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || _isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      DateTime? dueAtUtc;
      var hasDueTime = false;
      DateTime? reminderAtUtc;

      if (_dueDateLocal != null) {
        if (_dueTime != null) {
          hasDueTime = true;
          final localDt = DateTime(
            _dueDateLocal!.year,
            _dueDateLocal!.month,
            _dueDateLocal!.day,
            _dueTime!.hour,
            _dueTime!.minute,
          );
          dueAtUtc = localDt.toUtc();
          if (_enableReminder) {
            reminderAtUtc = dueAtUtc;
          }
        } else {
          dueAtUtc = DateTime.utc(
            _dueDateLocal!.year,
            _dueDateLocal!.month,
            _dueDateLocal!.day,
          );
          if (_enableReminder) {
            final settings =
                ref.read(appSettingsProvider).asData?.value ??
                const AppSettings();
            final mins = settings.allDayReminderMinutes;
            reminderAtUtc = DateTime(
              _dueDateLocal!.year,
              _dueDateLocal!.month,
              _dueDateLocal!.day,
            ).add(Duration(minutes: mins)).toUtc();
          }
        }
      }

      final pendingSubtaskDraft = _subtaskController.text.trim();
      final allSubtasks = <String>[
        ..._pendingSubtasks,
        if (pendingSubtaskDraft.isNotEmpty) pendingSubtaskDraft,
      ];

      final created = await ref
          .read(tasksControllerProvider.notifier)
          .quickAddTask(
            title: title,
            description: _descController.text,
            listId: _selectedListId,
            dueAt: dueAtUtc,
            hasDueTime: hasDueTime,
            reminderAt: reminderAtUtc,
            rrule: _rrule,
            priority: _priority,
            subtaskTitles: allSubtasks,
          );

      if (mounted) {
        Navigator.of(context).pop(created);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _formatSelectedDueChip(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final now = ref.read(clockProvider).now();
    if (_dueDateLocal == null) {
      return l10n.taskQuickAddSetTime;
    }
    final today = CalendarDateUtils.stripTime(now);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final String dayText;
    if (_dueDateLocal == today) {
      dayText = l10n.today;
    } else if (_dueDateLocal == tomorrow) {
      dayText = l10n.tomorrow;
    } else {
      dayText = DateFormat(
        'd MMM',
        locale.toLanguageTag(),
      ).format(_dueDateLocal!);
    }
    if (_dueTime != null) {
      final hh = _dueTime!.hour.toString().padLeft(2, '0');
      final mm = _dueTime!.minute.toString().padLeft(2, '0');
      return '$dayText · $hh:$mm';
    }
    return dayText;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final lists =
        ref.watch(taskListsProvider).asData?.value ?? const <TaskList>[];
    final canSubmit = _titleController.text.trim().isNotEmpty && !_isSaving;

    TaskList? selectedList;
    if (_selectedListId != null) {
      for (final list in lists) {
        if (list.id == _selectedListId) {
          selectedList = list;
          break;
        }
      }
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OkSheetHandle(verticalPadding: 8),
              TextField(
                key: const ValueKey<String>('task_quick_add_input'),
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                style: AppTypography.cardTitle(colors),
                decoration: InputDecoration(
                  hintText: l10n.taskQuickAddTitleHint,
                  hintStyle: AppTypography.cardTitle(colors)
                      .copyWith(color: colors.textTertiary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
              ),
              TextField(
                key: const ValueKey<String>('task_quick_add_desc'),
                controller: _descController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                minLines: 1,
                style: AppTypography.body(colors),
                decoration: InputDecoration(
                  hintText: l10n.taskQuickAddDescHint,
                  hintStyle: AppTypography.body(colors)
                      .copyWith(color: colors.textTertiary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                ),
              ),
              if (_showMoreOptions) ...<Widget>[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ActionChip(
                      key: const ValueKey<String>('task_quick_add_list_chip'),
                      avatar: Icon(
                        selectedList != null
                            ? resolveTaskListIcon(selectedList.iconName)
                            : Icons.inbox_outlined,
                        size: 16,
                        color: selectedList != null
                            ? Color(selectedList.colorHex)
                            : colors.textSecondary,
                      ),
                      label: Text(
                        selectedList?.name ?? l10n.tasksUncategorized,
                        style: AppTypography.caption(colors),
                      ),
                      backgroundColor: colors.surfaceVariant,
                      side: BorderSide.none,
                      onPressed: _pickList,
                    ),
                    ActionChip(
                      key: const ValueKey<String>(
                        'task_quick_add_priority_chip',
                      ),
                      avatar: Icon(
                        Icons.flag_outlined,
                        size: 16,
                        color: priorityAccentColor(_priority, colors),
                      ),
                      label: Text(
                        formatEventPriority(_priority, l10n),
                        style: AppTypography.caption(colors),
                      ),
                      backgroundColor: colors.surfaceVariant,
                      side: BorderSide.none,
                      onPressed: () {
                        setState(() {
                          _priority = switch (_priority) {
                            EventPriority.low => EventPriority.medium,
                            EventPriority.medium => EventPriority.high,
                            EventPriority.high => EventPriority.low,
                          };
                        });
                      },
                    ),
                    ActionChip(
                      key: const ValueKey<String>('task_quick_add_rrule_chip'),
                      avatar: Icon(
                        Icons.repeat_rounded,
                        size: 16,
                        color: _rrule != null
                            ? colors.brandPrimary
                            : colors.textSecondary,
                      ),
                      label: Text(
                        humanizeDetailedRrule(_rrule, locale, l10n),
                        style: AppTypography.caption(colors),
                      ),
                      backgroundColor: colors.surfaceVariant,
                      side: BorderSide.none,
                      onPressed: _pickRecurrence,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _QuickAddSubtasksEditor(
                  subtasks: _pendingSubtasks,
                  controller: _subtaskController,
                  onAdd: _addPendingSubtask,
                  onRemoveAt: (index) => setState(() {
                    _pendingSubtasks.removeAt(index);
                  }),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Flexible(
                    child: Material(
                      color: _dueDateLocal != null
                          ? colors.brandPrimaryContainer
                          : colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: const ValueKey<String>(
                          'task_quick_add_due_button',
                        ),
                        onTap: _openDuePicker,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 16,
                                  color: _dueDateLocal != null
                                      ? colors.brandPrimary
                                      : colors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    _formatSelectedDueChip(context),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: _dueDateLocal != null
                                          ? colors.brandPrimary
                                          : colors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (_dueDateLocal != null) ...<Widget>[
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    key: const ValueKey<String>(
                                      'task_quick_add_clear_due',
                                    ),
                                    onTap: () => setState(() {
                                      _dueDateLocal = null;
                                      _dueTime = null;
                                      _enableReminder = false;
                                    }),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: colors.brandPrimary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: _showMoreOptions
                        ? colors.brandPrimaryContainer
                        : colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    clipBehavior: Clip.antiAlias,
                    child: Semantics(
                      button: true,
                      label: l10n.taskQuickAddMore,
                      excludeSemantics: true,
                      child: InkWell(
                        key: const ValueKey<String>(
                          'task_quick_add_more_button',
                        ),
                        onTap: () => setState(
                          () => _showMoreOptions = !_showMoreOptions,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Icon(
                              Icons.more_horiz_rounded,
                              size: 18,
                              color: _showMoreOptions
                                  ? colors.brandPrimary
                                  : colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Semantics(
                    button: true,
                    enabled: canSubmit,
                    label: l10n.actionSave,
                    excludeSemantics: true,
                    child: InkResponse(
                      key: const ValueKey<String>('task_quick_add_submit'),
                      onTap: canSubmit ? _submit : null,
                      radius: 24,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: canSubmit
                                  ? colors.brandPrimary
                                  : colors.surfaceVariant,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              color: canSubmit
                                  ? colors.onBrandPrimary
                                  : colors.textTertiary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAddSubtasksEditor extends StatelessWidget {
  const _QuickAddSubtasksEditor({
    required this.subtasks,
    required this.controller,
    required this.onAdd,
    required this.onRemoveAt,
  });

  final List<String> subtasks;
  final TextEditingController controller;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemoveAt;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceVariant.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < subtasks.length; i++)
            Row(
              children: <Widget>[
                Icon(
                  Icons.radio_button_unchecked_rounded,
                  size: 16,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    subtasks[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(colors),
                  ),
                ),
                IconButton(
                  key: ValueKey<String>('task_quick_add_subtask_remove_$i'),
                  tooltip: l10n.actionDelete,
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  onPressed: () => onRemoveAt(i),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
          Row(
            children: <Widget>[
              Icon(
                Icons.checklist_rounded,
                size: 18,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const ValueKey<String>('task_quick_add_subtask_input'),
                  controller: controller,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => onAdd(),
                  style: AppTypography.body(colors),
                  decoration: InputDecoration(
                    hintText: l10n.taskAddSubtaskHint,
                    hintStyle: AppTypography.body(colors)
                        .copyWith(color: colors.textTertiary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey<String>(
                  'task_quick_add_subtask_add_button',
                ),
                tooltip: l10n.actionAdd,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onAdd,
                icon: Icon(Icons.add_rounded, color: colors.brandPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _QuickDueResult {
  const _QuickDueResult({
    required this.date,
    required this.time,
    required this.reminder,
  });

  final DateTime? date;
  final TimeOfDay? time;
  final bool reminder;
}

class _QuickDuePickerSheet extends StatefulWidget {
  const _QuickDuePickerSheet({
    required this.now,
    required this.initialDate,
    required this.initialTime,
    required this.initialReminder,
  });

  final DateTime now;
  final DateTime? initialDate;
  final TimeOfDay? initialTime;
  final bool initialReminder;

  @override
  State<_QuickDuePickerSheet> createState() => _QuickDuePickerSheetState();
}

class _QuickDuePickerSheetState extends State<_QuickDuePickerSheet> {
  DateTime? _date;
  TimeOfDay? _time;
  bool _reminder = false;

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate ?? CalendarDateUtils.stripTime(widget.now);
    _time = widget.initialTime;
    _reminder = widget.initialReminder;
  }

  DateTime _nextWeekend(DateTime today) {
    final daysUntilSaturday = (DateTime.saturday - today.weekday + 7) % 7;
    return DateTime(
      today.year,
      today.month,
      today.day + (daysUntilSaturday == 0 ? 7 : daysUntilSaturday),
    );
  }

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? CalendarDateUtils.stripTime(widget.now),
      firstDate: DateTime(2000, 1, 1),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _date = CalendarDateUtils.stripTime(picked));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null && mounted) {
      setState(() {
        _time = picked;
        _reminder = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final today = CalendarDateUtils.stripTime(widget.now);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final weekend = _nextWeekend(today);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const OkSheetHandle(),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.taskQuickAddDueTitle,
                    style: AppTypography.cardTitle(colors),
                  ),
                ),
                TextButton(
                  key: const ValueKey<String>('quick_due_confirm_button'),
                  onPressed: () => Navigator.of(context).pop(
                    _QuickDueResult(
                      date: _date,
                      time: _time,
                      reminder: _reminder,
                    ),
                  ),
                  child: Text(
                    l10n.actionOk,
                    style: TextStyle(
                      color: colors.brandPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ChoiceChip(
                  key: const ValueKey<String>('quick_due_today'),
                  label: Text(l10n.today),
                  selected: _date == today,
                  onSelected: (_) => setState(() => _date = today),
                ),
                ChoiceChip(
                  key: const ValueKey<String>('quick_due_tomorrow'),
                  label: Text(l10n.tomorrow),
                  selected: _date == tomorrow,
                  onSelected: (_) => setState(() => _date = tomorrow),
                ),
                ChoiceChip(
                  key: const ValueKey<String>('quick_due_weekend'),
                  label: Text(l10n.tasksPostponeThisWeekend),
                  selected: _date == weekend,
                  onSelected: (_) => setState(() => _date = weekend),
                ),
                ActionChip(
                  key: const ValueKey<String>('quick_due_pick_date'),
                  label: Text(l10n.tasksPostponePickDate),
                  onPressed: _pickCustomDate,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              key: const ValueKey<String>('quick_due_time_tile'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.access_time_rounded,
                color: colors.textSecondary,
              ),
              title: Text(l10n.taskTimeLabel),
              trailing: Text(
                _time != null
                    ? '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}'
                    : l10n.taskAddTime,
                style: TextStyle(
                  color: _time != null
                      ? colors.brandPrimary
                      : colors.textSecondary,
                ),
              ),
              onTap: _pickTime,
            ),
            SwitchListTile.adaptive(
              key: const ValueKey<String>('quick_due_reminder_switch'),
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                Icons.notifications_none_rounded,
                color: colors.textSecondary,
              ),
              title: Text(l10n.taskReminderLabel),
              value: _reminder,
              activeTrackColor: colors.brandPrimary,
              onChanged: (value) => setState(() => _reminder = value),
            ),
          ],
        ),
      ),
    );
  }
}
