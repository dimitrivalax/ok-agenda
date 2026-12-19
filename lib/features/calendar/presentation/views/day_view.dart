// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/widgets/current_time_line.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_state.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/calendar_item_tile.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Day view: horizontally swipeable 7-day week strip, all-day pills header,
/// 24-hour vertical timeline with coral time pill + line, and overlapping cards
/// (`05-SPEC-CALENDRIER.md` section 2.4, Honor screenshot `082647`).
class DayView extends ConsumerStatefulWidget {
  const DayView({super.key});

  @override
  ConsumerState<DayView> createState() => _DayViewState();
}

class _DayViewState extends ConsumerState<DayView> {
  static const double _hourHeight = 64;
  static const double _gutterWidth = 58;

  late DateTime _anchorWeekStart;
  late int _anchorFirstDayOfWeek;
  late final PageController _weekStripController;
  late final ScrollController _timelineScrollController;
  bool _isSyncingWeekStrip = false;

  @override
  void initState() {
    super.initState();
    final settings =
        ref.read(appSettingsProvider).asData?.value ?? const AppSettings();
    final selected = ref.read(calendarControllerProvider).selectedDate;
    _anchorFirstDayOfWeek = settings.firstDayOfWeek;
    _anchorWeekStart = CalendarDateUtils.startOfWeek(
      selected,
      _anchorFirstDayOfWeek,
    );
    _weekStripController = PageController(
      initialPage: CalendarDateUtils.virtualPageOrigin,
    );
    final now = ref.read(clockProvider).now();
    final initialHour = math.max(0, math.min(now.hour - 1, 7));
    _timelineScrollController = ScrollController(
      initialScrollOffset: initialHour * _hourHeight,
    );
  }

  @override
  void dispose() {
    _weekStripController.dispose();
    _timelineScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final uiState = ref.watch(calendarControllerProvider);
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final now = ref.watch(clockProvider).now();
    final today = CalendarDateUtils.stripTime(now);
    final timezoneService = ref.watch(timezoneServiceProvider);
    final deviceTimezoneId =
        ref.watch(deviceTimezoneIdProvider).asData?.value ?? 'UTC';

    if (_anchorFirstDayOfWeek != settings.firstDayOfWeek) {
      _anchorFirstDayOfWeek = settings.firstDayOfWeek;
      _anchorWeekStart = CalendarDateUtils.startOfWeek(
        uiState.selectedDate,
        _anchorFirstDayOfWeek,
      );
    }

    ref.listen<DateTime>(
      calendarControllerProvider.select((s) => s.selectedDate),
      (_, nextDate) {
        if (!_weekStripController.hasClients) {
          return;
        }
        final targetPage = CalendarDateUtils.weekPageFor(
          nextDate,
          _anchorWeekStart,
          settings.firstDayOfWeek,
        );
        final currentPage = _weekStripController.page?.round();
        if (currentPage != null && currentPage != targetPage) {
          _isSyncingWeekStrip = true;
          _weekStripController.jumpToPage(targetPage);
          _isSyncingWeekStrip = false;
        }
      },
    );

    final selected = uiState.selectedDate;
    final range = CalendarDateRange(
      start: DateTime.utc(selected.year, selected.month, selected.day - 1),
      end: DateTime.utc(selected.year, selected.month, selected.day + 2),
    );
    final items =
        ref.watch(calendarItemsForRangeProvider(range)).asData?.value ??
        const <CalendarItem>[];

    final dayItems = items
        .where(
          (item) => CalendarDateUtils.itemOccursOnDay(
            item,
            selected,
            settings: settings,
            timezoneService: timezoneService,
            deviceTimezoneId: deviceTimezoneId,
          ),
        )
        .toList();
    final allDayItems = dayItems.where((i) => i.isAllDay).toList();
    final timedItems = dayItems.where((i) => !i.isAllDay).toList();
    final isSelectedToday = CalendarDateUtils.isSameDay(selected, today);

    return Column(
      children: <Widget>[
        SizedBox(
          height: 76,
          child: PageView.builder(
            key: const ValueKey<String>('calendar_day_week_strip'),
            controller: _weekStripController,
            onPageChanged: (page) {
              if (_isSyncingWeekStrip) {
                return;
              }
              final weekStart = CalendarDateUtils.weekStartFromPage(
                page,
                _anchorWeekStart,
              );
              final weekdayOffset =
                  (selected.weekday - settings.firstDayOfWeek + 7) % 7;
              final nextSelected = DateTime(
                weekStart.year,
                weekStart.month,
                weekStart.day + weekdayOffset,
              );
              ref
                  .read(calendarControllerProvider.notifier)
                  .selectDate(nextSelected);
            },
            itemBuilder: (context, page) {
              final weekStart = CalendarDateUtils.weekStartFromPage(
                page,
                _anchorWeekStart,
              );
              final days = List<DateTime>.generate(
                7,
                (i) => DateTime(
                  weekStart.year,
                  weekStart.month,
                  weekStart.day + i,
                ),
              );
              return _DayWeekStripRow(
                days: days,
                selectedDate: selected,
                today: today,
                weekendDays: settings.weekendDays.toSet(),
                onSelectDay: (day) => ref
                    .read(calendarControllerProvider.notifier)
                    .selectDate(day),
              );
            },
          ),
        ),
        if (allDayItems.isNotEmpty)
          _DayAllDaySection(
            items: allDayItems,
            onTapItem: (item) => openCalendarItemDetail(context, item),
            onToggleTask: (task) => unawaited(
              ref
                  .read(calendarControllerProvider.notifier)
                  .toggleTaskCompleted(task),
            ),
          ),
        Expanded(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.card),
            ),
            child: ColoredBox(
              color: colors.surface,
              child: _DayTimelineBody(
                selectedDate: selected,
                isToday: isSelectedToday,
                now: now,
                timedItems: timedItems,
                settings: settings,
                timezoneService: timezoneService,
                deviceTimezoneId: deviceTimezoneId,
                hourHeight: _hourHeight,
                gutterWidth: _gutterWidth,
                scrollController: _timelineScrollController,
                onTapEmptyHour: (hour) => openQuickCreateEvent(
                  context,
                  DateTime(selected.year, selected.month, selected.day, hour),
                ),
                onTapItem: (item) => openCalendarItemDetail(context, item),
                onToggleTask: (task) => unawaited(
                  ref
                      .read(calendarControllerProvider.notifier)
                      .toggleTaskCompleted(task),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DayWeekStripRow extends StatelessWidget {
  const _DayWeekStripRow({
    required this.days,
    required this.selectedDate,
    required this.today,
    required this.weekendDays,
    required this.onSelectDay,
  });

  final List<DateTime> days;
  final DateTime selectedDate;
  final DateTime today;
  final Set<int> weekendDays;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final locale = Localizations.localeOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: <Widget>[
          for (final day in days)
            Expanded(
              child: InkWell(
                key: ValueKey<String>(
                  'day_strip_${day.year}_${day.month}_${day.day}',
                ),
                onTap: () => onSelectDay(day),
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        CalendarDateUtils.formatWeekdayShort(
                          day.weekday,
                          locale,
                        ),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: weekendDays.contains(day.weekday)
                              ? colors.textSecondary
                              : colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: CalendarDateUtils.isSameDay(day, selectedDate)
                            ? colors.brandPrimary
                            : null,
                        shape: BoxShape.circle,
                        border:
                            !CalendarDateUtils.isSameDay(day, selectedDate) &&
                                CalendarDateUtils.isSameDay(day, today)
                            ? Border.all(color: colors.brandPrimary, width: 1.5)
                            : null,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w600,
                              color:
                                  CalendarDateUtils.isSameDay(day, selectedDate)
                                  ? colors.onBrandPrimary
                                  : CalendarDateUtils.isSameDay(day, today)
                                  ? colors.brandPrimary
                                  : weekendDays.contains(day.weekday)
                                  ? colors.textSecondary
                                  : colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayAllDaySection extends StatelessWidget {
  const _DayAllDaySection({
    required this.items,
    required this.onTapItem,
    required this.onToggleTask,
  });

  final List<CalendarItem> items;
  final ValueChanged<CalendarItem> onTapItem;
  final ValueChanged<TaskCalendarItem> onToggleTask;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (var index = 0; index < items.length; index++) ...<Widget>[
                if (index > 0) const SizedBox(width: 8),
                Builder(
                  builder: (context) {
                    final item = items[index];
                    final accent = Color(item.colorHex);
                    return Material(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: item is NoteReminderCalendarItem
                            ? ValueKey<String>(
                                'calendar_note_allday_${item.noteId}',
                              )
                            : null,
                        onTap: () => onTapItem(item),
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
                                if (item
                                    is ContactBirthdayCalendarItem) ...<Widget>[
                                  Icon(
                                    Icons.cake_outlined,
                                    size: 15,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 6),
                                ] else if (item
                                    is NoteReminderCalendarItem) ...<Widget>[
                                  Icon(
                                    Icons.sticky_note_2_outlined,
                                    size: 15,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 6),
                                ] else if (item
                                    is TaskCalendarItem) ...<Widget>[
                                  Semantics(
                                    button: true,
                                    checked: item.isCompleted,
                                    label: item.isCompleted
                                        ? l10n.taskMarkIncomplete
                                        : l10n.taskMarkCompleted,
                                    child: InkWell(
                                      key: ValueKey<String>(
                                        'calendar_task_checkbox_${item.taskId}',
                                      ),
                                      onTap: () => onToggleTask(item),
                                      child: Padding(
                                        padding: const EdgeInsets.all(2),
                                        child: Icon(
                                          item.isCompleted
                                              ? Icons.check_circle_rounded
                                              : Icons
                                                    .radio_button_unchecked_rounded,
                                          size: 16,
                                          color: item.isCompleted
                                              ? colors.success
                                              : accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ] else ...<Widget>[
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: accent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  item is NoteReminderCalendarItem &&
                                          item.title.trim().isEmpty
                                      ? l10n.notesUntitled
                                      : item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: colors.textPrimary,
                                    decoration:
                                        item is TaskCalendarItem &&
                                            item.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.allDay,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DayTimelineBody extends StatelessWidget {
  const _DayTimelineBody({
    required this.selectedDate,
    required this.isToday,
    required this.now,
    required this.timedItems,
    required this.settings,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.hourHeight,
    required this.gutterWidth,
    required this.scrollController,
    required this.onTapEmptyHour,
    required this.onTapItem,
    required this.onToggleTask,
  });

  final DateTime selectedDate;
  final bool isToday;
  final DateTime now;
  final List<CalendarItem> timedItems;
  final AppSettings settings;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final double hourHeight;
  final double gutterWidth;
  final ScrollController scrollController;
  final ValueChanged<int> onTapEmptyHour;
  final ValueChanged<CalendarItem> onTapItem;
  final ValueChanged<TaskCalendarItem> onToggleTask;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final blocks = CalendarDateUtils.layoutTimedBlocks(
      timedItems,
      selectedDate,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );
    final nowTop = ((now.hour * 60 + now.minute) / 60.0) * hourHeight;

    return SingleChildScrollView(
      key: const ValueKey<String>('calendar_day_timeline'),
      controller: scrollController,
      padding: const EdgeInsets.only(top: 10, bottom: 96),
      child: SizedBox(
        height: 24 * hourHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            // Hour rows (label + horizontal divider + tap to quick-create)
            Column(
              children: <Widget>[
                for (var hour = 0; hour < 24; hour++)
                  SizedBox(
                    height: hourHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: gutterWidth,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Text(
                              '${hour.toString().padLeft(2, '0')}:00',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textSecondary,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            key: ValueKey<String>('day_hour_slot_$hour'),
                            onTap: () => onTapEmptyHour(hour),
                            child: Container(
                              height: hourHeight,
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(
                                    color: colors.divider,
                                    width: 0.9,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            // Positioned timed cards
            Positioned(
              left: gutterWidth + 4,
              right: 12,
              top: 0,
              bottom: 0,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: <Widget>[
                      for (final block in blocks)
                        _DayTimedEventCard(
                          block: block,
                          availableWidth: constraints.maxWidth,
                          hourHeight: hourHeight,
                          settings: settings,
                          timezoneService: timezoneService,
                          deviceTimezoneId: deviceTimezoneId,
                          onTap: () => onTapItem(block.item),
                          onToggleTask: onToggleTask,
                        ),
                    ],
                  );
                },
              ),
            ),
            // Current time pill + horizontal coral line
            if (isToday)
              Positioned(
                top: math.max(0, nowTop - 9),
                left: 0,
                right: 0,
                child: CurrentTimeLine.day(
                  key: const ValueKey<String>('day_current_time_line'),
                  timeLabel: CalendarDateUtils.formatTime(now),
                  gutterWidth: gutterWidth,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayTimedEventCard extends StatelessWidget {
  const _DayTimedEventCard({
    required this.block,
    required this.availableWidth,
    required this.hourHeight,
    required this.settings,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.onTap,
    required this.onToggleTask,
  });

  final PositionedTimedBlock block;
  final double availableWidth;
  final double hourHeight;
  final AppSettings settings;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final VoidCallback onTap;
  final ValueChanged<TaskCalendarItem> onToggleTask;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final slotWidth = availableWidth / block.columnCount;
    final left = block.columnIndex * slotWidth;
    final width = math.max(48.0, slotWidth - 4);
    final top = (block.startMinutes / 60.0) * hourHeight + 1;
    final height = math.max(
      34.0,
      ((block.endMinutes - block.startMinutes) / 60.0) * hourHeight - 2,
    );
    final accent = Color(block.item.colorHex);
    final startDisplay = CalendarDateUtils.displayStart(
      block.item,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );
    final endDisplay = CalendarDateUtils.displayEnd(
      block.item,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );

    final title = switch (block.item) {
      EventCalendarItem(:final event)
          when event.emoji != null && event.emoji!.isNotEmpty =>
        '${event.emoji} ${event.title}',
      NoteReminderCalendarItem() when block.item.title.trim().isEmpty =>
        context.l10n.notesUntitled,
      _ => block.item.title,
    };
    final location = switch (block.item) {
      EventCalendarItem(:final event) => event.location,
      _ => null,
    };
    final timeLabel = switch (block.item) {
      NoteReminderCalendarItem() ||
      TaskCalendarItem() => CalendarDateUtils.formatTime(startDisplay),
      _ => CalendarDateUtils.formatTimeRange(startDisplay, endDisplay),
    };

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Material(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: block.item is NoteReminderCalendarItem
              ? ValueKey<String>(
                  'calendar_note_day_${(block.item as NoteReminderCalendarItem).noteId}',
                )
              : null,
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: accent, width: 3.5)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: ClipRect(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      if (block.item is TaskCalendarItem) ...<Widget>[
                        Semantics(
                          button: true,
                          checked: (block.item as TaskCalendarItem).isCompleted,
                          label: (block.item as TaskCalendarItem).isCompleted
                              ? context.l10n.taskMarkIncomplete
                              : context.l10n.taskMarkCompleted,
                          child: InkWell(
                            key: ValueKey<String>(
                              'calendar_task_checkbox_${(block.item as TaskCalendarItem).taskId}',
                            ),
                            onTap: () =>
                                onToggleTask(block.item as TaskCalendarItem),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(
                                (block.item as TaskCalendarItem).isCompleted
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 16,
                                color:
                                    (block.item as TaskCalendarItem).isCompleted
                                    ? colors.success
                                    : accent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ] else if (block.item
                          is NoteReminderCalendarItem) ...<Widget>[
                        Icon(
                          Icons.sticky_note_2_outlined,
                          size: 14,
                          color: accent,
                        ),
                        if ((block.item as NoteReminderCalendarItem)
                            .hasReminder) ...<Widget>[
                          const SizedBox(width: 2),
                          Icon(
                            Icons.notifications_active_outlined,
                            size: 13,
                            color: accent,
                          ),
                        ],
                        const SizedBox(width: 5),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                            decoration:
                                block.item is TaskCalendarItem &&
                                    (block.item as TaskCalendarItem).isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (height >= 44) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      location != null && location.isNotEmpty
                          ? '$timeLabel · $location'
                          : timeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
