// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-12: Settings verification (week numbers enabled in Month view, first day = Sunday,
/// Dark theme, FR -> EN locale switch) and resilience in offline / GPS denied mode.
void registerSettingsThemeLocaleOfflineTests() {
  testWidgets(
    'E2E-12: configures week numbers, Sunday first day, dark theme, EN locale, and handles offline/GPS-denied gracefully',
    (tester) async {
      final locationService = FakeLocationService(
        result: const LocationPermissionDenied(),
      );
      final env = TestAppEnvironment(locationService: locationService);
      env.weatherGateway.isOffline = true;

      await launchOkAgenda(tester, environment: env);

      // Open /settings via Calendar overflow menu.
      await tapKey(tester, 'calendar_more_button');
      await tapKey(tester, 'calendar_more_settings');

      final settingsScrollable = find.byType(Scrollable).first;

      // 1. Enable Week Numbers switch.
      await scrollAndTapKey(
        tester,
        'settings_week_numbers_switch',
        scrollable: settingsScrollable,
      );

      // 2. Change first day of week to Sunday (DateTime.sunday == 7).
      await scrollAndTapKey(
        tester,
        'settings_first_day_tile',
        scrollable: settingsScrollable,
      );
      await tapKey(tester, 'settings_first_day_option_${DateTime.sunday}');

      // 3. Switch Theme to Dark.
      await scrollAndTapKey(
        tester,
        'settings_theme_tile',
        scrollable: settingsScrollable,
      );
      await tapKey(tester, 'settings_theme_option_dark');

      final darkApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(darkApp.themeMode, ThemeMode.dark);

      // 4. Switch Locale FR -> EN.
      await scrollAndTapKey(
        tester,
        'settings_locale_tile',
        scrollable: settingsScrollable,
      );
      await tapKey(tester, 'settings_locale_option_en');

      final englishApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(englishApp.locale, const Locale('en'));

      // Return to Calendar Month view and verify week number column & EN month title.
      await navigateBack(tester);
      expect(byKey('month_week_number_51'), findsOneWidget);
      expect(find.text('Dec 2026'), findsOneWidget);

      // 5. Verify graceful offline / GPS-denied resilience on My Day (no crash, card rendered).
      await tapKey(tester, 'nav_tab_my_day');
      expect(byKey('my_day_weather_card'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerSettingsThemeLocaleOfflineTests();
}
