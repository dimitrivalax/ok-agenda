// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/features/settings/data/settings_repository_impl.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';

void main() {
  late AppDatabase db;
  late SettingsRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.memory(
      seedDefaultTaskLists: false,
      clock: FixedClock(DateTime.utc(2026, 12, 18, 8, 30)),
    );
    repository = SettingsRepositoryImpl(db.settingsDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('SettingsRepositoryImpl', () {
    test(
      'returns specification defaults from freshly seeded database',
      () async {
        final settings = await repository.getSettings();
        expect(settings, const AppSettings());
      },
    );

    test('persists and restores all 22 settings fields', () async {
      const custom = AppSettings(
        themeMode: AppThemeMode.dark,
        localeCode: AppLocaleCode.en,
        firstDayOfWeek: 7,
        weekendDays: <int>[5, 6],
        showWeekNumbers: true,
        showImportantDatesInMonth: false,
        lockTimezone: true,
        lockedTimezoneId: 'America/New_York',
        defaultReminderMinutes: 30,
        allDayReminderMinutes: 480,
        notificationsEnabled: false,
        contactsSyncEnabled: true,
        holidayCountryCode: 'BE',
        holidaysEnabled: false,
        showIgnoredEvents: false,
        showTasksInCalendar: false,
        showNotesInCalendar: false,
        weatherUseGps: false,
        weatherManualCity: 'Lyon',
        weatherManualLat: 45.764,
        weatherManualLon: 4.8357,
        weatherUnit: WeatherUnit.fahrenheit,
      );

      await repository.saveSettings(custom);
      final reloaded = await repository.getSettings();
      expect(reloaded, custom);
    });

    test(
      'watchSettings emits live updates and resetToDefaults restores defaults',
      () async {
        final iterator = StreamIterator(repository.watchSettings());
        addTearDown(iterator.cancel);

        expect(await iterator.moveNext(), isTrue);
        expect(iterator.current.themeMode, AppThemeMode.system);
        expect(iterator.current.localeCode, AppLocaleCode.fr);

        await repository.updateSettings(
          (current) => current.copyWith(
            themeMode: AppThemeMode.dark,
            localeCode: AppLocaleCode.en,
          ),
        );
        expect(await iterator.moveNext(), isTrue);
        expect(iterator.current.themeMode, AppThemeMode.dark);
        expect(iterator.current.localeCode, AppLocaleCode.en);

        await repository.resetToDefaults();
        expect(await iterator.moveNext(), isTrue);
        expect(iterator.current, const AppSettings());
      },
    );

    test(
      'falls back gracefully on malformed persisted values (Loi de Morgan)',
      () async {
        await db.settingsDao.upsertSettings(
          const AppSettingsTableCompanion(
            themeMode: Value('neon-pink'),
            localeCode: Value('xx'),
            firstDayOfWeek: Value(99),
            weekendDaysJson: Value('{corrupt json'),
            weatherUnit: Value('kelvin'),
          ),
        );

        final settings = await repository.getSettings();
        expect(settings.themeMode, AppThemeMode.system);
        expect(settings.localeCode, AppLocaleCode.fr);
        expect(settings.firstDayOfWeek, 1);
        expect(settings.weekendDays, <int>[6, 7]);
        expect(settings.weatherUnit, WeatherUnit.celsius);
      },
    );

    test('sanitizes out-of-range and duplicate weekend days on save', () async {
      await repository.updateSettings(
        (current) => current.copyWith(
          firstDayOfWeek: 0,
          weekendDays: <int>[6, 6, 0, 8, 7],
        ),
      );

      final reloaded = await repository.getSettings();
      expect(reloaded.firstDayOfWeek, 1);
      expect(reloaded.weekendDays, <int>[6, 7]);
    });
  });
}
