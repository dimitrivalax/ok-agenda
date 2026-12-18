// SPDX-License-Identifier: EUPL-1.2

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/event_form_pickers.dart';
import 'package:ok_agenda/features/tasks/domain/task_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_grouping_engine.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Ordered catalog of icon identifiers available for custom [TaskList]s.
const List<String> kTaskListIconNames = <String>[
  'person',
  'work',
  'shopping_cart',
  'home',
  'star',
  'fitness_center',
  'school',
  'flight',
  'favorite',
  'folder',
  'list',
  'lightbulb',
];

/// Resolves a stored `task_lists.icon_name` string to a Material [IconData].
IconData resolveTaskListIcon(String iconName) {
  return switch (iconName) {
    'person' => Icons.person_outline_rounded,
    'work' => Icons.work_outline_rounded,
    'shopping_cart' => Icons.shopping_cart_outlined,
    'home' => Icons.home_outlined,
    'star' => Icons.star_outline_rounded,
    'fitness_center' => Icons.fitness_center_rounded,
    'school' => Icons.school_outlined,
    'flight' => Icons.flight_outlined,
    'favorite' => Icons.favorite_border_rounded,
    'folder' => Icons.folder_outlined,
    'lightbulb' => Icons.lightbulb_outline_rounded,
    _ => Icons.format_list_bulleted_rounded,
  };
}

/// Priority border color for task checkboxes (`07-SPEC-A-FAIRE.md` section 2.2).
Color taskPriorityBorderColor(EventPriority priority, AppColors colors) {
  return switch (priority) {
    EventPriority.high => colors.danger,
    EventPriority.medium => colors.warning,
    EventPriority.low => colors.textSecondary,
  };
}

/// Formats a task's due date/time concisely (`Aujourd'hui 14:00`, `Demain`, `22 déc.`).
String formatTaskDueLabel(
  TaskItem task, {
  required DateTime now,
  required Locale locale,
  required AppLocalizations l10n,
}) {
  final dueDay = TaskGroupingEngine.dueLocalDay(task);
  if (dueDay == null) {
    return '';
  }
  final today = CalendarDateUtils.stripTime(now);
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  final yesterday = DateTime(today.year, today.month, today.day - 1);

  final String dayText;
  if (dueDay == today) {
    dayText = l10n.today;
  } else if (dueDay == tomorrow) {
    dayText = l10n.tomorrow;
  } else if (dueDay == yesterday) {
    dayText = l10n.yesterday;
  } else {
    final tag = locale.toLanguageTag();
    final pattern = dueDay.year == today.year ? 'd MMM' : 'd MMM y';
    dayText = DateFormat(pattern, tag).format(dueDay);
  }

  if (task.hasDueTime && task.dueAt != null) {
    final local = task.dueAt!.toLocal();
    return '$dayText · ${CalendarDateUtils.formatTime(local)}';
  }
  return dayText;
}

/// Localized header title for a [TaskDateBucket].
String formatTaskDateBucketTitle(TaskDateBucket bucket, AppLocalizations l10n) {
  return switch (bucket) {
    TaskDateBucket.overdue => l10n.tasksSectionOverdue,
    TaskDateBucket.today => l10n.tasksSectionToday,
    TaskDateBucket.tomorrow => l10n.tasksSectionTomorrow,
    TaskDateBucket.upcoming => l10n.tasksSectionUpcoming,
    TaskDateBucket.noDate => l10n.tasksSectionNoDate,
    TaskDateBucket.completed => l10n.tasksSectionCompleted,
  };
}

/// Sentinel returned by [showMoveTaskListSheet] when moving to Uncategorized (`null`).
const String kUncategorizedListSentinel = '__uncategorized__';

/// Opens a bottom sheet letting the user move a task to any custom list or Uncategorized.
Future<String?> showMoveTaskListSheet(
  BuildContext context, {
  required List<TaskList> lists,
  required String? selectedListId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) =>
        _MoveTaskListSheet(lists: lists, selectedListId: selectedListId),
  );
}

class _MoveTaskListSheet extends StatelessWidget {
  const _MoveTaskListSheet({required this.lists, required this.selectedListId});

  final List<TaskList> lists;
  final String? selectedListId;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const OkSheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: AppSpacing.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.tasksMoveToListTitle,
                style: AppTypography.cardTitle(colors),
              ),
            ),
          ),
          ListTile(
            key: const ValueKey<String>('task_list_option_uncategorized'),
            leading: Icon(Icons.inbox_outlined, color: colors.textSecondary),
            title: Text(
              l10n.tasksUncategorized,
              style: AppTypography.body(colors),
            ),
            trailing: selectedListId == null
                ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                : null,
            onTap: () => Navigator.of(context).pop(kUncategorizedListSentinel),
          ),
          for (final list in lists)
            ListTile(
              key: ValueKey<String>('task_list_option_${list.id}'),
              leading: Icon(
                resolveTaskListIcon(list.iconName),
                color: Color(list.colorHex),
              ),
              title: Text(list.name, style: AppTypography.body(colors)),
              trailing: selectedListId == list.id
                  ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                  : null,
              onTap: () => Navigator.of(context).pop(list.id),
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

/// Opens the quick postpone bottom sheet (*Demain*, *Semaine prochaine*, *Choisir une date…*).
Future<DateTime?> showPostponeTaskSheet(
  BuildContext context, {
  required DateTime now,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => _PostponeTaskSheet(now: now),
  );
}

class _PostponeTaskSheet extends StatelessWidget {
  const _PostponeTaskSheet({required this.now});

  final DateTime now;

  Future<void> _pickCustomDate(BuildContext context) async {
    final today = CalendarDateUtils.stripTime(now);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(today.year, today.month, today.day + 1),
      firstDate: DateTime(2000, 1, 1),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null && context.mounted) {
      Navigator.of(context).pop(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final today = CalendarDateUtils.stripTime(now);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final nextWeek = DateTime(today.year, today.month, today.day + 7);

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const OkSheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: AppSpacing.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.tasksPostponeTitle,
                style: AppTypography.cardTitle(colors),
              ),
            ),
          ),
          ListTile(
            key: const ValueKey<String>('postpone_option_tomorrow'),
            leading: Icon(Icons.wb_sunny_outlined, color: colors.brandPrimary),
            title: Text(
              l10n.tasksPostponeTomorrow,
              style: AppTypography.body(colors),
            ),
            onTap: () => Navigator.of(context).pop(tomorrow),
          ),
          ListTile(
            key: const ValueKey<String>('postpone_option_next_week'),
            leading: Icon(Icons.next_week_outlined, color: colors.brandPrimary),
            title: Text(
              l10n.tasksPostponeNextWeek,
              style: AppTypography.body(colors),
            ),
            onTap: () => Navigator.of(context).pop(nextWeek),
          ),
          ListTile(
            key: const ValueKey<String>('postpone_option_pick_date'),
            leading: Icon(
              Icons.calendar_month_outlined,
              color: colors.textSecondary,
            ),
            title: Text(
              l10n.tasksPostponePickDate,
              style: AppTypography.body(colors),
            ),
            onTap: () => _pickCustomDate(context),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

/// Opens a task recurrence picker including *Jours ouvrés* (`FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR`)
/// plus standard presets and the full custom RRULE builder (`07-SPEC-A-FAIRE.md` section 4).
Future<String?> showTaskRecurrencePickerSheet(
  BuildContext context, {
  String? currentRrule,
  required DateTime anchorDate,
  required int firstDayOfWeek,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => _TaskRecurrencePickerSheet(
      currentRrule: currentRrule,
      anchorDate: anchorDate,
      firstDayOfWeek: firstDayOfWeek,
    ),
  );
}

class _TaskRecurrencePickerSheet extends StatelessWidget {
  const _TaskRecurrencePickerSheet({
    required this.currentRrule,
    required this.anchorDate,
    required this.firstDayOfWeek,
  });

  static const String weekdaysRrule = 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR';

  final String? currentRrule;
  final DateTime anchorDate;
  final int firstDayOfWeek;

  Future<void> _openFullPicker(BuildContext context) async {
    final result = await showRecurrencePickerSheet(
      context,
      currentRrule: currentRrule,
      anchorDate: anchorDate,
      firstDayOfWeek: firstDayOfWeek,
    );
    if (result != null && context.mounted) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final normalized = currentRrule?.trim().toUpperCase();

    final presets = <({String key, String label, String value})>[
      (
        key: 'task_rrule_none',
        label: l10n.recurrenceNever,
        value: kClearRruleSentinel,
      ),
      (
        key: 'task_rrule_daily',
        label: l10n.recurrenceDaily,
        value: 'FREQ=DAILY',
      ),
      (
        key: 'task_rrule_weekdays',
        label: l10n.recurrenceWeekdays,
        value: weekdaysRrule,
      ),
      (
        key: 'task_rrule_weekly',
        label: l10n.recurrenceWeekly,
        value: 'FREQ=WEEKLY',
      ),
      (
        key: 'task_rrule_monthly',
        label: l10n.recurrenceMonthly,
        value: 'FREQ=MONTHLY',
      ),
      (
        key: 'task_rrule_yearly',
        label: l10n.recurrenceYearly,
        value: 'FREQ=YEARLY',
      ),
    ];

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const OkSheetHandle(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.xs,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.eventRecurrenceLabel,
                  style: AppTypography.cardTitle(colors),
                ),
              ),
            ),
            for (final preset in presets)
              ListTile(
                key: ValueKey<String>(preset.key),
                title: Text(preset.label, style: AppTypography.body(colors)),
                trailing:
                    (preset.value == kClearRruleSentinel &&
                            (normalized == null || normalized.isEmpty)) ||
                        preset.value == normalized
                    ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                    : null,
                onTap: () => Navigator.of(context).pop(preset.value),
              ),
            ListTile(
              key: const ValueKey<String>('task_rrule_custom'),
              title: Text(
                l10n.recurrenceCustom,
                style: AppTypography.body(colors).copyWith(
                  color: colors.brandPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colors.textTertiary,
              ),
              onTap: () => _openFullPicker(context),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
