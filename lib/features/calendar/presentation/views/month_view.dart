// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_state.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/calendar_item_tile.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Main Month view: 6-week swipeable grid, optional ISO week numbers column,
/// multi-source dots / important-date tags, resizable bottom drawer, and
/// selected-day agenda list (`05-SPEC-CALENDRIER.md` section 2.2).
class MonthView extends ConsumerStatefulWidget {
  const MonthView({super.key});

  @override
  ConsumerState<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends ConsumerState<MonthView> {
  late DateTime _anchorMonth;
  late final PageController _pageController;
  bool _isSyncingPage = false;

  @override
  void initState() {
    super.initState();
    _anchorMonth = ref.read(calendarControllerProvider).focusedMonth;
    _pageController = PageController(
      initialPage: CalendarDateUtils.virtualPageOrigin,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleDrawerDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final current = ref.read(calendarControllerProvider).monthDrawerMode;
    final controller = ref.read(calendarControllerProvider.notifier);

    if (velocity < -180) {
      // Dragged up: expand day list, collapse month grid.
      final next = switch (current) {
        MonthDrawerMode.expanded => MonthDrawerMode.normal,
        MonthDrawerMode.normal => MonthDrawerMode.collapsed,
        MonthDrawerMode.collapsed => MonthDrawerMode.collapsed,
      };
      controller.setMonthDrawerMode(next);
    } else if (velocity > 180) {
      // Dragged down: enlarge month grid.
      final next = switch (current) {
        MonthDrawerMode.collapsed => MonthDrawerMode.normal,
        MonthDrawerMode.normal => MonthDrawerMode.expanded,
        MonthDrawerMode.expanded => MonthDrawerMode.expanded,
      };
      controller.setMonthDrawerMode(next);
    }
  }

  void _cycleDrawerMode() {
    final current = ref.read(calendarControllerProvider).monthDrawerMode;
    final next = switch (current) {
      MonthDrawerMode.normal => MonthDrawerMode.collapsed,
      MonthDrawerMode.collapsed => MonthDrawerMode.expanded,
      MonthDrawerMode.expanded => MonthDrawerMode.normal,
    };
    ref.read(calendarControllerProvider.notifier).setMonthDrawerMode(next);
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(calendarControllerProvider);
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final today = CalendarDateUtils.stripTime(ref.watch(clockProvider).now());
    final now = ref.watch(clockProvider).now();
    final timezoneService = ref.watch(timezoneServiceProvider);
    final deviceTimezoneId =
        ref.watch(deviceTimezoneIdProvider).asData?.value ?? 'UTC';

    ref.listen<DateTime>(
      calendarControllerProvider.select((s) => s.focusedMonth),
      (_, nextMonth) {
        if (!_pageController.hasClients) {
          return;
        }
        final targetPage = CalendarDateUtils.monthPageFor(
          nextMonth,
          _anchorMonth,
        );
        final currentPage = _pageController.page?.round();
        if (currentPage != null && currentPage != targetPage) {
          _isSyncingPage = true;
          _pageController.jumpToPage(targetPage);
          _isSyncingPage = false;
        }
      },
    );

    final gridDays = CalendarDateUtils.monthGridDays(
      uiState.focusedMonth.year,
      uiState.focusedMonth.month,
      settings.firstDayOfWeek,
    );
    final range = CalendarDateRange(
      start: DateTime.utc(
        gridDays.first.year,
        gridDays.first.month,
        gridDays.first.day - 1,
      ),
      end: DateTime.utc(
        gridDays.last.year,
        gridDays.last.month,
        gridDays.last.day + 2,
      ),
    );
    final items =
        ref.watch(calendarItemsForRangeProvider(range)).asData?.value ??
        const <CalendarItem>[];

    final selectedDayItems = items
        .where(
          (item) => CalendarDateUtils.itemOccursOnDay(
            item,
            uiState.selectedDate,
            settings: settings,
            timezoneService: timezoneService,
            deviceTimezoneId: deviceTimezoneId,
          ),
        )
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        const headerHeight = 28.0;
        const drawerHandleHeight = 48.0;
        final usableHeight = math.max(
          56.0,
          availableHeight - headerHeight - drawerHandleHeight,
        );

        final gridHeight = switch (uiState.monthDrawerMode) {
          MonthDrawerMode.collapsed => math.min(68.0, usableHeight * 0.35),
          MonthDrawerMode.normal =>
            usableHeight < 300
                ? usableHeight * 0.65
                : math.min(
                    math.max(220.0, usableHeight * 0.56),
                    usableHeight - 96.0,
                  ),
          MonthDrawerMode.expanded => math.min(
            math.max(260.0, usableHeight * 0.80),
            usableHeight - 40.0,
          ),
        };

        return Column(
          children: <Widget>[
            _MonthWeekdayHeader(
              firstDayOfWeek: settings.firstDayOfWeek,
              weekendDays: settings.weekendDays.toSet(),
              showWeekNumbers: settings.showWeekNumbers,
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: gridHeight.clamp(56.0, usableHeight),
              child: uiState.monthDrawerMode == MonthDrawerMode.collapsed
                  ? _CollapsedWeekRow(
                      selectedDate: uiState.selectedDate,
                      today: today,
                      settings: settings,
                      items: items,
                      timezoneService: timezoneService,
                      deviceTimezoneId: deviceTimezoneId,
                      onSelectDay: (day) => ref
                          .read(calendarControllerProvider.notifier)
                          .selectDate(day),
                    )
                  : PageView.builder(
                      key: const ValueKey<String>('calendar_month_pager'),
                      controller: _pageController,
                      onPageChanged: (page) {
                        if (_isSyncingPage) {
                          return;
                        }
                        final month = CalendarDateUtils.monthFromPage(
                          page,
                          _anchorMonth,
                        );
                        ref
                            .read(calendarControllerProvider.notifier)
                            .setFocusedMonth(month.year, month.month);
                      },
                      itemBuilder: (context, page) {
                        final monthDate = CalendarDateUtils.monthFromPage(
                          page,
                          _anchorMonth,
                        );
                        return _MonthGridPage(
                          monthDate: monthDate,
                          selectedDate: uiState.selectedDate,
                          today: today,
                          settings: settings,
                          drawerMode: uiState.monthDrawerMode,
                          timezoneService: timezoneService,
                          deviceTimezoneId: deviceTimezoneId,
                          onSelectDay: (day) => ref
                              .read(calendarControllerProvider.notifier)
                              .selectDate(day),
                        );
                      },
                    ),
            ),
            Semantics(
              button: true,
              label: context.l10n.monthDrawerHandleSemantic,
              excludeSemantics: true,
              child: GestureDetector(
                key: const ValueKey<String>('month_drawer_handle'),
                behavior: HitTestBehavior.opaque,
                onVerticalDragEnd: _handleDrawerDragEnd,
                onTap: _cycleDrawerMode,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: const Center(child: OkSheetHandle()),
                ),
              ),
            ),
            Expanded(
              child: _MonthSelectedDayList(
                selectedDate: uiState.selectedDate,
                today: today,
                now: now,
                items: selectedDayItems,
                settings: settings,
                timezoneService: timezoneService,
                deviceTimezoneId: deviceTimezoneId,
                onTapItem: (item) => openCalendarItemDetail(context, item),
                onToggleTask: (task) => unawaited(
                  ref
                      .read(calendarControllerProvider.notifier)
                      .toggleTaskCompleted(task),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MonthWeekdayHeader extends StatelessWidget {
  const _MonthWeekdayHeader({
    required this.firstDayOfWeek,
    required this.weekendDays,
    required this.showWeekNumbers,
  });

  final int firstDayOfWeek;
  final Set<int> weekendDays;
  final bool showWeekNumbers;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final locale = Localizations.localeOf(context);
    final ordered = CalendarDateUtils.orderedWeekdays(firstDayOfWeek);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: <Widget>[
          if (showWeekNumbers) const SizedBox(width: 28),
          for (final weekday in ordered)
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    CalendarDateUtils.formatWeekdayShort(weekday, locale),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: weekendDays.contains(weekday)
                          ? colors.textSecondary
                          : colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MonthGridPage extends ConsumerWidget {
  const _MonthGridPage({
    required this.monthDate,
    required this.selectedDate,
    required this.today,
    required this.settings,
    required this.drawerMode,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.onSelectDay,
  });

  final DateTime monthDate;
  final DateTime selectedDate;
  final DateTime today;
  final AppSettings settings;
  final MonthDrawerMode drawerMode;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = CalendarDateUtils.monthGridDays(
      monthDate.year,
      monthDate.month,
      settings.firstDayOfWeek,
    );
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
    final weekendDays = settings.weekendDays.toSet();

    final itemsByDayKey = <int, List<CalendarItem>>{};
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
      if (dayItems.isNotEmpty) {
        itemsByDayKey[_dayKey(day)] = dayItems;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: <Widget>[
          for (var weekIdx = 0; weekIdx < 6; weekIdx++)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (settings.showWeekNumbers)
                    _WeekNumberCell(
                      weekNumber: CalendarDateUtils.isoWeekNumber(
                        days[weekIdx * 7],
                      ),
                    ),
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: _MonthDayCell(
                        day: days[weekIdx * 7 + col],
                        isCurrentMonth:
                            days[weekIdx * 7 + col].month == monthDate.month,
                        isSelected: CalendarDateUtils.isSameDay(
                          days[weekIdx * 7 + col],
                          selectedDate,
                        ),
                        isToday: CalendarDateUtils.isSameDay(
                          days[weekIdx * 7 + col],
                          today,
                        ),
                        isWeekend: weekendDays.contains(
                          days[weekIdx * 7 + col].weekday,
                        ),
                        dayItems:
                            itemsByDayKey[_dayKey(days[weekIdx * 7 + col])] ??
                            const <CalendarItem>[],
                        showImportantDates: settings.showImportantDatesInMonth,
                        isExtendedMode: drawerMode == MonthDrawerMode.expanded,
                        onTap: () => onSelectDay(days[weekIdx * 7 + col]),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;
}

class _CollapsedWeekRow extends StatelessWidget {
  const _CollapsedWeekRow({
    required this.selectedDate,
    required this.today,
    required this.settings,
    required this.items,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.onSelectDay,
  });

  final DateTime selectedDate;
  final DateTime today;
  final AppSettings settings;
  final List<CalendarItem> items;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final weekDays = CalendarDateUtils.weekDays(
      selectedDate,
      settings.firstDayOfWeek,
    );
    final weekendDays = settings.weekendDays.toSet();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (settings.showWeekNumbers)
            _WeekNumberCell(
              weekNumber: CalendarDateUtils.isoWeekNumber(weekDays.first),
            ),
          for (final day in weekDays)
            Expanded(
              child: _MonthDayCell(
                day: day,
                isCurrentMonth: true,
                isSelected: CalendarDateUtils.isSameDay(day, selectedDate),
                isToday: CalendarDateUtils.isSameDay(day, today),
                isWeekend: weekendDays.contains(day.weekday),
                dayItems: items
                    .where(
                      (item) => CalendarDateUtils.itemOccursOnDay(
                        item,
                        day,
                        settings: settings,
                        timezoneService: timezoneService,
                        deviceTimezoneId: deviceTimezoneId,
                      ),
                    )
                    .toList(),
                showImportantDates: settings.showImportantDatesInMonth,
                isExtendedMode: false,
                onTap: () => onSelectDay(day),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekNumberCell extends StatelessWidget {
  const _WeekNumberCell({required this.weekNumber});

  final int weekNumber;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      label: context.l10n.weekNumberSemantic(weekNumber),
      child: SizedBox(
        key: ValueKey<String>('month_week_number_$weekNumber'),
        width: 28,
        child: Center(
          child: Text(
            '$weekNumber',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: colors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthDayCell extends StatelessWidget {
  const _MonthDayCell({
    required this.day,
    required this.isCurrentMonth,
    required this.isSelected,
    required this.isToday,
    required this.isWeekend,
    required this.dayItems,
    required this.showImportantDates,
    required this.isExtendedMode,
    required this.onTap,
  });

  final DateTime day;
  final bool isCurrentMonth;
  final bool isSelected;
  final bool isToday;
  final bool isWeekend;
  final List<CalendarItem> dayItems;
  final bool showImportantDates;
  final bool isExtendedMode;
  final VoidCallback onTap;

  String? _importantOrHolidayLabel() {
    if (!showImportantDates || dayItems.isEmpty) {
      return null;
    }
    for (final item in dayItems) {
      if (item is EventCalendarItem &&
          item.event.eventType == CalendarEventType.importantDay) {
        return item.title;
      }
    }
    for (final item in dayItems) {
      if (item is HolidayCalendarItem) {
        return item.title;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final textColor = isSelected
        ? Colors.white
        : !isCurrentMonth
        ? colors.textTertiary
        : isToday
        ? colors.brandPrimary
        : isWeekend
        ? colors.textSecondary
        : colors.textPrimary;

    final badgeLabel = _importantOrHolidayLabel();

    return InkWell(
      key: ValueKey<String>('month_day_${day.year}_${day.month}_${day.day}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxHeight = constraints.maxHeight;
            if (maxHeight < 24) {
              return Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${day.day}',
                    style: AppTypography.calendarDay(colors).copyWith(
                      fontSize: 13,
                      fontWeight: isSelected || isToday
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected ? colors.brandPrimary : textColor,
                    ),
                  ),
                ),
              );
            }
            final compactCell = maxHeight < 46;
            final circleSize = compactCell
                ? math.min(26.0, maxHeight - 6)
                : 32.0;

            return Column(
              mainAxisAlignment: isExtendedMode
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: <Widget>[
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
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${day.day}',
                        style: AppTypography.calendarDay(colors).copyWith(
                          fontSize: compactCell ? 13.5 : 16,
                          fontWeight: isSelected || isToday
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ),
                  ),
                ),
                if (isExtendedMode &&
                    dayItems.isNotEmpty &&
                    maxHeight >= 46) ...<Widget>[
                  const SizedBox(height: 2),
                  Expanded(
                    child: ClipRect(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (final item in dayItems.take(2))
                            Container(
                              margin: const EdgeInsets.only(bottom: 2),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: Color(item.colorHex)
                                    .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                  color: Color(item.colorHex),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ] else ...<Widget>[
                  if (!compactCell && badgeLabel != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        badgeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w500,
                          color: colors.brandPrimary,
                          height: 1.1,
                        ),
                      ),
                    )
                  else if (dayItems.isNotEmpty && maxHeight >= 30)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: _MultiSourceDots(items: dayItems),
                    )
                  else if (!compactCell)
                    const SizedBox(height: 6),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MultiSourceDots extends StatelessWidget {
  const _MultiSourceDots({required this.items});

  final List<CalendarItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = <Color>[];
    for (final item in items) {
      final c = Color(item.colorHex);
      if (!colors.contains(c)) {
        colors.add(c);
      }
      if (colors.length == 3) {
        break;
      }
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < colors.length; i++) ...<Widget>[
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(color: colors[i], shape: BoxShape.circle),
          ),
          if (i < colors.length - 1) const SizedBox(width: 2.5),
        ],
      ],
    );
  }
}

class _MonthSelectedDayList extends StatelessWidget {
  const _MonthSelectedDayList({
    required this.selectedDate,
    required this.today,
    required this.now,
    required this.items,
    required this.settings,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.onTapItem,
    required this.onToggleTask,
  });

  final DateTime selectedDate;
  final DateTime today;
  final DateTime now;
  final List<CalendarItem> items;
  final AppSettings settings;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final ValueChanged<CalendarItem> onTapItem;
  final ValueChanged<TaskCalendarItem> onToggleTask;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final header = CalendarDateUtils.formatContextualDayHeader(
      selectedDate,
      today,
      locale,
      l10n,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            2,
            AppSpacing.screenHorizontal,
            8,
          ),
          child: Text(
            header,
            key: const ValueKey<String>('month_selected_day_header'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const _MonthEmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    0,
                    AppSpacing.screenHorizontal,
                    88,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return CalendarItemCard(
                      item: item,
                      now: now,
                      settings: settings,
                      timezoneService: timezoneService,
                      deviceTimezoneId: deviceTimezoneId,
                      onTap: () => onTapItem(item),
                      onToggleTask: onToggleTask,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _MonthEmptyState extends StatelessWidget {
  const _MonthEmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Center(
      key: const ValueKey<String>('month_empty_state'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.calendar_today_outlined,
              size: 56,
              color: colors.textTertiary.withValues(alpha: 0.65),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noEvents,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
