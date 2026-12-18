// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/permissions/permission_providers.dart';
import 'package:ok_agenda/core/router/app_router.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/my_day/data/my_day_providers.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';

import '../../calendar/calendar_fakes.dart';

final class _TestPermissionGateway implements PermissionGateway {
  _TestPermissionGateway({
    Map<AppPermissionType, AppPermissionStatus>? statuses,
    Map<AppPermissionType, AppPermissionStatus>? requestResults,
  }) : _statuses = Map<AppPermissionType, AppPermissionStatus>.of(
         statuses ?? const <AppPermissionType, AppPermissionStatus>{},
       ),
       _requestResults = Map<AppPermissionType, AppPermissionStatus>.of(
         requestResults ?? const <AppPermissionType, AppPermissionStatus>{},
       );

  final Map<AppPermissionType, AppPermissionStatus> _statuses;
  final Map<AppPermissionType, AppPermissionStatus> _requestResults;
  int openSettingsCalls = 0;

  @override
  Future<AppPermissionStatus> checkStatus(AppPermissionType permission) async {
    return _statuses[permission] ?? AppPermissionStatus.denied;
  }

  @override
  Future<AppPermissionStatus> request(AppPermissionType permission) async {
    final next =
        _requestResults[permission] ??
        _statuses[permission] ??
        AppPermissionStatus.denied;
    _statuses[permission] = next;
    return next;
  }

  @override
  Future<bool> openAppSettings() async {
    openSettingsCalls++;
    return true;
  }
}

final class _TestWeatherRepository implements WeatherRepository {
  bool throwOnSearch = false;

  static const List<GeocodingCity> _cities = <GeocodingCity>[
    GeocodingCity(
      name: 'Bordeaux',
      latitude: 44.8378,
      longitude: -0.5792,
      country: 'France',
      countryCode: 'FR',
      admin1: 'Nouvelle-Aquitaine',
    ),
  ];

  @override
  Future<void> clearCache() async {}

  @override
  Future<WeatherSnapshot?> getCachedWeather() async => null;

  @override
  Future<WeatherState> getWeather({
    required AppSettings settings,
    bool forceRefresh = false,
    bool requestGpsPermission = false,
  }) async {
    if (!settings.weatherUseGps && settings.weatherManualCity != null) {
      return WeatherLoaded(
        snapshot: WeatherSnapshot(
          latitude: settings.weatherManualLat ?? 44.8378,
          longitude: settings.weatherManualLon ?? -0.5792,
          cityName: settings.weatherManualCity!,
          temperatureC: 16,
          apparentTemperatureC: 15,
          weatherCode: 1,
          tempMinC: 10,
          tempMaxC: 18,
          fetchedAt: DateTime.utc(2026, 12, 18, 9, 0),
        ),
      );
    }
    return const WeatherUnconfigured();
  }

  @override
  Future<List<GeocodingCity>> searchCities(
    String query, {
    String language = 'fr',
  }) async {
    if (throwOnSearch) {
      throw Exception('Offline');
    }
    return _cities
        .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

Future<
  ({
    AppDatabase db,
    ProviderContainer container,
    _TestPermissionGateway permissions,
    _TestWeatherRepository weatherRepo,
  })
>
_pumpSettingsApp(
  WidgetTester tester, {
  String route = '/settings',
  _TestPermissionGateway? permissionGateway,
}) async {
  final db = AppDatabase.memory();
  final clock = FixedClock(DateTime(2026, 12, 18, 9, 0));
  final permissions =
      permissionGateway ??
      _TestPermissionGateway(
        statuses: const <AppPermissionType, AppPermissionStatus>{
          AppPermissionType.notifications: AppPermissionStatus.granted,
          AppPermissionType.calendar: AppPermissionStatus.denied,
          AppPermissionType.contacts: AppPermissionStatus.denied,
          AppPermissionType.location: AppPermissionStatus.denied,
        },
      );
  final weatherRepo = _TestWeatherRepository();

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(clock),
      deviceTimezoneProviderProvider.overrideWithValue(
        FixedDeviceTimezoneProvider('Europe/Paris'),
      ),
      notificationPlatformAdapterProvider.overrideWithValue(
        FakeNotificationPlatformAdapter(),
      ),
      nativeCalendarGatewayProvider.overrideWithValue(
        FakeNativeCalendarGateway(),
      ),
      contactsGatewayProvider.overrideWithValue(FakeContactsGateway()),
      localMediaStorageProvider.overrideWithValue(
        FakeLocalMediaStorage(Directory.systemTemp),
      ),
      permissionGatewayProvider.overrideWithValue(permissions),
      weatherRepositoryProvider.overrideWithValue(weatherRepo),
    ],
  );

  addTearDown(() async {
    container.dispose();
    await db.close();
  });

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const OkAgendaApp()),
  );
  await tester.pumpAndSettle();

  unawaited(container.read(appRouterProvider).push(route));
  await tester.pumpAndSettle();

  return (
    db: db,
    container: container,
    permissions: permissions,
    weatherRepo: weatherRepo,
  );
}

void main() {
  group('SettingsScreen (/settings)', () {
    testWidgets(
      'persists week numbers, first day of week, dark theme, and FR->EN locale immediately',
      (tester) async {
        final env = await _pumpSettingsApp(tester);

        // 1. Toggle week numbers switch
        final weekSwitch = find.byKey(
          const ValueKey<String>('settings_week_numbers_switch'),
        );
        expect(weekSwitch, findsOneWidget);
        await tester.tap(weekSwitch);
        await tester.pumpAndSettle();

        var persisted = await env.container
            .read(settingsRepositoryProvider)
            .getSettings();
        expect(persisted.showWeekNumbers, isTrue);

        // 2. Change first day of week to Sunday (7)
        final firstDayTile = find.byKey(
          const ValueKey<String>('settings_first_day_tile'),
        );
        await tester.scrollUntilVisible(firstDayTile, 200);
        await tester.tap(firstDayTile);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('settings_first_day_option_7')),
        );
        await tester.pumpAndSettle();

        persisted = await env.container
            .read(settingsRepositoryProvider)
            .getSettings();
        expect(persisted.firstDayOfWeek, 7);

        // 3. Switch theme to Dark
        final themeTile = find.byKey(
          const ValueKey<String>('settings_theme_tile'),
        );
        await tester.scrollUntilVisible(themeTile, 300);
        await tester.tap(themeTile);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('settings_theme_option_dark')),
        );
        await tester.pumpAndSettle();

        expect(env.container.read(appThemeModeProvider), ThemeMode.dark);

        // 4. Switch language FR -> EN and verify immediate UI update
        final localeTile = find.byKey(
          const ValueKey<String>('settings_locale_tile'),
        );
        await tester.scrollUntilVisible(localeTile, 200);
        await tester.tap(localeTile);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('settings_locale_option_en')),
        );
        await tester.pumpAndSettle();

        expect(env.container.read(appLocaleProvider), const Locale('en'));
        expect(find.text('Settings'), findsOneWidget);
      },
    );

    testWidgets(
      'keeps contacts switch OFF on permission denial and shows EUPL-1.2, Open-Meteo & license page in About',
      (tester) async {
        final env = await _pumpSettingsApp(
          tester,
          permissionGateway: _TestPermissionGateway(
            statuses: const <AppPermissionType, AppPermissionStatus>{
              AppPermissionType.notifications: AppPermissionStatus.granted,
              AppPermissionType.contacts: AppPermissionStatus.denied,
            },
            requestResults: const <AppPermissionType, AppPermissionStatus>{
              AppPermissionType.contacts: AppPermissionStatus.denied,
            },
          ),
        );

        // Tap Contacts switch -> rationale dialog -> Continue -> denied -> graceful dialog
        final contactsSwitch = find.byKey(
          const ValueKey<String>('settings_contacts_switch'),
        );
        await tester.scrollUntilVisible(contactsSwitch, 300);
        await tester.tap(contactsSwitch);
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey<String>('permission_rationale_dialog_contacts'),
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('permission_rationale_continue')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey<String>('permission_denied_dialog_contacts'),
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Fermer'));
        await tester.pumpAndSettle();

        final persisted = await env.container
            .read(settingsRepositoryProvider)
            .getSettings();
        expect(persisted.contactsSyncEnabled, isFalse);

        // Scroll to About section and verify EUPL-1.2, Open-Meteo, and showLicensePage
        final euplTile = find.byKey(
          const ValueKey<String>('settings_license_eupl_tile'),
        );
        await tester.scrollUntilVisible(euplTile, 300);
        expect(find.text('Open Source — EUPL-1.2'), findsOneWidget);

        await tester.tap(euplTile);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('EUROPEAN UNION PUBLIC LICENCE v. 1.2'),
          findsOneWidget,
        );
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        final openMeteoTile = find.byKey(
          const ValueKey<String>('settings_open_meteo_tile'),
        );
        await tester.scrollUntilVisible(openMeteoTile, 250);
        expect(find.textContaining('Open-Meteo'), findsWidgets);

        final thirdPartyTile = find.byKey(
          const ValueKey<String>('settings_third_party_licenses_tile'),
        );
        await tester.scrollUntilVisible(thirdPartyTile, 250);
        await tester.tap(thirdPartyTile);
        await tester.pumpAndSettle();
        expect(find.byType(LicensePage), findsOneWidget);
      },
    );
  });

  group('Settings sub-screens (/settings/calendars, /holidays, /weather)', () {
    testWidgets(
      '/settings/calendars creates a local calendar and shows permission banner',
      (tester) async {
        final env = await _pumpSettingsApp(
          tester,
          route: '/settings/calendars',
        );

        expect(
          find.byKey(
            const ValueKey<String>('settings_calendars_permission_banner'),
          ),
          findsOneWidget,
        );

        final addButton = find.byKey(
          const ValueKey<String>('settings_add_local_calendar_button'),
        );
        await tester.scrollUntilVisible(addButton, 250);
        await tester.tap(addButton);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('settings_local_calendar_name')),
          'Sport',
        );
        await tester.pump();
        await tester.tap(
          find.byKey(
            const ValueKey<String>('settings_local_calendar_save_button'),
          ),
        );
        await tester.pumpAndSettle();

        final calendars = await env.container
            .read(calendarRepositoryProvider)
            .getCalendars();
        expect(calendars.any((c) => c.name == 'Sport'), isTrue);
      },
    );

    testWidgets('/settings/holidays toggles Alsace-Moselle regional option', (
      tester,
    ) async {
      final env = await _pumpSettingsApp(tester, route: '/settings/holidays');

      final alsaceSwitch = find.byKey(
        const ValueKey<String>('settings_holidays_alsace_switch'),
      );
      expect(alsaceSwitch, findsOneWidget);
      await tester.tap(alsaceSwitch);
      await tester.pumpAndSettle();

      final settings = await env.container
          .read(settingsRepositoryProvider)
          .getSettings();
      expect(settings.holidayCountryCode, 'FR-ALSACE');

      // Scroll preview to verify Vendredi saint appears
      await tester.scrollUntilVisible(find.text('Vendredi saint'), 200);
      expect(find.text('Vendredi saint'), findsOneWidget);
    });

    testWidgets(
      '/settings/weather degrades gracefully from denied GPS to manual city search and changes unit',
      (tester) async {
        final env = await _pumpSettingsApp(
          tester,
          route: '/settings/weather',
          permissionGateway: _TestPermissionGateway(
            statuses: const <AppPermissionType, AppPermissionStatus>{
              AppPermissionType.location: AppPermissionStatus.denied,
            },
            requestResults: const <AppPermissionType, AppPermissionStatus>{
              AppPermissionType.location: AppPermissionStatus.denied,
            },
          ),
        );

        // Tap GPS tile -> accept rationale -> denied -> falls back to manual city
        await tester.tap(
          find.byKey(const ValueKey<String>('settings_weather_gps_tile')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('permission_rationale_continue')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey<String>('settings_weather_gps_denied_hint'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('settings_weather_city_input')),
          findsOneWidget,
        );

        // Search and pick Bordeaux
        await tester.enterText(
          find.byKey(const ValueKey<String>('settings_weather_city_input')),
          'Bordeaux',
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('settings_weather_city_result_0')),
        );
        await tester.pumpAndSettle();

        // Switch unit to Fahrenheit
        await tester.tap(
          find.byKey(
            const ValueKey<String>('settings_weather_unit_fahrenheit'),
          ),
        );
        await tester.pumpAndSettle();

        final settings = await env.container
            .read(settingsRepositoryProvider)
            .getSettings();
        expect(settings.weatherUseGps, isFalse);
        expect(settings.weatherManualCity, 'Bordeaux');
        expect(settings.weatherUnit, WeatherUnit.fahrenheit);
      },
    );
  });
}
