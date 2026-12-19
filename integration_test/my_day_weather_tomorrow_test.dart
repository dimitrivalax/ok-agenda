// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-06: My Day opens with mocked weather card + unified today schedule,
/// transitions to Tomorrow view and back to Today.
void registerMyDayWeatherTomorrowTests() {
  testWidgets(
    'E2E-06: displays mocked weather card and unified items in My Day, switches to Tomorrow and back',
    (tester) async {
      await launchOkAgenda(tester);

      // Create an event for today so My Day displays a unified schedule item.
      await tapKey(tester, 'fab_add');
      await enterTextByKey(tester, 'event_title_input', 'Standup Matinal');
      await tapKey(tester, 'event_save_button');
      await clearSnackBars(tester);

      // Switch to Ma journée tab.
      await tapKey(tester, 'nav_tab_my_day');
      await clearSnackBars(tester);

      // Verify mocked weather card (Paris, 12°) and today's item.
      expect(byKey('my_day_weather_card'), findsOneWidget);
      expect(find.textContaining('Paris'), findsWidgets);
      expect(find.textContaining('12°'), findsWidgets);
      expect(find.textContaining('Standup Matinal'), findsWidgets);

      // Transition to Tomorrow view via tomorrow hint control.
      await tapKey(tester, 'my_day_tomorrow_hint');
      expect(byKey('my_day_page_tomorrow'), findsOneWidget);
      expect(byKey('my_day_today_hint'), findsOneWidget);

      // Return to Today view.
      await tapKey(tester, 'my_day_today_hint');
      expect(byKey('my_day_weather_card'), findsOneWidget);
      expect(find.textContaining('Standup Matinal'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerMyDayWeatherTomorrowTests();
}
