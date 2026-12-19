// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-02: Traverse all 5 Calendar views, verify FR public holidays, zero layout errors.
void registerCalendarViewsTests() {
  testWidgets(
    'E2E-02: traverses all 5 calendar views and displays French public holidays without layout errors',
    (tester) async {
      await launchOkAgenda(tester);

      // 1. Year view -> scroll past FAB and tap December 2026 to return to Month view.
      await tapKey(tester, 'calendar_view_year');
      expect(byKey('calendar_year_pager'), findsOneWidget);
      await tester.drag(
        find
            .descendant(
              of: byKey('calendar_year_pager'),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'year_month_2026_12');

      // 2. Month view -> tap December 25, 2026 and verify Christmas holiday (Noël).
      expect(byKey('calendar_month_pager'), findsOneWidget);
      await tapKey(tester, 'month_day_2026_12_25');
      expect(find.textContaining('Noël'), findsWidgets);

      // 3. Week view.
      await tapKey(tester, 'calendar_view_week');
      await dismissWeekRotationTipIfVisible(tester);
      expect(byKey('calendar_week_pager'), findsOneWidget);

      // 4. Day view.
      await tapKey(tester, 'calendar_view_day');
      expect(byKey('calendar_day_week_strip'), findsOneWidget);
      expect(byKey('calendar_day_timeline'), findsOneWidget);

      // 5. Agenda (Événements) view -> displays French holidays including Noël.
      await tapKey(tester, 'calendar_view_agenda');
      expect(byKey('calendar_agenda_list'), findsOneWidget);
      await scrollUntilVisibleSafe(
        tester,
        find.textContaining('Noël'),
        scrollable: find.descendant(
          of: byKey('calendar_agenda_list'),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.textContaining('Noël'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerCalendarViewsTests();
}
