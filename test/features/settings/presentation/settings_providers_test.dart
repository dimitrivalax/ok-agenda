// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.memory(
      seedDefaultTaskLists: false,
      clock: FixedClock(DateTime.utc(2026, 12, 18, 8, 30)),
    );
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('Settings Riverpod providers', () {
    test('exposes reactive appThemeMode and appLocale driven by Drift', () async {
      // Keep derived providers actively observed so Riverpod 3 does not
      // pause the underlying Drift stream between reads.
      final themeSub = container.listen(appThemeModeProvider, (_, _) {});
      final localeSub = container.listen(appLocaleProvider, (_, _) {});
      addTearDown(themeSub.close);
      addTearDown(localeSub.close);

      // Initial fallback values before stream emits
      expect(themeSub.read(), ThemeMode.system);
      expect(localeSub.read(), const Locale('fr'));

      // Wait for initial database emission
      final initial = await container.read(appSettingsProvider.future);
      expect(initial, const AppSettings());

      final controller = container.read(settingsControllerProvider.notifier);

      await controller.setThemeMode(AppThemeMode.dark);
      await controller.setLocaleCode(AppLocaleCode.en);

      await container
          .read(settingsRepositoryProvider)
          .watchSettings()
          .firstWhere(
            (s) =>
                s.themeMode == AppThemeMode.dark &&
                s.localeCode == AppLocaleCode.en,
          );

      // Pump event queue so StreamProvider processes the latest Drift emission
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(themeSub.read(), ThemeMode.dark);
      expect(localeSub.read(), const Locale('en'));

      await controller.setThemeMode(AppThemeMode.light);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(themeSub.read(), ThemeMode.light);
    });

    test('SettingsController updates all preference groups cleanly', () async {
      final controller = container.read(settingsControllerProvider.notifier);

      await controller.setFirstDayOfWeek(7);
      await controller.setWeekendDays(<int>[5, 6]);
      await controller.setShowWeekNumbers(true);
      await controller.setShowImportantDatesInMonth(false);
      await controller.setTimezoneLock(
        lockTimezone: true,
        lockedTimezoneId: 'Asia/Tokyo',
      );
      await controller.setDefaultReminderMinutes(15);
      await controller.setAllDayReminderMinutes(600);
      await controller.setNotificationsEnabled(false);
      await controller.setContactsSyncEnabled(true);
      await controller.setHolidayCountryCode('CH');
      await controller.setHolidaysEnabled(false);
      await controller.setShowIgnoredEvents(false);
      await controller.setShowTasksInCalendar(false);
      await controller.setShowNotesInCalendar(false);
      await controller.setWeatherManualLocation(
        city: 'Bordeaux',
        lat: 44.8378,
        lon: -0.5792,
      );
      await controller.setWeatherUnit(WeatherUnit.fahrenheit);

      final persisted = await container
          .read(settingsRepositoryProvider)
          .getSettings();
      expect(persisted.firstDayOfWeek, 7);
      expect(persisted.weekendDays, <int>[5, 6]);
      expect(persisted.showWeekNumbers, isTrue);
      expect(persisted.showImportantDatesInMonth, isFalse);
      expect(persisted.lockTimezone, isTrue);
      expect(persisted.lockedTimezoneId, 'Asia/Tokyo');
      expect(persisted.defaultReminderMinutes, 15);
      expect(persisted.allDayReminderMinutes, 600);
      expect(persisted.notificationsEnabled, isFalse);
      expect(persisted.contactsSyncEnabled, isTrue);
      expect(persisted.holidayCountryCode, 'CH');
      expect(persisted.holidaysEnabled, isFalse);
      expect(persisted.showIgnoredEvents, isFalse);
      expect(persisted.showTasksInCalendar, isFalse);
      expect(persisted.showNotesInCalendar, isFalse);
      expect(persisted.weatherUseGps, isFalse);
      expect(persisted.weatherManualCity, 'Bordeaux');
      expect(persisted.weatherManualLat, 44.8378);
      expect(persisted.weatherManualLon, -0.5792);
      expect(persisted.weatherUnit, WeatherUnit.fahrenheit);

      await controller.setWeatherUseGps(true);
      expect(
        (await container.read(settingsRepositoryProvider).getSettings())
            .weatherUseGps,
        isTrue,
      );

      await controller.resetToDefaults();
      expect(
        await container.read(settingsRepositoryProvider).getSettings(),
        const AppSettings(),
      );
    });
  });
}
