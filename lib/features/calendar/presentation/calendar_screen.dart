// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/widgets/ok_segmented_pill.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_state.dart';
import 'package:ok_agenda/features/calendar/presentation/views/agenda_view.dart';
import 'package:ok_agenda/features/calendar/presentation/views/day_view.dart';
import 'package:ok_agenda/features/calendar/presentation/views/month_view.dart';
import 'package:ok_agenda/features/calendar/presentation/views/week_view.dart';
import 'package:ok_agenda/features/calendar/presentation/views/year_view.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/calendar_app_bar.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Main Calendar screen (`/calendar`) featuring the dynamic AppBar,
/// 5-segment Honor pill switcher, and the 5 Calendar views
/// (`05-SPEC-CALENDRIER.md` sections 1 & 2).
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final viewMode = ref.watch(
      calendarControllerProvider.select((s) => s.viewMode),
    );
    final isCompactHeight = MediaQuery.sizeOf(context).height < 460;

    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            CalendarAppBar(compact: isCompactHeight),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                isCompactHeight ? 2 : 4,
                AppSpacing.screenHorizontal,
                isCompactHeight ? 4 : 8,
              ),
              child: OkSegmentedPill<CalendarViewMode>(
                selectedValue: viewMode,
                onChanged: (mode) => ref
                    .read(calendarControllerProvider.notifier)
                    .setViewMode(mode),
                options: <OkSegmentOption<CalendarViewMode>>[
                  OkSegmentOption<CalendarViewMode>(
                    key: const ValueKey<String>('calendar_view_year'),
                    value: CalendarViewMode.year,
                    label: l10n.calendarViewYear,
                  ),
                  OkSegmentOption<CalendarViewMode>(
                    key: const ValueKey<String>('calendar_view_month'),
                    value: CalendarViewMode.month,
                    label: l10n.calendarViewMonth,
                  ),
                  OkSegmentOption<CalendarViewMode>(
                    key: const ValueKey<String>('calendar_view_week'),
                    value: CalendarViewMode.week,
                    label: l10n.calendarViewWeek,
                  ),
                  OkSegmentOption<CalendarViewMode>(
                    key: const ValueKey<String>('calendar_view_day'),
                    value: CalendarViewMode.day,
                    label: l10n.calendarViewDay,
                  ),
                  OkSegmentOption<CalendarViewMode>(
                    key: const ValueKey<String>('calendar_view_agenda'),
                    value: CalendarViewMode.agenda,
                    label: l10n.calendarViewAgenda,
                  ),
                ],
              ),
            ),
            Expanded(child: _CalendarViewBody(viewMode: viewMode)),
          ],
        ),
      ),
    );
  }
}

class _CalendarViewBody extends StatelessWidget {
  const _CalendarViewBody({required this.viewMode});

  final CalendarViewMode viewMode;

  @override
  Widget build(BuildContext context) {
    return switch (viewMode) {
      CalendarViewMode.year => const YearView(),
      CalendarViewMode.month => const MonthView(),
      CalendarViewMode.week => const WeekView(),
      CalendarViewMode.day => const DayView(),
      CalendarViewMode.agenda => const AgendaView(),
    };
  }
}
