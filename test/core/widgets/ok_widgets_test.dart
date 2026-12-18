// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_theme.dart';
import 'package:ok_agenda/core/widgets/current_time_line.dart';
import 'package:ok_agenda/core/widgets/ok_bottom_nav_bar.dart';
import 'package:ok_agenda/core/widgets/ok_filter_menu.dart';
import 'package:ok_agenda/core/widgets/ok_segmented_pill.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';

Widget _wrapWithApp(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    locale: const Locale('fr'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: theme ?? AppTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('Core MagicOS Widgets', () {
    testWidgets('OkSegmentedPill switches selection and preserves ValueKeys', (
      tester,
    ) async {
      var selected = 'month';
      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: OkSegmentedPill<String>(
                  selectedValue: selected,
                  onChanged: (v) => setState(() => selected = v),
                  options: const <OkSegmentOption<String>>[
                    OkSegmentOption(
                      key: ValueKey<String>('seg_year'),
                      value: 'year',
                      label: 'Année',
                    ),
                    OkSegmentOption(
                      key: ValueKey<String>('seg_month'),
                      value: 'month',
                      label: 'Mois',
                    ),
                    OkSegmentOption(
                      key: ValueKey<String>('seg_week'),
                      value: 'week',
                      label: 'Semaine',
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey<String>('seg_week')));
      await tester.pumpAndSettle();
      expect(selected, 'week');
    });

    testWidgets('OkBottomNavBar renders all 4 tabs and reports taps', (
      tester,
    ) async {
      var activeIndex = 0;
      await tester.pumpWidget(
        _wrapWithApp(
          OkBottomNavBar(
            currentIndex: activeIndex,
            todayDayNumber: 18,
            onTap: (i) => activeIndex = i,
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('nav_tab_calendar')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('nav_tab_my_day')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('nav_tab_tasks')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('nav_tab_notes')),
        findsOneWidget,
      );
      expect(find.text('18'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('nav_tab_notes')));
      expect(activeIndex, 3);
    });

    testWidgets('OkFilterMenu renders all 4 sections in light and dark modes', (
      tester,
    ) async {
      var showIgnored = true;
      var showTasks = true;
      var showNotes = true;
      final cal = CalendarAccount(
        id: 'cal-1',
        name: 'Mon agenda',
        colorHex: 0xFF2F7CF6,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      String? toggledCalendarId;

      for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          _wrapWithApp(
            OkFilterMenu(
              showIgnoredEvents: showIgnored,
              showTasks: showTasks,
              showNotes: showNotes,
              calendars: <CalendarAccount>[cal],
              onShowIgnoredEventsChanged: (v) => showIgnored = v,
              onShowTasksChanged: (v) => showTasks = v,
              onShowNotesChanged: (v) => showNotes = v,
              onCalendarVisibilityChanged: (id, _) => toggledCalendarId = id,
            ),
            theme: theme,
          ),
        );

        expect(
          find.byKey(const ValueKey<String>('filter_show_tasks')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('filter_hide_tasks')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('filter_show_notes')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('filter_hide_notes')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('filter_calendar_cal-1')),
          findsOneWidget,
        );
      }

      await tester.tap(find.byKey(const ValueKey<String>('filter_hide_tasks')));
      expect(showTasks, isFalse);

      await tester.tap(find.byKey(const ValueKey<String>('filter_hide_notes')));
      expect(showNotes, isFalse);

      await tester.tap(
        find.byKey(const ValueKey<String>('filter_hide_ignored_events')),
      );
      expect(showIgnored, isFalse);

      await tester.tap(
        find.byKey(const ValueKey<String>('filter_calendar_cal-1')),
      );
      expect(toggledCalendarId, 'cal-1');
    });

    testWidgets('CurrentTimeLine renders both Day and Week variants', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CurrentTimeLine.day(timeLabel: '08:26'),
              SizedBox(height: 16),
              CurrentTimeLine.week(),
            ],
          ),
        ),
      );
      expect(find.text('08:26'), findsOneWidget);
    });
  });
}
