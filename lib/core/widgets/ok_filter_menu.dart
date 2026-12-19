// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Floating filter card anchored below the Calendar / My Day filter icon
/// (`03-DESIGN-SYSTEM.md` section 3.6 & `05-SPEC-CALENDRIER.md` section 1.3).
class OkFilterMenu extends StatelessWidget {
  const OkFilterMenu({
    super.key,
    required this.showIgnoredEvents,
    required this.showTasks,
    required this.showNotes,
    required this.calendars,
    required this.onShowIgnoredEventsChanged,
    required this.onShowTasksChanged,
    required this.onShowNotesChanged,
    required this.onCalendarVisibilityChanged,
  });

  final bool showIgnoredEvents;
  final bool showTasks;
  final bool showNotes;
  final List<CalendarAccount> calendars;
  final ValueChanged<bool> onShowIgnoredEventsChanged;
  final ValueChanged<bool> onShowTasksChanged;
  final ValueChanged<bool> onShowNotesChanged;
  final void Function(String calendarId, bool isVisible)
  onCalendarVisibilityChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Material(
      color: colors.surface,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 260, maxWidth: 320),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Block 1 — Events
              _FilterOptionTile(
                key: const ValueKey<String>('filter_show_all_events'),
                label: l10n.filterShowAllEvents,
                isSelected: showIgnoredEvents,
                onTap: () => onShowIgnoredEventsChanged(true),
              ),
              _FilterHairline(color: colors.divider),
              _FilterOptionTile(
                key: const ValueKey<String>('filter_hide_ignored_events'),
                label: l10n.filterHideIgnoredEvents,
                isSelected: !showIgnoredEvents,
                onTap: () => onShowIgnoredEventsChanged(false),
              ),
              _FilterGroupDivider(color: colors.background),

              // Block 2 — Tasks
              _FilterOptionTile(
                key: const ValueKey<String>('filter_show_tasks'),
                label: l10n.filterShowTasks,
                isSelected: showTasks,
                onTap: () => onShowTasksChanged(true),
              ),
              _FilterHairline(color: colors.divider),
              _FilterOptionTile(
                key: const ValueKey<String>('filter_hide_tasks'),
                label: l10n.filterHideTasks,
                isSelected: !showTasks,
                onTap: () => onShowTasksChanged(false),
              ),
              _FilterGroupDivider(color: colors.background),

              // Block 3 — Notes with reminder
              _FilterOptionTile(
                key: const ValueKey<String>('filter_show_notes'),
                label: l10n.filterShowNotes,
                isSelected: showNotes,
                onTap: () => onShowNotesChanged(true),
              ),
              _FilterHairline(color: colors.divider),
              _FilterOptionTile(
                key: const ValueKey<String>('filter_hide_notes'),
                label: l10n.filterHideNotes,
                isSelected: !showNotes,
                onTap: () => onShowNotesChanged(false),
              ),

              // Block 4 — Calendars / Accounts
              if (calendars.isNotEmpty) ...<Widget>[
                _FilterGroupDivider(color: colors.background),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.filterCalendarsSection.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < calendars.length; i++) ...<Widget>[
                  _CalendarToggleTile(
                    key: ValueKey<String>('filter_calendar_${calendars[i].id}'),
                    calendar: calendars[i],
                    onTap: () => onCalendarVisibilityChanged(
                      calendars[i].id,
                      !calendars[i].isVisible,
                    ),
                  ),
                  if (i < calendars.length - 1)
                    _FilterHairline(color: colors.divider),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterOptionTile extends StatelessWidget {
  const _FilterOptionTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                if (isSelected)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: colors.textPrimary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarToggleTile extends StatelessWidget {
  const _CalendarToggleTile({
    super.key,
    required this.calendar,
    required this.onTap,
  });

  final CalendarAccount calendar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final dotColor = Color(calendar.colorHex);

    final semanticName =
        calendar.accountName != null && calendar.accountName!.isNotEmpty
        ? '${calendar.name}, ${calendar.accountName}'
        : calendar.name;

    return Semantics(
      toggled: calendar.isVisible,
      label: semanticName,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: <Widget>[
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        calendar.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w400,
                          color: colors.textPrimary,
                        ),
                      ),
                      if (calendar.accountName != null &&
                          calendar.accountName!.isNotEmpty)
                        Text(
                          calendar.accountName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  calendar.isVisible
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 21,
                  color: calendar.isVisible ? dotColor : colors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterHairline extends StatelessWidget {
  const _FilterHairline({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: color,
    );
  }
}

class _FilterGroupDivider extends StatelessWidget {
  const _FilterGroupDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(height: 6, color: color);
  }
}
