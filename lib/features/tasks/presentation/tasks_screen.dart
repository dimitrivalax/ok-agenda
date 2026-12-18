// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/event_form_pickers.dart';
import 'package:ok_agenda/features/tasks/domain/task_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_grouping_engine.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/presentation/tasks_controller.dart';
import 'package:ok_agenda/features/tasks/presentation/tasks_state.dart';
import 'package:ok_agenda/features/tasks/presentation/widgets/task_card.dart';
import 'package:ok_agenda/features/tasks/presentation/widgets/task_icon_catalog.dart';
import 'package:ok_agenda/features/tasks/presentation/widgets/task_lists_drawer.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Main To-Do screen (`/tasks`) featuring the Honor AppBar (`>≡ Tout`, Sort, Search, Filter),
/// slide-out [TaskListsDrawer], collapsible grouped sections, swipeable [TaskCard]s,
/// and animated completion with Undo (`07-SPEC-A-FAIRE.md` sections 1 & 2).
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _resolveTitle(
    TasksUiState uiState,
    List<TaskList> lists,
    AppLocalizations l10n,
  ) {
    if (uiState.selectedListId != null) {
      for (final list in lists) {
        if (list.id == uiState.selectedListId) {
          return list.name;
        }
      }
    }
    return switch (uiState.smartView) {
      TaskSmartView.all => l10n.tasksSmartAll,
      TaskSmartView.today => l10n.tasksSmartToday,
      TaskSmartView.scheduled => l10n.tasksSmartScheduled,
      TaskSmartView.completed => l10n.tasksSmartCompleted,
    };
  }

  String _resolveSectionTitle(
    TaskSection section,
    Map<String, TaskList> listsById,
    AppLocalizations l10n,
  ) {
    if (section.dateBucket != null) {
      return formatTaskDateBucketTitle(section.dateBucket!, l10n);
    }
    if (section.priority != null) {
      return formatEventPriority(section.priority!, l10n);
    }
    if (section.listId != null) {
      return listsById[section.listId!]?.name ?? l10n.tasksUncategorized;
    }
    if (section.id == 'list:uncategorized') {
      return l10n.tasksUncategorized;
    }
    return l10n.tasksSmartAll;
  }

  Future<void> _handleToggleCompleted(TaskItem task) async {
    final notifier = ref.read(tasksControllerProvider.notifier);
    final result = await notifier.toggleTaskCompleted(task.id);
    if (!mounted || result == null) {
      return;
    }
    if (!result.task.isCompleted) {
      return;
    }
    final l10n = context.l10n;
    final message = result.nextRecurringTask != null
        ? l10n.taskRecurringCompletedSnackbar
        : l10n.taskCompletedSnackbar;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: l10n.actionUndo,
            onPressed: () {
              notifier.undoTaskCompletion(result);
            },
          ),
        ),
      );
  }

  Future<void> _handlePostpone(TaskItem task) async {
    final now = ref.read(clockProvider).now();
    final pickedDate = await showPostponeTaskSheet(context, now: now);
    if (pickedDate == null || !mounted) {
      return;
    }
    final DateTime newDue;
    if (task.hasDueTime && task.dueAt != null) {
      final local = task.dueAt!.toLocal();
      newDue = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        local.hour,
        local.minute,
      );
    } else {
      newDue = pickedDate;
    }
    await ref
        .read(tasksControllerProvider.notifier)
        .postponeTask(task.id, newDue, hasDueTime: task.hasDueTime);
  }

  Future<void> _handleMoveToList(TaskItem task) async {
    final lists =
        ref.read(taskListsProvider).asData?.value ?? const <TaskList>[];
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
        .read(tasksControllerProvider.notifier)
        .moveTaskToList(task.id, nextListId);
  }

  Future<void> _handleDelete(TaskItem task) async {
    final notifier = ref.read(tasksControllerProvider.notifier);
    final deleted = await notifier.deleteTask(task.id);
    if (!mounted || deleted == null) {
      return;
    }
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.taskDeletedSnackbar),
          action: SnackBarAction(
            label: l10n.actionUndo,
            onPressed: () {
              notifier.restoreTask(deleted);
            },
          ),
        ),
      );
  }

  void _openSortAndGroupSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.okColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (sheetContext) => const _TaskSortAndGroupSheet(),
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.okColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (sheetContext) => const _TaskFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final uiState = ref.watch(tasksControllerProvider);
    final notifier = ref.read(tasksControllerProvider.notifier);
    final lists =
        ref.watch(taskListsProvider).asData?.value ?? const <TaskList>[];
    final sections = ref.watch(taskSectionsProvider);
    final now = ref.watch(clockProvider).now();
    final listsById = <String, TaskList>{for (final l in lists) l.id: l};
    final title = _resolveTitle(uiState, lists, l10n);
    final hasActiveFilter =
        !uiState.showCompleted ||
        uiState.priorityFilter != null ||
        uiState.dueFilter != TaskDueFilter.all;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: colors.background,
      drawer: const TaskListsDrawer(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            _TasksAppBar(
              title: title,
              hasActiveFilter: hasActiveFilter,
              onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
              onOpenSort: _openSortAndGroupSheet,
              onOpenSearch: () => context.push('/search?tab=tasks'),
              onOpenFilter: _openFilterSheet,
            ),
            Expanded(
              child: sections.isEmpty
                  ? const _TasksEmptyState()
                  : ListView.builder(
                      key: const ValueKey<String>('tasks_list_view'),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.xs,
                        AppSpacing.screenHorizontal,
                        96,
                      ),
                      itemCount: sections.length,
                      itemBuilder: (context, index) {
                        final section = sections[index];
                        final isCollapsed = uiState.isSectionCollapsed(section);
                        final sectionTitle = _resolveSectionTitle(
                          section,
                          listsById,
                          l10n,
                        );
                        final isOverdue =
                            section.dateBucket == TaskDateBucket.overdue;

                        return _TaskSectionBlock(
                          section: section,
                          title: sectionTitle,
                          isOverdue: isOverdue,
                          isCollapsed: isCollapsed,
                          now: now,
                          listsById: listsById,
                          onToggleCollapsed: () =>
                              notifier.toggleSectionCollapsed(section.id),
                          onTapTask: (task) => context.push(
                            '/tasks/${Uri.encodeComponent(task.id)}',
                          ),
                          onToggleTask: _handleToggleCompleted,
                          onPostponeTask: _handlePostpone,
                          onMoveTask: _handleMoveToList,
                          onDeleteTask: _handleDelete,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TasksAppBar extends StatelessWidget {
  const _TasksAppBar({
    required this.title,
    required this.hasActiveFilter,
    required this.onOpenDrawer,
    required this.onOpenSort,
    required this.onOpenSearch,
    required this.onOpenFilter,
  });

  final String title;
  final bool hasActiveFilter;
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenSort;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenFilter;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
      child: Row(
        children: <Widget>[
          IconButton(
            key: const ValueKey<String>('tasks_drawer_button'),
            tooltip: l10n.tasksDrawerOpenSemantic,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onOpenDrawer,
            icon: Icon(Icons.menu_open_rounded, color: colors.textPrimary),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.pageTitle(colors),
            ),
          ),
          IconButton(
            key: const ValueKey<String>('tasks_sort_button'),
            tooltip: l10n.tasksSortSemantic,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onOpenSort,
            icon: Icon(Icons.swap_vert_rounded, color: colors.textPrimary),
          ),
          IconButton(
            key: const ValueKey<String>('tasks_search_button'),
            tooltip: l10n.actionSearch,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onOpenSearch,
            icon: Icon(Icons.search_rounded, color: colors.textPrimary),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              IconButton(
                key: const ValueKey<String>('tasks_filter_button'),
                tooltip: l10n.actionFilter,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onOpenFilter,
                icon: Icon(
                  Icons.filter_alt_outlined,
                  color: colors.textPrimary,
                ),
              ),
              if (hasActiveFilter)
                Positioned(
                  right: 11,
                  top: 11,
                  child: IgnorePointer(
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: colors.brandPrimary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskSectionBlock extends StatelessWidget {
  const _TaskSectionBlock({
    required this.section,
    required this.title,
    required this.isOverdue,
    required this.isCollapsed,
    required this.now,
    required this.listsById,
    required this.onToggleCollapsed,
    required this.onTapTask,
    required this.onToggleTask,
    required this.onPostponeTask,
    required this.onMoveTask,
    required this.onDeleteTask,
  });

  final TaskSection section;
  final String title;
  final bool isOverdue;
  final bool isCollapsed;
  final DateTime now;
  final Map<String, TaskList> listsById;
  final VoidCallback onToggleCollapsed;
  final ValueChanged<TaskItem> onTapTask;
  final ValueChanged<TaskItem> onToggleTask;
  final ValueChanged<TaskItem> onPostponeTask;
  final ValueChanged<TaskItem> onMoveTask;
  final ValueChanged<TaskItem> onDeleteTask;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final headerText = l10n.tasksSectionHeaderWithCount(
      title,
      section.tasks.length,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          InkWell(
            key: ValueKey<String>('tasks_section_header_${section.id}'),
            borderRadius: BorderRadius.circular(10),
            onTap: onToggleCollapsed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      headerText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionHeader(colors).copyWith(
                        color: isOverdue ? colors.danger : colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    isCollapsed
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_up_rounded,
                    size: 20,
                    color: isOverdue ? colors.danger : colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (!isCollapsed)
            for (final task in section.tasks)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TaskCard(
                  task: task,
                  now: now,
                  taskList: task.listId != null
                      ? listsById[task.listId!]
                      : null,
                  onTap: () => onTapTask(task),
                  onToggleCompleted: () => onToggleTask(task),
                  onPostpone: () => onPostponeTask(task),
                  onMoveToList: () => onMoveTask(task),
                  onDelete: () => onDeleteTask(task),
                ),
              ),
        ],
      ),
    );
  }
}

class _TasksEmptyState extends StatelessWidget {
  const _TasksEmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Center(
      key: const ValueKey<String>('tasks_empty_state'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.check_circle_outline_rounded,
              size: 56,
              color: colors.textTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.tasksEmptyTitle,
              style: AppTypography.cardTitle(colors),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.tasksEmptySubtitle,
              style: AppTypography.body(colors)
                  .copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskSortAndGroupSheet extends ConsumerWidget {
  const _TaskSortAndGroupSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final uiState = ref.watch(tasksControllerProvider);
    final notifier = ref.read(tasksControllerProvider.notifier);

    final groupOptions = <({TaskGroupBy value, String label, String key})>[
      (
        value: TaskGroupBy.date,
        label: l10n.tasksGroupByDate,
        key: 'tasks_group_date',
      ),
      (
        value: TaskGroupBy.list,
        label: l10n.tasksGroupByList,
        key: 'tasks_group_list',
      ),
      (
        value: TaskGroupBy.priority,
        label: l10n.tasksGroupByPriority,
        key: 'tasks_group_priority',
      ),
      (
        value: TaskGroupBy.none,
        label: l10n.tasksGroupByNone,
        key: 'tasks_group_none',
      ),
    ];

    final sortOptions = <({TaskSortBy value, String label, String key})>[
      (
        value: TaskSortBy.dueDate,
        label: l10n.tasksSortByDueDate,
        key: 'tasks_sort_due_date',
      ),
      (
        value: TaskSortBy.priority,
        label: l10n.tasksSortByPriority,
        key: 'tasks_sort_priority',
      ),
      (
        value: TaskSortBy.createdAt,
        label: l10n.tasksSortByCreatedAt,
        key: 'tasks_sort_created_at',
      ),
      (
        value: TaskSortBy.alphabetical,
        label: l10n.tasksSortByAlphabetical,
        key: 'tasks_sort_alphabetical',
      ),
      (
        value: TaskSortBy.manual,
        label: l10n.tasksSortByManual,
        key: 'tasks_sort_manual',
      ),
    ];

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const OkSheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Text(
                l10n.tasksGroupByTitle.toUpperCase(),
                style: AppTypography.sectionHeader(colors),
              ),
            ),
            for (final option in groupOptions)
              ListTile(
                key: ValueKey<String>(option.key),
                title: Text(option.label, style: AppTypography.body(colors)),
                trailing: uiState.groupBy == option.value
                    ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                    : null,
                onTap: () {
                  notifier.setGroupBy(option.value);
                  Navigator.of(context).pop();
                },
              ),
            Divider(height: 1, color: colors.divider),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Text(
                l10n.tasksSortByTitle.toUpperCase(),
                style: AppTypography.sectionHeader(colors),
              ),
            ),
            for (final option in sortOptions)
              ListTile(
                key: ValueKey<String>(option.key),
                title: Text(option.label, style: AppTypography.body(colors)),
                trailing: uiState.sortBy == option.value
                    ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                    : null,
                onTap: () {
                  notifier.setSortBy(option.value);
                  Navigator.of(context).pop();
                },
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

class _TaskFilterSheet extends ConsumerWidget {
  const _TaskFilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final uiState = ref.watch(tasksControllerProvider);
    final notifier = ref.read(tasksControllerProvider.notifier);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OkSheetHandle(),
              SwitchListTile.adaptive(
                key: const ValueKey<String>('tasks_filter_show_completed'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.tasksFilterShowCompleted,
                  style: AppTypography.body(colors),
                ),
                value: uiState.showCompleted,
                activeTrackColor: colors.brandPrimary,
                onChanged: notifier.setShowCompleted,
              ),
              Divider(height: 1, color: colors.divider),
              const SizedBox(height: 12),
              Text(
                l10n.tasksFilterPriorityTitle.toUpperCase(),
                style: AppTypography.sectionHeader(colors),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    key: const ValueKey<String>('tasks_filter_priority_all'),
                    label: Text(l10n.tasksFilterAllPriorities),
                    selected: uiState.priorityFilter == null,
                    onSelected: (_) => notifier.setPriorityFilter(null),
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('tasks_filter_priority_high'),
                    label: Text(l10n.priorityHigh),
                    selected: uiState.priorityFilter == EventPriority.high,
                    onSelected: (_) =>
                        notifier.setPriorityFilter(EventPriority.high),
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('tasks_filter_priority_medium'),
                    label: Text(l10n.priorityMedium),
                    selected: uiState.priorityFilter == EventPriority.medium,
                    onSelected: (_) =>
                        notifier.setPriorityFilter(EventPriority.medium),
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('tasks_filter_priority_low'),
                    label: Text(l10n.priorityLow),
                    selected: uiState.priorityFilter == EventPriority.low,
                    onSelected: (_) =>
                        notifier.setPriorityFilter(EventPriority.low),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                l10n.tasksFilterDueTitle.toUpperCase(),
                style: AppTypography.sectionHeader(colors),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    key: const ValueKey<String>('tasks_filter_due_all'),
                    label: Text(l10n.tasksFilterDueAll),
                    selected: uiState.dueFilter == TaskDueFilter.all,
                    onSelected: (_) => notifier.setDueFilter(TaskDueFilter.all),
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('tasks_filter_due_with'),
                    label: Text(l10n.tasksFilterDueWithDate),
                    selected: uiState.dueFilter == TaskDueFilter.withDueDate,
                    onSelected: (_) =>
                        notifier.setDueFilter(TaskDueFilter.withDueDate),
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('tasks_filter_due_without'),
                    label: Text(l10n.tasksFilterDueWithoutDate),
                    selected: uiState.dueFilter == TaskDueFilter.withoutDueDate,
                    onSelected: (_) =>
                        notifier.setDueFilter(TaskDueFilter.withoutDueDate),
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
