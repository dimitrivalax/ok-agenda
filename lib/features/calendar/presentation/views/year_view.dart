// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';

/// Year view: 3×4 grid of 12 mini-months inside a rounded MagicOS surface card,
/// horizontally swipeable across years (`05-SPEC-CALENDRIER.md` section 2.1).
class YearView extends ConsumerStatefulWidget {
  const YearView({super.key});

  @override
  ConsumerState<YearView> createState() => _YearViewState();
}

class _YearViewState extends ConsumerState<YearView> {
  late int _anchorYear;
  late final PageController _pageController;
  bool _isSyncingPage = false;

  @override
  void initState() {
    super.initState();
    _anchorYear = ref.read(calendarControllerProvider).focusedMonth.year;
    _pageController = PageController(
      initialPage: CalendarDateUtils.virtualPageOrigin,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int _pageForYear(int year) =>
      CalendarDateUtils.virtualPageOrigin + (year - _anchorYear);

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final today = CalendarDateUtils.stripTime(ref.watch(clockProvider).now());

    ref.listen<int>(
      calendarControllerProvider.select((s) => s.focusedMonth.year),
      (_, nextYear) {
        if (!_pageController.hasClients) {
          return;
        }
        final targetPage = _pageForYear(nextYear);
        final currentPage = _pageController.page?.round();
        if (currentPage != null && currentPage != targetPage) {
          _isSyncingPage = true;
          _pageController.jumpToPage(targetPage);
          _isSyncingPage = false;
        }
      },
    );

    return PageView.builder(
      key: const ValueKey<String>('calendar_year_pager'),
      controller: _pageController,
      onPageChanged: (page) {
        if (_isSyncingPage) {
          return;
        }
        final year = _anchorYear + (page - CalendarDateUtils.virtualPageOrigin);
        ref.read(calendarControllerProvider.notifier).setFocusedYear(year);
      },
      itemBuilder: (context, page) {
        final year = _anchorYear + (page - CalendarDateUtils.virtualPageOrigin);
        return _YearCardPage(
          year: year,
          today: today,
          firstDayOfWeek: settings.firstDayOfWeek,
          weekendDays: settings.weekendDays.toSet(),
          onMonthTap: (month) => ref
              .read(calendarControllerProvider.notifier)
              .openMonth(year, month),
        );
      },
    );
  }
}

class _YearCardPage extends StatelessWidget {
  const _YearCardPage({
    required this.year,
    required this.today,
    required this.firstDayOfWeek,
    required this.weekendDays,
    required this.onMonthTap,
  });

  final int year;
  final DateTime today;
  final int firstDayOfWeek;
  final Set<int> weekendDays;
  final ValueChanged<int> onMonthTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final orderedWeekdays = CalendarDateUtils.orderedWeekdays(firstDayOfWeek);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 88),
            child: Column(
              children: <Widget>[
                for (var row = 0; row < 4; row++) ...<Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (var col = 0; col < 3; col++) ...<Widget>[
                        Expanded(
                          child: _MiniMonthTile(
                            key: ValueKey<String>(
                              'year_month_${year}_${row * 3 + col + 1}',
                            ),
                            year: year,
                            month: row * 3 + col + 1,
                            today: today,
                            orderedWeekdays: orderedWeekdays,
                            firstDayOfWeek: firstDayOfWeek,
                            weekendDays: weekendDays,
                            onTap: () => onMonthTap(row * 3 + col + 1),
                          ),
                        ),
                        if (col < 2) const SizedBox(width: 10),
                      ],
                    ],
                  ),
                  if (row < 3) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniMonthTile extends StatelessWidget {
  const _MiniMonthTile({
    super.key,
    required this.year,
    required this.month,
    required this.today,
    required this.orderedWeekdays,
    required this.firstDayOfWeek,
    required this.weekendDays,
    required this.onTap,
  });

  final int year;
  final int month;
  final DateTime today;
  final List<int> orderedWeekdays;
  final int firstDayOfWeek;
  final Set<int> weekendDays;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final locale = Localizations.localeOf(context);
    final monthName = CalendarDateUtils.formatMonthName(year, month, locale);
    final isCurrentMonth = year == today.year && month == today.month;

    final firstOfMonth = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingBlanks = (firstOfMonth.weekday - firstDayOfWeek + 7) % 7;
    final totalCells = leadingBlanks + daysInMonth;
    final weekRows = (totalCells / 7).ceil();

    return Semantics(
      button: true,
      label: '$monthName $year',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                monthName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isCurrentMonth
                      ? colors.brandPrimary
                      : colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  for (final weekday in orderedWeekdays)
                    Expanded(
                      child: Center(
                        child: Text(
                          CalendarDateUtils.formatWeekdaySingleLetter(
                            weekday,
                            locale,
                          ),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: colors.textTertiary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              for (var week = 0; week < weekRows; week++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1.5),
                  child: Row(
                    children: <Widget>[
                      for (var col = 0; col < 7; col++)
                        Expanded(
                          child: _MiniDayCell(
                            year: year,
                            month: month,
                            dayNumber: week * 7 + col - leadingBlanks + 1,
                            daysInMonth: daysInMonth,
                            today: today,
                            isWeekend: weekendDays.contains(
                              orderedWeekdays[col],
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
    );
  }
}

class _MiniDayCell extends StatelessWidget {
  const _MiniDayCell({
    required this.year,
    required this.month,
    required this.dayNumber,
    required this.daysInMonth,
    required this.today,
    required this.isWeekend,
  });

  final int year;
  final int month;
  final int dayNumber;
  final int daysInMonth;
  final DateTime today;
  final bool isWeekend;

  @override
  Widget build(BuildContext context) {
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: 15);
    }
    final colors = context.okColors;
    final isToday =
        today.year == year && today.month == month && today.day == dayNumber;

    return SizedBox(
      height: 15,
      child: Center(
        child: isToday
            ? Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  color: colors.brandPrimary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$dayNumber',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              )
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$dayNumber',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w400,
                    color: isWeekend
                        ? colors.textSecondary
                        : colors.textPrimary,
                    height: 1.1,
                  ),
                ),
              ),
      ),
    );
  }
}
