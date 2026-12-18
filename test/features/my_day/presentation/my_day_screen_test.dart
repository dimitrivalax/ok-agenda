// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/my_day/data/my_day_providers.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/notes/data/note_providers.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/tasks/data/task_providers.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

import '../../calendar/calendar_fakes.dart';

final class _FakeWeatherRepository implements WeatherRepository {
  _FakeWeatherRepository({required this.state});

  static const List<GeocodingCity> _cities = <GeocodingCity>[
    GeocodingCity(
      name: 'Lyon',
      latitude: 45.7640,
      longitude: 4.8357,
      country: 'France',
      countryCode: 'FR',
      admin1: 'Auvergne-Rhône-Alpes',
    ),
  ];

  WeatherState state;
  int getWeatherCalls = 0;

  @override
  Future<void> clearCache() async {}

  @override
  Future<WeatherSnapshot?> getCachedWeather() async {
    return switch (state) {
      WeatherLoaded(:final snapshot) => snapshot,
      WeatherPermissionDenied(:final cachedSnapshot) => cachedSnapshot,
      _ => null,
    };
  }

  @override
  Future<WeatherState> getWeather({
    required AppSettings settings,
    bool forceRefresh = false,
    bool requestGpsPermission = false,
  }) async {
    getWeatherCalls++;
    if (!settings.weatherUseGps &&
        settings.weatherManualCity != null &&
        settings.weatherManualLat != null) {
      return WeatherLoaded(
        snapshot: WeatherSnapshot(
          latitude: settings.weatherManualLat!,
          longitude: settings.weatherManualLon ?? 0,
          cityName: settings.weatherManualCity!,
          temperatureC: 15,
          apparentTemperatureC: 14,
          weatherCode: 0,
          tempMinC: 9,
          tempMaxC: 17,
          fetchedAt: DateTime.utc(2026, 12, 18, 8, 30),
        ),
      );
    }
    return state;
  }

  @override
  Future<List<GeocodingCity>> searchCities(
    String query, {
    String language = 'fr',
  }) async {
    return _cities
        .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

WeatherSnapshot _parisSnapshot() => WeatherSnapshot(
  latitude: 48.8566,
  longitude: 2.3522,
  cityName: 'Paris',
  temperatureC: 12,
  apparentTemperatureC: 10,
  weatherCode: 2,
  tempMinC: 7,
  tempMaxC: 14,
  fetchedAt: DateTime(2026, 12, 18, 8, 15).toUtc(),
  tomorrowForecast: DailyWeatherForecast(
    date: DateTime(2026, 12, 19),
    weatherCode: 61,
    tempMinC: 6,
    tempMaxC: 13,
  ),
);

Future<
  ({
    AppDatabase db,
    FixedClock clock,
    ProviderContainer container,
    _FakeWeatherRepository weatherRepo,
  })
>
_pumpMyDayApp(
  WidgetTester tester, {
  DateTime? fixedNow,
  WeatherState? weatherState,
  AppThemeMode themeMode = AppThemeMode.light,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final clock = FixedClock(fixedNow ?? DateTime(2026, 12, 18, 8, 30));
  final db = AppDatabase.memory(seedDefaultTaskLists: false, clock: clock);
  addTearDown(db.close);

  final weatherRepo = _FakeWeatherRepository(
    state: weatherState ?? WeatherLoaded(snapshot: _parisSnapshot()),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock),
        appDatabaseProvider.overrideWithValue(db),
        nativeCalendarGatewayProvider.overrideWithValue(
          FakeNativeCalendarGateway(),
        ),
        contactsGatewayProvider.overrideWithValue(FakeContactsGateway()),
        notificationPlatformAdapterProvider.overrideWithValue(
          FakeNotificationPlatformAdapter(),
        ),
        deviceTimezoneProviderProvider.overrideWithValue(
          FixedDeviceTimezoneProvider('Europe/Paris'),
        ),
        weatherRepositoryProvider.overrideWithValue(weatherRepo),
      ],
      child: const OkAgendaApp(),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(OkAgendaApp)),
  );
  if (themeMode != AppThemeMode.system) {
    await container
        .read(settingsControllerProvider.notifier)
        .setThemeMode(themeMode);
    await tester.pumpAndSettle();
  }

  // Navigate to Ma journée tab
  await tester.tap(find.byKey(const ValueKey<String>('nav_tab_my_day')));
  await tester.pumpAndSettle();

  return (db: db, clock: clock, container: container, weatherRepo: weatherRepo);
}

void main() {
  group('MyDayScreen — empty state, weather states, greetings & tomorrow transition', () {
    testWidgets(
      'renders empty illustrated state, AppBar keys with >=48dp hit targets, loaded weather, and opens detail sheet',
      (tester) async {
        await _pumpMyDayApp(tester);

        expect(find.text('Ma journée'), findsWidgets);
        expect(find.text('18 décembre'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('my_day_go_calendar')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('my_day_filter_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('my_day_weather_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('my_day_tomorrow_hint')),
          findsOneWidget,
        );

        // Accessibility hit target check (>= 48x48 dp)
        final goCalSize = tester.getSize(
          find.byKey(const ValueKey<String>('my_day_go_calendar')),
        );
        final filterSize = tester.getSize(
          find.byKey(const ValueKey<String>('my_day_filter_button')),
        );
        expect(goCalSize.width, greaterThanOrEqualTo(48));
        expect(goCalSize.height, greaterThanOrEqualTo(48));
        expect(filterSize.width, greaterThanOrEqualTo(48));
        expect(filterSize.height, greaterThanOrEqualTo(48));

        // Weather card content + morning greeting
        expect(find.text('12°'), findsOneWidget);
        expect(find.text('Paris · Éclaircies ⛅'), findsOneWidget);
        expect(find.text('7°/14°'), findsOneWidget);
        expect(
          find.text('Bonjour, passez une bonne journée !'),
          findsOneWidget,
        );

        // Illustrated SVG empty state
        expect(
          find.byKey(const ValueKey<String>('my_day_empty_state')),
          findsOneWidget,
        );
        expect(
          find.text("Quelle est votre tâche aujourd'hui ?"),
          findsOneWidget,
        );
        expect(
          find.text('Appuyez sur "+" pour noter vos événements.'),
          findsOneWidget,
        );

        // Tap weather card -> opens detail sheet with feels-like, tomorrow preview, and °C/°F toggle
        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_weather_card')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('weather_detail_sheet')),
          findsOneWidget,
        );
        expect(find.text('Ressentie 10°C'), findsOneWidget);

        // Switch unit to Fahrenheit
        await tester.tap(
          find.byKey(const ValueKey<String>('weather_unit_fahrenheit')),
        );
        await tester.pumpAndSettle();
        expect(find.text('54°F'), findsOneWidget);
      },
    );

    testWidgets('displays unconfigured weather prompt', (tester) async {
      await _pumpMyDayApp(tester, weatherState: const WeatherUnconfigured());
      expect(find.text('–°'), findsOneWidget);
      expect(find.text('Appuyez pour la météo ☀️'), findsOneWidget);
    });

    testWidgets('displays offline-cached weather with last updated time', (
      tester,
    ) async {
      await _pumpMyDayApp(
        tester,
        weatherState: WeatherLoaded(
          snapshot: _parisSnapshot().copyWith(isFromCache: true, isStale: true),
          offlineFallback: true,
        ),
      );
      expect(find.textContaining('Mis à jour à'), findsOneWidget);
    });

    testWidgets('displays offline-unavailable state when no cache exists', (
      tester,
    ) async {
      await _pumpMyDayApp(
        tester,
        weatherState: const WeatherOfflineUnavailable(),
      );
      expect(find.text('Météo indisponible hors ligne'), findsOneWidget);
    });

    testWidgets(
      'opens manual city picker on permission-denied state and loads selected city',
      (tester) async {
        await _pumpMyDayApp(
          tester,
          weatherState: const WeatherPermissionDenied(),
        );
        expect(
          find.text('Localisation refusée · Choisir une ville'),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_weather_card')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('weather_city_search_sheet')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const ValueKey<String>('weather_city_search_input')),
          'Lyon',
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('weather_city_result_0')),
        );
        await tester.pumpAndSettle();

        expect(find.text('15°'), findsOneWidget);
        expect(find.text('Lyon · Ciel dégagé ☀️'), findsOneWidget);
      },
    );

    testWidgets(
      'shows evening greeting at 19:30 and renders cleanly in dark mode',
      (tester) async {
        await _pumpMyDayApp(
          tester,
          fixedNow: DateTime(2026, 12, 18, 19, 30),
          themeMode: AppThemeMode.dark,
        );
        expect(find.text('Bonsoir !'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'displays overdue tasks, unified day list, supports inline task check + undo, filter toggle, and Tomorrow view',
      (tester) async {
        final env = await _pumpMyDayApp(tester);
        final calRepo = env.container.read(calendarRepositoryProvider);
        final taskRepo = env.container.read(taskRepositoryProvider);
        final noteRepo = env.container.read(noteRepositoryProvider);

        // Seed task list, overdue task, today timed task, today event, today note reminder, and tomorrow event
        final workList = await taskRepo.saveTaskList(
          TaskList(
            id: 'list-work',
            name: 'Travail',
            colorHex: 0xFFF2542D,
            iconName: 'work',
            createdAt: DateTime.utc(2026, 12, 1),
          ),
        );
        await taskRepo.saveTask(
          TaskItem(
            id: 'overdue-1',
            listId: workList.id,
            title: 'Envoyer contrat',
            dueAt: DateTime.utc(2026, 12, 16),
            hasDueTime: false,
            createdAt: DateTime.utc(2026, 12, 10),
            updatedAt: DateTime.utc(2026, 12, 10),
          ),
        );
        await taskRepo.saveTask(
          TaskItem(
            id: 'today-task-1',
            listId: workList.id,
            title: 'Relire specs',
            dueAt: DateTime(2026, 12, 18, 10, 0).toUtc(),
            hasDueTime: true,
            createdAt: DateTime.utc(2026, 12, 18),
            updatedAt: DateTime.utc(2026, 12, 18),
          ),
        );
        await calRepo.saveEvent(
          CalendarEvent(
            id: 'today-event-1',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Standup produit',
            location: 'Salle Horizon',
            startAt: DateTime(2026, 12, 18, 9, 0).toUtc(),
            endAt: DateTime(2026, 12, 18, 9, 30).toUtc(),
            timezoneId: 'Europe/Paris',
            updatedAt: DateTime.utc(2026, 12, 18),
          ),
        );
        await noteRepo.saveNote(
          NoteItem(
            id: 'today-note-1',
            title: 'Idées sprint',
            blocks: <NoteBlock>[
              ParagraphBlock.plain(id: 'b1', text: 'Vérifier météo'),
            ],
            plainText: 'Vérifier météo',
            reminderAt: DateTime(2026, 12, 18, 14, 0).toUtc(),
            showInCalendar: true,
            createdAt: DateTime.utc(2026, 12, 18),
            updatedAt: DateTime.utc(2026, 12, 18),
          ),
        );
        await calRepo.saveEvent(
          CalendarEvent(
            id: 'tomorrow-event-1',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Marché de Noël',
            startAt: DateTime(2026, 12, 19, 11, 0).toUtc(),
            endAt: DateTime(2026, 12, 19, 13, 0).toUtc(),
            timezoneId: 'Europe/Paris',
            updatedAt: DateTime.utc(2026, 12, 18),
          ),
        );
        await tester.pumpAndSettle();

        // Overdue + unified schedule visible
        expect(find.text('En retard (1)'), findsOneWidget);
        expect(find.text('Envoyer contrat'), findsOneWidget);
        expect(find.text('Standup produit'), findsOneWidget);
        expect(find.text('Salle Horizon'), findsOneWidget);
        expect(find.text('Relire specs'), findsOneWidget);
        expect(find.text('Idées sprint'), findsOneWidget);

        // Inline check task -> SnackBar with Annuler -> Undo restores it
        await tester.tap(
          find.byKey(
            const ValueKey<String>('my_day_task_checkbox_today-task-1'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Annuler'), findsOneWidget);

        var updatedTask = await taskRepo.getTaskById('today-task-1');
        expect(updatedTask?.isCompleted, isTrue);

        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
        updatedTask = await taskRepo.getTaskById('today-task-1');
        expect(updatedTask?.isCompleted, isFalse);

        // Postpone all overdue tasks to today
        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_postpone_overdue')),
        );
        await tester.pumpAndSettle();
        expect(find.text('En retard (1)'), findsNothing);
        expect(find.text('Envoyer contrat'), findsOneWidget);

        // Filter button hides tasks
        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_hide_tasks')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Relire specs'), findsNothing);
        expect(find.text('Standup produit'), findsOneWidget);

        // Tap tomorrow hint -> opens Tomorrow view with tomorrow weather & event
        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_tomorrow_hint')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Demain'), findsOneWidget);
        expect(find.text('19 décembre'), findsOneWidget);
        expect(find.text('Paris · Pluie faible 🌦️'), findsOneWidget);
        expect(find.text('6°/13°'), findsOneWidget);
        expect(find.text('Marché de Noël'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('my_day_today_hint')),
          findsOneWidget,
        );

        // Return to Today by tapping top hint
        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_today_hint')),
        );
        await tester.pumpAndSettle();
        expect(find.text('18 décembre'), findsOneWidget);
        expect(find.text('Standup produit'), findsOneWidget);

        // Go to Calendar button navigates to /calendar
        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_go_calendar')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('calendar_view_month')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'supports vertical swipe-up to Tomorrow, swipe-down to Today, and tapping event/task/note cards',
      (tester) async {
        final env = await _pumpMyDayApp(tester);
        final calRepo = env.container.read(calendarRepositoryProvider);
        final taskRepo = env.container.read(taskRepositoryProvider);
        final noteRepo = env.container.read(noteRepositoryProvider);

        await calRepo.saveEvent(
          CalendarEvent(
            id: 'nav-event-1',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Atelier design',
            startAt: DateTime(2026, 12, 18, 10, 0).toUtc(),
            endAt: DateTime(2026, 12, 18, 11, 0).toUtc(),
            timezoneId: 'Europe/Paris',
            updatedAt: DateTime.utc(2026, 12, 18),
          ),
        );
        await taskRepo.saveTask(
          TaskItem(
            id: 'nav-task-1',
            title: 'Acheter café',
            dueAt: DateTime(2026, 12, 18, 11, 30).toUtc(),
            hasDueTime: true,
            createdAt: DateTime.utc(2026, 12, 18),
            updatedAt: DateTime.utc(2026, 12, 18),
          ),
        );
        await noteRepo.saveNote(
          NoteItem(
            id: 'nav-note-1',
            title: 'Note réunion',
            blocks: <NoteBlock>[
              ParagraphBlock.plain(id: 'b2', text: 'Ordre du jour'),
            ],
            plainText: 'Ordre du jour',
            reminderAt: DateTime(2026, 12, 18, 16, 0).toUtc(),
            showInCalendar: true,
            createdAt: DateTime.utc(2026, 12, 18),
            updatedAt: DateTime.utc(2026, 12, 18),
          ),
        );
        await tester.pumpAndSettle();

        // Swipe up on bottom hint -> Tomorrow
        await tester.fling(
          find.byKey(const ValueKey<String>('my_day_tomorrow_hint')),
          const Offset(0, -120),
          600,
        );
        await tester.pumpAndSettle();
        expect(find.text('Demain'), findsOneWidget);
        expect(find.text('19 décembre'), findsOneWidget);

        // Swipe down on top hint -> Today
        await tester.fling(
          find.byKey(const ValueKey<String>('my_day_today_hint')),
          const Offset(0, 120),
          600,
        );
        await tester.pumpAndSettle();
        expect(find.text('18 décembre'), findsOneWidget);

        // Tap event card -> opens EventDetailScreen
        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_event_nav-event-1')),
        );
        await tester.pumpAndSettle();
        expect(find.text("Détail de l'événement"), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Tap task card -> opens TaskDetailScreen
        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_task_nav-task-1')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Détail de la tâche'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Tap note card -> opens NoteEditorScreen
        await tester.tap(
          find.byKey(const ValueKey<String>('my_day_note_nav-note-1')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('note_title_input')),
          findsOneWidget,
        );
      },
    );
  });
}
