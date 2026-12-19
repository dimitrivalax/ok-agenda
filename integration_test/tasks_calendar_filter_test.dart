// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-08: Creating a task dated today shows it in Calendar, hiding tasks via filter
/// removes it, and showing tasks brings it back.
void registerTasksCalendarFilterTests() {
  testWidgets(
    'E2E-08: projects today task into Calendar and toggles visibility via task filter',
    (tester) async {
      await launchOkAgenda(tester);

      // Create a task dated today from À faire tab.
      await tapKey(tester, 'nav_tab_tasks');
      await tapKey(tester, 'fab_add');

      const taskTitle = 'Payer la facture fibre';
      await enterTextByKey(tester, 'task_quick_add_input', taskTitle);
      await tapKey(tester, 'task_quick_add_due_button');
      await tapKey(tester, 'quick_due_today');
      await tapKey(tester, 'quick_due_confirm_button');
      await tapKey(tester, 'task_quick_add_submit');

      // Switch to Calendar tab (Événements) -> task appears in today's Month view list.
      await tapKey(tester, 'nav_tab_calendar');
      expect(find.text(taskTitle), findsWidgets);

      // Open filter menu -> Hide tasks -> task disappears from Calendar.
      await tapKey(tester, 'calendar_filter_button');
      await tapKey(tester, 'filter_hide_tasks');
      expect(find.text(taskTitle), findsNothing);

      // Open filter menu -> Show tasks -> task reappears in Calendar.
      await tapKey(tester, 'calendar_filter_button');
      await tapKey(tester, 'filter_show_tasks');
      expect(find.text(taskTitle), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerTasksCalendarFilterTests();
}
