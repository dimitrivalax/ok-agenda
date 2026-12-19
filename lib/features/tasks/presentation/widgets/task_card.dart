// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/features/tasks/domain/task_grouping_engine.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/presentation/widgets/task_icon_catalog.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Honor MagicOS rounded task card with priority-tinted animated checkbox and
/// left-swipe quick actions (`Reporter` / `Liste` / `Supprimer`, `07-SPEC-A-FAIRE.md` section 2.2).
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.now,
    this.taskList,
    required this.onTap,
    required this.onToggleCompleted,
    required this.onPostpone,
    required this.onMoveToList,
    required this.onDelete,
  });

  final TaskItem task;
  final DateTime now;
  final TaskList? taskList;
  final VoidCallback onTap;
  final VoidCallback onToggleCompleted;
  final VoidCallback onPostpone;
  final VoidCallback onMoveToList;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final isOverdue = TaskGroupingEngine.isOverdue(task, now);
    final dueLabel = formatTaskDueLabel(
      task,
      now: now,
      locale: locale,
      l10n: l10n,
    );
    final hasMetadata =
        dueLabel.isNotEmpty ||
        (task.reminderAt != null && !task.isCompleted) ||
        task.isRecurring ||
        task.hasSubtasks ||
        taskList != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Slidable(
        key: ValueKey<String>('task_slidable_${task.id}'),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.66,
          children: <Widget>[
            SlidableAction(
              key: ValueKey<String>('task_swipe_postpone_${task.id}'),
              onPressed: (_) => onPostpone(),
              backgroundColor: const Color(0xFF1D4ED8),
              foregroundColor: Colors.white,
              icon: Icons.event_repeat_outlined,
              label: l10n.tasksSwipePostpone,
            ),
            SlidableAction(
              key: ValueKey<String>('task_swipe_list_${task.id}'),
              onPressed: (_) => onMoveToList(),
              backgroundColor: const Color(0xFF5B21B6),
              foregroundColor: Colors.white,
              icon: Icons.folder_outlined,
              label: l10n.tasksSwipeList,
            ),
            SlidableAction(
              key: ValueKey<String>('task_swipe_delete_${task.id}'),
              onPressed: (_) => onDelete(),
              backgroundColor: const Color(0xFFB91C1C),
              foregroundColor: Colors.white,
              icon: Icons.delete_outline_rounded,
              label: l10n.actionDelete,
            ),
          ],
        ),
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey<String>('task_card_${task.id}'),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  _AnimatedTaskCheckbox(task: task, onTap: onToggleCompleted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 180),
                          style: AppTypography.cardTitle(colors).copyWith(
                            color: task.isCompleted
                                ? colors.textSecondary
                                : colors.textPrimary,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          child: Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasMetadata) ...<Widget>[
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              if (dueLabel.isNotEmpty)
                                _TaskMetaChip(
                                  icon: Icons.schedule_rounded,
                                  label: dueLabel,
                                  color: isOverdue
                                      ? colors.danger
                                      : colors.textSecondary,
                                ),
                              if (task.reminderAt != null && !task.isCompleted)
                                Icon(
                                  Icons.notifications_active_outlined,
                                  size: 14,
                                  color: colors.textSecondary,
                                ),
                              if (task.isRecurring)
                                Icon(
                                  Icons.repeat_rounded,
                                  size: 14,
                                  color: colors.textSecondary,
                                ),
                              if (task.hasSubtasks)
                                _TaskMetaChip(
                                  icon: Icons.checklist_rounded,
                                  label: l10n.taskSubtasksProgress(
                                    task.completedSubtaskCount,
                                    task.totalSubtaskCount,
                                  ),
                                  color: colors.textSecondary,
                                ),
                              if (taskList != null)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: Color(taskList!.colorHex),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      taskList!.name,
                                      style: AppTypography.caption(colors),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedTaskCheckbox extends StatelessWidget {
  const _AnimatedTaskCheckbox({required this.task, required this.onTap});

  final TaskItem task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final borderColor = task.isCompleted
        ? colors.success
        : taskPriorityBorderColor(task.priority, colors);

    return Semantics(
      button: true,
      checked: task.isCompleted,
      label: task.isCompleted
          ? l10n.taskMarkIncomplete
          : l10n.taskMarkCompleted,
      child: InkResponse(
        key: ValueKey<String>('task_checkbox_${task.id}'),
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: task.isCompleted ? colors.success : Colors.transparent,
                border: Border.all(color: borderColor, width: 2),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: task.isCompleted
                    ? Icon(
                        Icons.check_rounded,
                        key: const ValueKey<String>('checked'),
                        size: 16,
                        color: colors.onSuccess,
                      )
                    : const SizedBox.shrink(key: ValueKey<String>('unchecked')),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskMetaChip extends StatelessWidget {
  const _TaskMetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13.5, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
