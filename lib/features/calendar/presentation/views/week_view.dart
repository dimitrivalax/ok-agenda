// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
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

/// 7-day hourly Week view supporting horizontal week pagination, overlap columns,
/// collapsible all-day strip, landscape detailed layout, and one-time portrait
/// rotation tip (`05-SPEC-CALENDRIER.md` section 2.3, Honor screenshot `082628`).
class WeekView extends ConsumerStatefulWidget {
  const WeekView({super.key});

  @override
  ConsumerState<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends ConsumerState<WeekView> {
  static const double _portraitHourHeight = 56;
  static const double _landscapeHourHeight = 64;

  late DateTime _anchorWeekStart;
  late int _anchorFirstDayOfWeek;
  late final PageController _pageController;
  late final ScrollController _verticalScrollController;
  bool _isSyncingPage = false;
  bool _allDayExpanded = false;
  bool _tipDialogScheduled = false;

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
    _pageController = PageController(
      initialPage: CalendarDateUtils.virtualPageOrigin,
    );
    final now = ref.read(clockProvider).now();
    final initialHour = math.max(0, math.min(now.hour - 1, 7));
    _verticalScrollController = ScrollController(
      initialScrollOffset: initialHour * _portraitHourHeight,
    );

    unawaited(
      SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]),
    );
  }

  @override
  void dispose() {
    unawaited(
      SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
        DeviceOrientation.portraitUp,
      ]),
    );
    _pageController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  void _maybeShowPortraitRotationTip(BuildContext context, bool isPortrait) {
    final hasSeen = ref.read(calendarControllerProvider).hasSeenWeekRotationTip;
    if (!isPortrait || hasSeen || _tipDialogScheduled) {
      return;
    }
    _tipDialogScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      final controller = ref.read(calendarControllerProvider.notifier);
      controller.markWeekRotationTipSeen();
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (_) => const _WeekRotationTipDialog(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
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
        if (!_pageController.hasClients) {
          return;
        }
        final targetPage = CalendarDateUtils.weekPageFor(
          nextDate,
          _anchorWeekStart,
          settings.firstDayOfWeek,
        );
        final currentPage = _pageController.page?.round();
        if (currentPage != null && currentPage != targetPage) {
          _isSyncingPage = true;
          _pageController.jumpToPage(targetPage);
          _isSyncingPage = false;
        }
      },
    );

    final windowSize = MediaQuery.sizeOf(context);
    final isPortrait = windowSize.height > windowSize.width;
    _maybeShowPortraitRotationTip(context, isPortrait);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide =
            constraints.maxWidth >= 600 ||
            constraints.maxWidth > constraints.maxHeight;
        final hourHeight = isWide ? _landscapeHourHeight : _portraitHourHeight;
        final gutterWidth = isWide ? 52.0 : 42.0;

        return PageView.builder(
          key: const ValueKey<String>('calendar_week_pager'),
          controller: _pageController,
          onPageChanged: (page) {
            if (_isSyncingPage) {
              return;
            }
            final weekStart = CalendarDateUtils.weekStartFromPage(
              page,
              _anchorWeekStart,
            );
            final currentSelected = ref
                .read(calendarControllerProvider)
                .selectedDate;
            final weekdayOffset =
                (currentSelected.weekday - settings.firstDayOfWeek + 7) % 7;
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
              (i) =>
                  DateTime(weekStart.year, weekStart.month, weekStart.day + i),
            );
            return _WeekGridPage(
              days: days,
              selectedDate: uiState.selectedDate,
              today: today,
              now: now,
              settings: settings,
              timezoneService: timezoneService,
              deviceTimezoneId: deviceTimezoneId,
              isWide: isWide,
              gutterWidth: gutterWidth,
              hourHeight: hourHeight,
              allDayExpanded: _allDayExpanded,
              scrollController: _verticalScrollController,
              onToggleAllDayExpanded: () =>
                  setState(() => _allDayExpanded = !_allDayExpanded),
              onSelectDay: (day) =>
                  ref.read(calendarControllerProvider.notifier).selectDate(day),
            );
          },
        );
      },
    );
  }
}

class _WeekGridPage extends ConsumerWidget {
  const _WeekGridPage({
    required this.days,
    required this.selectedDate,
    required this.today,
    required this.now,
    required this.settings,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.isWide,
    required this.gutterWidth,
    required this.hourHeight,
    required this.allDayExpanded,
    required this.scrollController,
    required this.onToggleAllDayExpanded,
    required this.onSelectDay,
  });

  final List<DateTime> days;
  final DateTime selectedDate;
  final DateTime today;
  final DateTime now;
  final AppSettings settings;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final bool isWide;
  final double gutterWidth;
  final double hourHeight;
  final bool allDayExpanded;
  final ScrollController scrollController;
  final VoidCallback onToggleAllDayExpanded;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final range = CalendarDateRange(
      start: DateTime.utc(
        days.first.year,
        days.first.month,
        days.first.day - 1,
      ),
      end: DateTime.utc(days.last.year, days.last.month, days.last.day + 2),
    );
    final items =
        ref.watch(calendarItemsForRangeProvider(range)).asData?.value ??
        const <CalendarItem>[];

    final allDayByDay = <List<CalendarItem>>[];
    final timedByDay = <List<CalendarItem>>[];
    var maxAllDayCount = 0;
    for (final day in days) {
      final dayItems = items
          .where(
            (item) => CalendarDateUtils.itemOccursOnDay(
              item,
              day,
              settings: settings,
              timezoneService: timezoneService,
              deviceTimezoneId: deviceTimezoneId,
            ),
          )
          .toList();
      final allDay = dayItems.where((i) => i.isAllDay).toList();
      final timed = dayItems.where((i) => !i.isAllDay).toList();
      allDayByDay.add(allDay);
      timedByDay.add(timed);
      if (allDay.length > maxAllDayCount) {
        maxAllDayCount = allDay.length;
      }
    }

    final isoWeek = CalendarDateUtils.isoWeekNumber(days.first);

    return Column(
      children: <Widget>[
        _WeekHeaderStrip(
          days: days,
          isoWeek: isoWeek,
          selectedDate: selectedDate,
          today: today,
          weekendDays: settings.weekendDays.toSet(),
          gutterWidth: gutterWidth,
          isWide: isWide,
          onSelectDay: onSelectDay,
        ),
        if (maxAllDayCount > 0)
          _WeekAllDayStrip(
            days: days,
            allDayByDay: allDayByDay,
            maxAllDayCount: maxAllDayCount,
            gutterWidth: gutterWidth,
            isExpanded: allDayExpanded,
            onToggleExpanded: onToggleAllDayExpanded,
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
              child: SingleChildScrollView(
                controller: scrollController,
                child: SizedBox(
                  height: 24 * hourHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _WeekHourGutter(
                        width: gutterWidth,
                        hourHeight: hourHeight,
                        isWide: isWide,
                      ),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (var d = 0; d < 7; d++)
                              Expanded(
                                child: _WeekDayColumn(
                                  day: days[d],
                                  isToday: CalendarDateUtils.isSameDay(
                                    days[d],
                                    today,
                                  ),
                                  now: now,
                                  timedItems: timedByDay[d],
                                  settings: settings,
                                  timezoneService: timezoneService,
                                  deviceTimezoneId: deviceTimezoneId,
                                  hourHeight: hourHeight,
                                  isWide: isWide,
                                  onTapEmptyHour: (hour) =>
                                      openQuickCreateEvent(
                                        context,
                                        DateTime(
                                          days[d].year,
                                          days[d].month,
                                          days[d].day,
                                          hour,
                                        ),
                                      ),
                                  onTapItem: (item) =>
                                      openCalendarItemDetail(context, item),
                                  onToggleTask: (task) => unawaited(
                                    ref
                                        .read(
                                          calendarControllerProvider.notifier,
                                        )
                                        .toggleTaskCompleted(task),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekHeaderStrip extends StatelessWidget {
  const _WeekHeaderStrip({
    required this.days,
    required this.isoWeek,
    required this.selectedDate,
    required this.today,
    required this.weekendDays,
    required this.gutterWidth,
    required this.isWide,
    required this.onSelectDay,
  });

  final List<DateTime> days;
  final int isoWeek;
  final DateTime selectedDate;
  final DateTime today;
  final Set<int> weekendDays;
  final double gutterWidth;
  final bool isWide;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);

    return Padding(
      padding: EdgeInsets.only(top: isWide ? 2 : 6, bottom: isWide ? 4 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Semantics(
            label: l10n.weekNumberSemantic(isoWeek),
            child: SizedBox(
              key: const ValueKey<String>('week_number_badge'),
              width: gutterWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '$isoWeek',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                      height: 1.15,
                    ),
                  ),
                  Text(
                    l10n.weekNumberSuffix,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final day in days)
            Expanded(
              child: _WeekHeaderDayCell(
                day: day,
                weekdayLabel: CalendarDateUtils.formatWeekdayShort(
                  day.weekday,
                  locale,
                ),
                isSelected: CalendarDateUtils.isSameDay(day, selectedDate),
                isToday: CalendarDateUtils.isSameDay(day, today),
                isWeekend: weekendDays.contains(day.weekday),
                isWide: isWide,
                onTap: () => onSelectDay(day),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekHeaderDayCell extends StatelessWidget {
  const _WeekHeaderDayCell({
    required this.day,
    required this.weekdayLabel,
    required this.isSelected,
    required this.isToday,
    required this.isWeekend,
    required this.isWide,
    required this.onTap,
  });

  final DateTime day;
  final String weekdayLabel;
  final bool isSelected;
  final bool isToday;
  final bool isWeekend;
  final bool isWide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final circleSize = isWide ? 26.0 : 34.0;
    final dayColor = isSelected
        ? Colors.white
        : isToday
        ? colors.brandPrimary
        : isWeekend
        ? colors.textSecondary
        : colors.textPrimary;

    return InkWell(
      key: ValueKey<String>('week_day_${day.year}_${day.month}_${day.day}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isWide ? 2 : 3),
        child: isWide
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        weekdayLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isWeekend
                              ? colors.textSecondary
                              : colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: circleSize,
                    height: circleSize,
                    decoration: BoxDecoration(
                      color: isSelected ? colors.brandPrimary : null,
                      shape: BoxShape.circle,
                      border: !isSelected && isToday
                          ? Border.all(color: colors.brandPrimary, width: 1.5)
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: dayColor,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      weekdayLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isWeekend
                            ? colors.textSecondary
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: circleSize,
                    height: circleSize,
                    decoration: BoxDecoration(
                      color: isSelected ? colors.brandPrimary : null,
                      shape: BoxShape.circle,
                      border: !isSelected && isToday
                          ? Border.all(color: colors.brandPrimary, width: 1.5)
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: dayColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _WeekAllDayStrip extends StatelessWidget {
  const _WeekAllDayStrip({
    required this.days,
    required this.allDayByDay,
    required this.maxAllDayCount,
    required this.gutterWidth,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.onTapItem,
    required this.onToggleTask,
  });

  final List<DateTime> days;
  final List<List<CalendarItem>> allDayByDay;
  final int maxAllDayCount;
  final double gutterWidth;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final ValueChanged<CalendarItem> onTapItem;
  final ValueChanged<TaskCalendarItem> onToggleTask;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final visibleRows = isExpanded ? math.min(maxAllDayCount, 4) : 1;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.divider, width: 0.8)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: gutterWidth,
            child: maxAllDayCount > 1
                ? Semantics(
                    button: true,
                    label: isExpanded
                        ? l10n.allDayToggleCollapse
                        : l10n.allDayToggleExpand,
                    child: InkWell(
                      onTap: onToggleExpanded,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 4,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l10n.allDay,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 9,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
          ),
          for (var d = 0; d < 7; d++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final item in allDayByDay[d].take(visibleRows))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: InkWell(
                          onTap: () => onTapItem(item),
                          borderRadius: BorderRadius.circular(5),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Color(item.colorHex)
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(5),
                              border: Border(
                                left: BorderSide(
                                  color: Color(item.colorHex),
                                  width: 2.5,
                                ),
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                if (item is TaskCalendarItem) ...<Widget>[
                                  Semantics(
                                    button: true,
                                    checked: item.isCompleted,
                                    label: item.isCompleted
                                        ? l10n.taskMarkIncomplete
                                        : l10n.taskMarkCompleted,
                                    child: GestureDetector(
                                      key: ValueKey<String>(
                                        'calendar_task_checkbox_${item.taskId}',
                                      ),
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => onToggleTask(item),
                                      child: Icon(
                                        item.isCompleted
                                            ? Icons.check_circle_rounded
                                            : Icons
                                                  .radio_button_unchecked_rounded,
                                        size: 11,
                                        color: item.isCompleted
                                            ? colors.success
                                            : Color(item.colorHex),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                ] else if (item
                                    is NoteReminderCalendarItem) ...<Widget>[
                                  Icon(
                                    item.hasReminder
                                        ? Icons.notifications_active_outlined
                                        : Icons.sticky_note_2_outlined,
                                    size: 11,
                                    color: Color(item.colorHex),
                                  ),
                                  const SizedBox(width: 2),
                                ],
                                Expanded(
                                  child: Text(
                                    item is NoteReminderCalendarItem &&
                                            item.title.trim().isEmpty
                                        ? l10n.notesUntitled
                                        : item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          item is TaskCalendarItem &&
                                              item.isCompleted
                                          ? colors.textSecondary
                                          : colors.textPrimary,
                                      decoration:
                                          item is TaskCalendarItem &&
                                              item.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (!isExpanded && allDayByDay[d].length > visibleRows)
                      Text(
                        l10n.moreItemsCount(
                          allDayByDay[d].length - visibleRows,
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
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

class _WeekHourGutter extends StatelessWidget {
  const _WeekHourGutter({
    required this.width,
    required this.hourHeight,
    required this.isWide,
  });

  final double width;
  final double hourHeight;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return SizedBox(
      width: width,
      child: Column(
        children: <Widget>[
          for (var hour = 0; hour < 24; hour++)
            SizedBox(
              height: hourHeight,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    isWide
                        ? '${hour.toString().padLeft(2, '0')}:00'
                        : hour.toString().padLeft(2, '0'),
                    style: TextStyle(fontSize: 11, color: colors.textSecondary),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekDayColumn extends StatelessWidget {
  const _WeekDayColumn({
    required this.day,
    required this.isToday,
    required this.now,
    required this.timedItems,
    required this.settings,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.hourHeight,
    required this.isWide,
    required this.onTapEmptyHour,
    required this.onTapItem,
    required this.onToggleTask,
  });

  final DateTime day;
  final bool isToday;
  final DateTime now;
  final List<CalendarItem> timedItems;
  final AppSettings settings;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final double hourHeight;
  final bool isWide;
  final ValueChanged<int> onTapEmptyHour;
  final ValueChanged<CalendarItem> onTapItem;
  final ValueChanged<TaskCalendarItem> onToggleTask;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final blocks = CalendarDateUtils.layoutTimedBlocks(
      timedItems,
      day,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );

    final nowTop = ((now.hour * 60 + now.minute) / 60.0) * hourHeight;

    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: colors.divider, width: 0.7)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final colWidth = constraints.maxWidth;
          return Stack(
            children: <Widget>[
              // Hour slots (tap to quick-create)
              Column(
                children: <Widget>[
                  for (var hour = 0; hour < 24; hour++)
                    InkWell(
                      onTap: () => onTapEmptyHour(hour),
                      child: Container(
                        height: hourHeight,
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: colors.divider, width: 0.6),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              // Timed event / task / note blocks
              for (final block in blocks)
                _WeekTimedBlock(
                  block: block,
                  colWidth: colWidth,
                  hourHeight: hourHeight,
                  isWide: isWide,
                  settings: settings,
                  timezoneService: timezoneService,
                  deviceTimezoneId: deviceTimezoneId,
                  onTap: () => onTapItem(block.item),
                  onToggleTask: onToggleTask,
                ),
              // Current time line on today's column
              if (isToday)
                Positioned(
                  top: math.max(0, nowTop - 3),
                  left: 0,
                  right: 0,
                  child: const CurrentTimeLine.week(),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _WeekTimedBlock extends StatelessWidget {
  const _WeekTimedBlock({
    required this.block,
    required this.colWidth,
    required this.hourHeight,
    required this.isWide,
    required this.settings,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.onTap,
    required this.onToggleTask,
  });

  final PositionedTimedBlock block;
  final double colWidth;
  final double hourHeight;
  final bool isWide;
  final AppSettings settings;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final VoidCallback onTap;
  final ValueChanged<TaskCalendarItem> onToggleTask;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final slotWidth = colWidth / block.columnCount;
    final left = block.columnIndex * slotWidth + 1;
    final width = math.max(8.0, slotWidth - 2);
    final top = (block.startMinutes / 60.0) * hourHeight + 1;
    final height = math.max(
      20.0,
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
    final location = switch (block.item) {
      EventCalendarItem(:final event) => event.location,
      _ => null,
    };

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Material(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: accent, width: 3)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: ClipRect(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (block.item is TaskCalendarItem) ...<Widget>[
                        Semantics(
                          button: true,
                          checked: (block.item as TaskCalendarItem).isCompleted,
                          label: (block.item as TaskCalendarItem).isCompleted
                              ? context.l10n.taskMarkIncomplete
                              : context.l10n.taskMarkCompleted,
                          child: GestureDetector(
                            key: ValueKey<String>(
                              'calendar_task_checkbox_${(block.item as TaskCalendarItem).taskId}',
                            ),
                            behavior: HitTestBehavior.opaque,
                            onTap: () =>
                                onToggleTask(block.item as TaskCalendarItem),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 1, right: 2),
                              child: Icon(
                                (block.item as TaskCalendarItem).isCompleted
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: isWide ? 12 : 10,
                                color:
                                    (block.item as TaskCalendarItem).isCompleted
                                    ? colors.success
                                    : accent,
                              ),
                            ),
                          ),
                        ),
                      ] else if (block.item
                          is NoteReminderCalendarItem) ...<Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 1, right: 2),
                          child: Icon(
                            (block.item as NoteReminderCalendarItem).hasReminder
                                ? Icons.notifications_active_outlined
                                : Icons.sticky_note_2_outlined,
                            size: isWide ? 12 : 10,
                            color: accent,
                          ),
                        ),
                      ],
                      Expanded(
                        child: Text(
                          block.item is NoteReminderCalendarItem &&
                                  block.item.title.trim().isEmpty
                              ? context.l10n.notesUntitled
                              : block.item.title,
                          maxLines: isWide ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isWide ? 11.5 : 10,
                            fontWeight: FontWeight.w600,
                            color:
                                block.item is TaskCalendarItem &&
                                    (block.item as TaskCalendarItem).isCompleted
                                ? colors.textSecondary
                                : colors.textPrimary,
                            decoration:
                                block.item is TaskCalendarItem &&
                                    (block.item as TaskCalendarItem).isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            height: 1.15,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (isWide && height >= 36)
                    Text(
                      block.item is NoteReminderCalendarItem ||
                              block.item is TaskCalendarItem
                          ? CalendarDateUtils.formatTime(startDisplay)
                          : CalendarDateUtils.formatTimeRange(
                              startDisplay,
                              endDisplay,
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: colors.textSecondary,
                        height: 1.2,
                      ),
                    ),
                  if (isWide &&
                      height >= 54 &&
                      location != null &&
                      location.isNotEmpty)
                    Text(
                      location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: colors.textSecondary,
                        height: 1.2,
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

/// One-time portrait modal explaining landscape Week view (`05-SPEC-CALENDRIER.md`
/// section 2.3, Honor screenshot `082628`).
class _WeekRotationTipDialog extends StatelessWidget {
  const _WeekRotationTipDialog();

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Dialog(
      key: const ValueKey<String>('week_rotation_tip_dialog'),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 170,
                height: 86,
                child: CustomPaint(
                  painter: _LandscapePhoneIllustrationPainter(
                    frameColor: colors.textPrimary.withValues(alpha: 0.72),
                    blockColor: const Color(0xFF93C5FD),
                    lineColor: const Color(0xFF3B82F6),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.weekRotationTipMessage,
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  key: const ValueKey<String>('week_rotation_tip_ok'),
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    backgroundColor: colors.surfaceVariant,
                    foregroundColor: colors.brandPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  child: Text(
                    l10n.actionOk,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.brandPrimary,
                    ),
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

class _LandscapePhoneIllustrationPainter extends CustomPainter {
  const _LandscapePhoneIllustrationPainter({
    required this.frameColor,
    required this.blockColor,
    required this.lineColor,
  });

  final Color frameColor;
  final Color blockColor;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final framePaint = Paint()
      ..color = frameColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 4, size.width - 8, size.height - 8),
      const Radius.circular(12),
    );
    canvas.drawRRect(rect, framePaint);

    // Mini weekday dots at top
    final dotPaint = Paint()..color = blockColor.withValues(alpha: 0.7);
    final step = (size.width - 32) / 6;
    for (var i = 0; i < 7; i++) {
      canvas.drawRect(Rect.fromLTWH(16 + i * step, 13, 6, 5), dotPaint);
    }

    // Mini schedule blocks inside phone
    final fillPaint = Paint()..color = blockColor.withValues(alpha: 0.55);
    final accentPaint = Paint()..color = lineColor.withValues(alpha: 0.7);

    final sampleBlocks = <Rect>[
      const Rect.fromLTWH(16, 26, 30, 14),
      const Rect.fromLTWH(64, 24, 18, 30),
      const Rect.fromLTWH(86, 24, 16, 12),
      const Rect.fromLTWH(122, 34, 30, 14),
      const Rect.fromLTWH(42, 56, 28, 16),
      const Rect.fromLTWH(98, 56, 30, 14),
    ];
    for (final b in sampleBlocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(b, const Radius.circular(2)),
        fillPaint,
      );
      canvas.drawLine(
        Offset(b.left + 3, b.top + 5),
        Offset(b.right - 4, b.top + 5),
        accentPaint..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LandscapePhoneIllustrationPainter oldDelegate) {
    return oldDelegate.frameColor != frameColor ||
        oldDelegate.blockColor != blockColor ||
        oldDelegate.lineColor != lineColor;
  }
}
