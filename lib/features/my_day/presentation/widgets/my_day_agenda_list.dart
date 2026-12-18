// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/my_day/domain/my_day_agenda_use_case.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Illustrated SVG empty state for `/my-day` (`06-SPEC-MA-JOURNEE.md` section 2.3).
class MyDayEmptyState extends StatelessWidget {
  const MyDayEmptyState({super.key, required this.showingTomorrow});

  final bool showingTomorrow;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Padding(
      key: const ValueKey<String>('my_day_empty_state'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvgPicture.asset(
            'assets/illustrations/my_day_empty.svg',
            width: 176,
            height: 140,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 18),
          Text(
            showingTomorrow
                ? l10n.myDayTomorrowEmptyTitle
                : l10n.myDayEmptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            showingTomorrow
                ? l10n.myDayTomorrowEmptySubtitle
                : l10n.myDayEmptySubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact `En retard (N)` section header with `Tout reporter à aujourd'hui` action.
class MyDayOverdueHeader extends StatelessWidget {
  const MyDayOverdueHeader({
    super.key,
    required this.count,
    required this.onPostponeAll,
  });

  final int count;
  final VoidCallback onPostponeAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 2,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.warning_amber_rounded, size: 16, color: colors.danger),
              const SizedBox(width: 6),
              Text(
                l10n.tasksSectionHeaderWithCount(
                  l10n.tasksSectionOverdue,
                  count,
                ),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.danger,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          TextButton(
            key: const ValueKey<String>('my_day_postpone_overdue'),
            onPressed: onPostponeAll,
            style: TextButton.styleFrom(
              foregroundColor: colors.danger,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(48, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              l10n.myDayOverduePostponeAll,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Uppercase section header for `Journée entière` and `Programme du jour`.
class MyDaySectionHeader extends StatelessWidget {
  const MyDaySectionHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8, left: 4),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.sectionHeader(colors),
      ),
    );
  }
}

/// Unified 20 dp rounded card for events, tasks (with list name & inline checkbox),
/// notes with reminders, holidays, and birthdays in `/my-day`.
class MyDayItemCard extends StatelessWidget {
  const MyDayItemCard({
    super.key,
    required this.item,
    required this.agenda,
    required this.settings,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.onTap,
    required this.onToggleTask,
    this.isOverdue = false,
  });

  final CalendarItem item;
  final MyDayAgenda agenda;
  final AppSettings settings;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final VoidCallback onTap;
  final ValueChanged<TaskCalendarItem> onToggleTask;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final localeTag = Localizations.localeOf(context).toLanguageTag();

    final displayStart = CalendarDateUtils.displayStart(
      item,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );
    final displayEnd = CalendarDateUtils.displayEnd(
      item,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );

    final isMuted = switch (item) {
      EventCalendarItem(:final event) => event.isIgnored,
      TaskCalendarItem(:final isCompleted) => isCompleted,
      _ => false,
    };

    final accentColor = isOverdue ? colors.danger : Color(item.colorHex);
    final barColor = isMuted
        ? accentColor.withValues(alpha: 0.45)
        : accentColor;
    final titleColor = isMuted ? colors.textSecondary : colors.textPrimary;

    final taskListName = item is TaskCalendarItem
        ? agenda.taskListNames[(item as TaskCalendarItem).listId]
        : null;

    final trailingText = isOverdue
        ? (item.isAllDay
              ? DateFormat.MMMd(localeTag).format(displayStart)
              : '${DateFormat.MMMd(localeTag).format(displayStart)} · ${CalendarDateUtils.formatTime(displayStart)}')
        : switch (item) {
            CalendarItem(isAllDay: true) => l10n.allDay,
            NoteReminderCalendarItem() => CalendarDateUtils.formatTime(
              displayStart,
            ),
            TaskCalendarItem() => CalendarDateUtils.formatTime(displayStart),
            _ => CalendarDateUtils.formatTimeRange(displayStart, displayEnd),
          };

    final cardKey = switch (item) {
      EventCalendarItem(:final event) => ValueKey<String>(
        'my_day_event_${event.id}',
      ),
      TaskCalendarItem(:final taskId) => ValueKey<String>(
        'my_day_task_$taskId',
      ),
      NoteReminderCalendarItem(:final noteId) => ValueKey<String>(
        'my_day_note_$noteId',
      ),
      HolidayCalendarItem(:final id) => ValueKey<String>('my_day_holiday_$id'),
      ContactBirthdayCalendarItem(:final id) => ValueKey<String>(
        'my_day_birthday_$id',
      ),
    };

    return Material(
      key: cardKey,
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            item is TaskCalendarItem ? 6 : AppSpacing.cardPaddingHorizontal,
            item is TaskCalendarItem ? 6 : AppSpacing.cardPaddingVertical,
            AppSpacing.cardPaddingHorizontal,
            item is TaskCalendarItem ? 6 : AppSpacing.cardPaddingVertical,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              _MyDayLeading(
                item: item,
                barColor: barColor,
                onToggleTask: onToggleTask,
              ),
              SizedBox(width: item is TaskCalendarItem ? 4 : 12),
              Expanded(
                child: _MyDayCardBody(
                  item: item,
                  titleColor: titleColor,
                  isMuted: isMuted,
                  taskListName: taskListName,
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 108),
                child: Text(
                  trailingText,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isOverdue ? FontWeight.w600 : FontWeight.w400,
                    height: 1.25,
                    color: isOverdue ? colors.danger : colors.textSecondary,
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

class _MyDayLeading extends StatelessWidget {
  const _MyDayLeading({
    required this.item,
    required this.barColor,
    required this.onToggleTask,
  });

  final CalendarItem item;
  final Color barColor;
  final ValueChanged<TaskCalendarItem> onToggleTask;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.okColors;
    return switch (item) {
      TaskCalendarItem() => _MyDayTaskCheckbox(
        task: item as TaskCalendarItem,
        color: barColor,
        semanticLabel: (item as TaskCalendarItem).isCompleted
            ? l10n.taskMarkIncomplete
            : l10n.taskMarkCompleted,
        onTap: () => onToggleTask(item as TaskCalendarItem),
      ),
      NoteReminderCalendarItem(:final hasReminder) => SizedBox(
        width: 28,
        height: 28,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: barColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.sticky_note_2_outlined,
                size: 16,
                color: barColor,
              ),
            ),
            if (hasReminder)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    size: 11,
                    color: barColor,
                  ),
                ),
              ),
          ],
        ),
      ),
      ContactBirthdayCalendarItem() => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: barColor.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.cake_outlined, size: 16, color: barColor),
      ),
      HolidayCalendarItem() || EventCalendarItem() => Container(
        width: 4,
        height: 24,
        decoration: BoxDecoration(
          color: barColor,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    };
  }
}

class _MyDayTaskCheckbox extends StatelessWidget {
  const _MyDayTaskCheckbox({
    required this.task,
    required this.color,
    required this.semanticLabel,
    required this.onTap,
  });

  final TaskCalendarItem task;
  final Color color;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      button: true,
      checked: task.isCompleted,
      label: semanticLabel,
      child: InkResponse(
        key: ValueKey<String>('my_day_task_checkbox_${task.taskId}'),
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                task.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                key: ValueKey<bool>(task.isCompleted),
                size: 22,
                color: task.isCompleted ? colors.success : color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MyDayCardBody extends StatelessWidget {
  const _MyDayCardBody({
    required this.item,
    required this.titleColor,
    required this.isMuted,
    this.taskListName,
  });

  final CalendarItem item;
  final Color titleColor;
  final bool isMuted;
  final String? taskListName;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    final displayTitle = switch (item) {
      EventCalendarItem(:final event)
          when event.emoji != null && event.emoji!.isNotEmpty =>
        '${event.emoji} ${event.title}',
      NoteReminderCalendarItem() when item.title.trim().isEmpty =>
        l10n.notesUntitled,
      _ => item.title,
    };

    final strikeThrough = switch (item) {
      TaskCalendarItem(:final isCompleted) => isCompleted,
      EventCalendarItem(:final event) => event.isIgnored,
      _ => false,
    };

    String? subtitleText;
    IconData? subtitleIcon;
    switch (item) {
      case EventCalendarItem(:final event):
        if (event.location != null && event.location!.trim().isNotEmpty) {
          subtitleText = event.location!.trim();
          subtitleIcon = Icons.location_on_outlined;
        } else {
          final rruleText = CalendarDateUtils.humanizeRrule(event.rrule, l10n);
          if (rruleText != null) {
            subtitleText = rruleText;
            subtitleIcon = Icons.repeat_rounded;
          } else if (event.isIgnored) {
            subtitleText = l10n.eventIgnoredLabel;
          }
        }
      case TaskCalendarItem():
        if (taskListName != null && taskListName!.trim().isNotEmpty) {
          subtitleText = taskListName!.trim();
          subtitleIcon = Icons.list_alt_rounded;
        }
      case NoteReminderCalendarItem(:final previewText, :final hasReminder):
        subtitleIcon = hasReminder
            ? Icons.notifications_none_rounded
            : Icons.link_rounded;
        subtitleText = previewText.trim().isNotEmpty
            ? previewText.trim()
            : l10n.noteReminderLabel;
      case HolidayCalendarItem():
        subtitleText = l10n.holidayLabel;
      case ContactBirthdayCalendarItem():
        subtitleText = l10n.birthdayLabel;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          displayTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: titleColor,
            decoration: strikeThrough ? TextDecoration.lineThrough : null,
          ),
        ),
        if (subtitleText != null && subtitleText.isNotEmpty) ...<Widget>[
          const SizedBox(height: 3),
          Row(
            children: <Widget>[
              if (subtitleIcon != null) ...<Widget>[
                Icon(subtitleIcon, size: 14, color: colors.textSecondary),
                const SizedBox(width: 5),
              ],
              Expanded(
                child: Text(
                  subtitleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: isMuted ? colors.textTertiary : colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
