// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-01: Navigation between the 4 tabs and state preservation (Week view kept).
void registerNavigationShellTests() {
  testWidgets(
    'E2E-01: navigates across 4 tabs and preserves Calendar Week view state',
    (tester) async {
      await launchOkAgenda(tester);

      // Starts on Calendar (Événements) in Month view.
      expect(byKey('nav_tab_calendar'), findsOneWidget);
      expect(byKey('calendar_month_pager'), findsOneWidget);

      // Switch Calendar to Week view and dismiss optional portrait rotation tip.
      await tapKey(tester, 'calendar_view_week');
      await dismissWeekRotationTipIfVisible(tester);
      expect(byKey('calendar_week_pager'), findsOneWidget);

      // Navigate to Ma journée.
      await tapKey(tester, 'nav_tab_my_day');
      expect(byKey('my_day_weather_card'), findsOneWidget);
      expect(byKey('my_day_go_calendar'), findsOneWidget);

      // Navigate to À faire.
      await tapKey(tester, 'nav_tab_tasks');
      expect(byKey('tasks_drawer_button'), findsOneWidget);
      expect(byKey('tasks_sort_button'), findsOneWidget);

      // Navigate to Notes.
      await tapKey(tester, 'nav_tab_notes');
      expect(byKey('notes_drawer_button'), findsOneWidget);
      expect(byKey('notes_layout_toggle'), findsOneWidget);

      // Return to Événements and verify Week view state was preserved by IndexedStack.
      await tapKey(tester, 'nav_tab_calendar');
      expect(byKey('calendar_week_pager'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerNavigationShellTests();
}
