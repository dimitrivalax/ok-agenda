// SPDX-License-Identifier: EUPL-1.2

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Navigates to the detail route corresponding to a [CalendarItem].
void openCalendarItemDetail(BuildContext context, CalendarItem item) {
  switch (item) {
    case EventCalendarItem(:final event, :final startAt):
      final basePath = '/calendar/event/${Uri.encodeComponent(event.id)}';
      final target = event.isRecurring
          ? Uri(
              path: basePath,
              queryParameters: <String, String>{
                'occurrence': startAt.toUtc().toIso8601String(),
              },
            ).toString()
          : basePath;
      context.push(target);
    case TaskCalendarItem(:final taskId):
      context.push('/tasks/${Uri.encodeComponent(taskId)}');
    case NoteReminderCalendarItem(:final noteId):
      context.push('/notes/${Uri.encodeComponent(noteId)}');
    case HolidayCalendarItem():
    case ContactBirthdayCalendarItem():
      break;
  }
}

/// Navigates to `/event/new` pre-filled with a 1-hour slot starting at [start].
void openQuickCreateEvent(BuildContext context, DateTime start) {
  final end = start.add(const Duration(hours: 1));
  final uri = Uri(
    path: '/event/new',
    queryParameters: <String, String>{
      'start': start.toUtc().toIso8601String(),
      'end': end.toUtc().toIso8601String(),
    },
  );
  context.push(uri.toString());
}

/// Unified card tile for displaying any [CalendarItem] in Month view and Agenda view
/// (`05-SPEC-CALENDRIER.md` sections 2.2 & 2.5).
class CalendarItemCard extends StatelessWidget {
  const CalendarItemCard({
    super.key,
    required this.item,
    required this.now,
    required this.settings,
    required this.timezoneService,
    required this.deviceTimezoneId,
    this.onTap,
    this.onToggleTask,
    this.dimPastItems = false,
  });

  final CalendarItem item;
  final DateTime now;
  final AppSettings settings;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final VoidCallback? onTap;
  final ValueChanged<TaskCalendarItem>? onToggleTask;
  final bool dimPastItems;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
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

    final isPast =
        dimPastItems &&
        (item.isAllDay
            ? CalendarDateUtils.stripTime(displayStart)
                  .isBefore(CalendarDateUtils.stripTime(now))
            : displayEnd.isBefore(now));

    final isMuted = switch (item) {
      EventCalendarItem(:final event) => isPast || event.isIgnored,
      TaskCalendarItem(:final isCompleted) => isPast || isCompleted,
      NoteReminderCalendarItem() => isPast,
      HolidayCalendarItem() => isPast,
      ContactBirthdayCalendarItem() => isPast,
    };

    final accentColor = Color(item.colorHex);
    final barColor = isMuted
        ? accentColor.withValues(alpha: 0.45)
        : accentColor;
    final titleColor = isMuted ? colors.textSecondary : colors.textPrimary;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: item is NoteReminderCalendarItem
            ? ValueKey<String>(
                'calendar_note_item_${(item as NoteReminderCalendarItem).noteId}',
              )
            : null,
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
              _CalendarItemLeading(
                item: item,
                barColor: barColor,
                onToggleTask: onToggleTask,
              ),
              SizedBox(width: item is TaskCalendarItem ? 4 : 12),
              Expanded(
                child: _CalendarItemBody(
                  item: item,
                  titleColor: titleColor,
                  isMuted: isMuted,
                ),
              ),
              const SizedBox(width: 12),
              _CalendarItemTrailing(
                item: item,
                displayStart: displayStart,
                displayEnd: displayEnd,
                allDayLabel: l10n.allDay,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarItemLeading extends StatelessWidget {
  const _CalendarItemLeading({
    required this.item,
    required this.barColor,
    this.onToggleTask,
  });

  final CalendarItem item;
  final Color barColor;
  final ValueChanged<TaskCalendarItem>? onToggleTask;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (item) {
      TaskCalendarItem() => _TaskInlineCheckbox(
        task: item as TaskCalendarItem,
        color: barColor,
        semanticLabel: (item as TaskCalendarItem).isCompleted
            ? l10n.taskMarkIncomplete
            : l10n.taskMarkCompleted,
        onTap: onToggleTask == null
            ? null
            : () => onToggleTask!(item as TaskCalendarItem),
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
      NoteReminderCalendarItem(:final hasReminder) => _NoteCalendarBadgeIcon(
        color: barColor,
        hasReminder: hasReminder,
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

class _TaskInlineCheckbox extends StatelessWidget {
  const _TaskInlineCheckbox({
    required this.task,
    required this.color,
    required this.semanticLabel,
    this.onTap,
  });

  final TaskCalendarItem task;
  final Color color;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      button: true,
      checked: task.isCompleted,
      label: semanticLabel,
      child: InkResponse(
        key: ValueKey<String>('calendar_task_checkbox_${task.taskId}'),
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Icon(
              task.isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 22,
              color: task.isCompleted ? colors.success : color,
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarItemBody extends StatelessWidget {
  const _CalendarItemBody({
    required this.item,
    required this.titleColor,
    required this.isMuted,
  });

  final CalendarItem item;
  final Color titleColor;
  final bool isMuted;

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
        final rruleText = CalendarDateUtils.humanizeRrule(event.rrule, l10n);
        if (rruleText != null) {
          subtitleText = rruleText;
          subtitleIcon = Icons.repeat_rounded;
        } else if (event.location != null && event.location!.isNotEmpty) {
          subtitleText = event.location;
          subtitleIcon = Icons.location_on_outlined;
        } else if (event.isIgnored) {
          subtitleText = l10n.eventIgnoredLabel;
        }
      case NoteReminderCalendarItem(:final previewText, :final hasReminder):
        subtitleIcon = hasReminder
            ? Icons.sticky_note_2_outlined
            : Icons.link_rounded;
        subtitleText = previewText.trim().isNotEmpty
            ? previewText.trim()
            : l10n.noteReminderLabel;
      case HolidayCalendarItem():
        subtitleText = l10n.holidayLabel;
      case ContactBirthdayCalendarItem():
        subtitleText = l10n.birthdayLabel;
      case TaskCalendarItem():
        break;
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
          const SizedBox(height: 4),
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

class _CalendarItemTrailing extends StatelessWidget {
  const _CalendarItemTrailing({
    required this.item,
    required this.displayStart,
    required this.displayEnd,
    required this.allDayLabel,
  });

  final CalendarItem item;
  final DateTime displayStart;
  final DateTime displayEnd;
  final String allDayLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final timeText = switch (item) {
      CalendarItem(isAllDay: true) => allDayLabel,
      NoteReminderCalendarItem() => CalendarDateUtils.formatTime(displayStart),
      TaskCalendarItem() => CalendarDateUtils.formatTime(displayStart),
      _ => CalendarDateUtils.formatTimeRange(displayStart, displayEnd),
    };

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 96),
      child: Text(
        timeText,
        textAlign: TextAlign.right,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.5,
          height: 1.25,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _NoteCalendarBadgeIcon extends StatelessWidget {
  const _NoteCalendarBadgeIcon({
    required this.color,
    required this.hasReminder,
  });

  final Color color;
  final bool hasReminder;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return SizedBox(
      width: 28,
      height: 28,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.sticky_note_2_outlined, size: 16, color: color),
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
                  color: color,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
