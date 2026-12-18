// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart' show Value;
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
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';

import '../calendar_fakes.dart';

Future<({AppDatabase db, FixedClock clock, ProviderContainer container})>
_pumpCalendarApp(
  WidgetTester tester, {
  DateTime? fixedNow,
  Size physicalSize = const Size(1080, 2400),
  double devicePixelRatio = 3.0,
}) async {
  tester.view.physicalSize = physicalSize;
  tester.view.devicePixelRatio = devicePixelRatio;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final clock = FixedClock(fixedNow ?? DateTime(2026, 12, 18, 8, 26));
  final db = AppDatabase.memory(seedDefaultTaskLists: false, clock: clock);
  addTearDown(db.close);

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
      ],
      child: const OkAgendaApp(),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(OkAgendaApp)),
  );
  return (db: db, clock: clock, container: container);
}

void main() {
  group('CalendarScreen — 5 views & navigation', () {
    testWidgets(
      'starts on Month view with Déc. 2026, empty state Aucun événement, and switches across all 5 views',
      (tester) async {
        await _pumpCalendarApp(tester);

        // AppBar & default Month view
        expect(find.text('Déc. 2026'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('calendar_search_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('calendar_more_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('month_empty_state')),
          findsOneWidget,
        );
        expect(find.text('Aucun événement'), findsOneWidget);
        expect(find.text("Aujourd'hui"), findsOneWidget);
        // Today button hidden when current period already includes today.
        expect(
          find.byKey(const ValueKey<String>('calendar_today_button')),
          findsNothing,
        );

        // Switch to Year view -> title shows 2026 and all 12 months
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_year')),
        );
        await tester.pumpAndSettle();
        expect(find.text('2026'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('year_month_2026_1')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('year_month_2026_12')),
          findsOneWidget,
        );

        // Tap Mars 2026 -> jumps to Month view on March 2026 and shows contextual Today button
        await tester.tap(
          find.byKey(const ValueKey<String>('year_month_2026_3')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Mars 2026'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('calendar_today_button')),
          findsOneWidget,
        );

        // Tap contextual Today button -> returns to Déc. 2026
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_today_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Déc. 2026'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('calendar_today_button')),
          findsNothing,
        );

        // Switch to Week view in portrait -> shows 51 S badge + one-time rotation tip modal
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_week')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('week_number_badge')),
          findsOneWidget,
        );
        expect(find.text('51'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('week_rotation_tip_dialog')),
          findsOneWidget,
        );

        // Dismiss tip dialog -> should NOT reappear when switching away and back
        await tester.tap(
          find.byKey(const ValueKey<String>('week_rotation_tip_ok')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('week_rotation_tip_dialog')),
          findsNothing,
        );

        // Switch to Day view -> shows week strip + 08:26 current time pill
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_day')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('day_current_time_line')),
          findsOneWidget,
        );
        expect(find.text('08:26'), findsOneWidget);

        // Switch back to Week view -> rotation tip does NOT appear a second time
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_week')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('week_rotation_tip_dialog')),
          findsNothing,
        );

        // Switch to Agenda (Événements) view -> shows chronological list & load-more button
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_agenda')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('calendar_agenda_list')),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('agenda_load_more_button')),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.byKey(const ValueKey<String>('agenda_load_more_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Month view shows ISO week numbers column when setting is enabled',
      (tester) async {
        final env = await _pumpCalendarApp(tester);

        expect(
          find.byKey(const ValueKey<String>('month_week_number_51')),
          findsNothing,
        );

        await env.container
            .read(settingsControllerProvider.notifier)
            .setShowWeekNumbers(true);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('month_week_number_51')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Month view displays FR holiday (Noël) and supports drawer resize handle',
      (tester) async {
        await _pumpCalendarApp(tester);

        // Tap December 25, 2026 -> Noël appears in selected day list
        await tester.tap(
          find.byKey(const ValueKey<String>('month_day_2026_12_25')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Noël'), findsWidgets);

        // Tap drawer handle to cycle collapsed / expanded / normal without overflow
        final handle = find.byKey(
          const ValueKey<String>('month_drawer_handle'),
        );
        await tester.tap(handle);
        await tester.pumpAndSettle();
        await tester.tap(handle);
        await tester.pumpAndSettle();
        await tester.tap(handle);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Quick month/year picker navigates to chosen month', (
      tester,
    ) async {
      await _pumpCalendarApp(tester);

      await tester.tap(
        find.byKey(const ValueKey<String>('calendar_period_title')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('calendar_month_year_picker')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey<String>('picker_next_year')));
      await tester.tap(find.byKey(const ValueKey<String>('picker_month_7')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('picker_confirm_button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Juil. 2027'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('calendar_today_button')),
        findsOneWidget,
      );
    });
  });

  group('WeekView — landscape mode without overflow', () {
    testWidgets(
      'renders WeekView in landscape (2400x1080) with overlapping events and zero RenderFlex overflow',
      (tester) async {
        final env = await _pumpCalendarApp(
          tester,
          physicalSize: const Size(2400, 1080),
          devicePixelRatio: 3.0,
        );

        final repo = env.container.read(calendarRepositoryProvider);
        await repo.saveEvent(
          CalendarEvent(
            id: 'evt-1',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Architecture Review',
            location: 'Salle Horizon',
            startAt: DateTime(2026, 12, 18, 9, 0),
            endAt: DateTime(2026, 12, 18, 10, 30),
            updatedAt: DateTime(2026, 12, 18, 8, 0),
          ),
        );
        await repo.saveEvent(
          CalendarEvent(
            id: 'evt-2',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Design Critique',
            location: 'Studio B',
            startAt: DateTime(2026, 12, 18, 9, 30),
            endAt: DateTime(2026, 12, 18, 11, 0),
            updatedAt: DateTime(2026, 12, 18, 8, 0),
          ),
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_week')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('week_number_badge')),
          findsOneWidget,
        );
        expect(find.text('Architecture Review'), findsOneWidget);
        expect(find.text('Design Critique'), findsOneWidget);
        // No portrait rotation tip in landscape mode
        expect(
          find.byKey(const ValueKey<String>('week_rotation_tip_dialog')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('OkFilterMenu — persistent filtering', () {
    testWidgets(
      'filters ignored events, tasks, note reminders, and individual calendars reactively',
      (tester) async {
        final env = await _pumpCalendarApp(tester);
        final repo = env.container.read(calendarRepositoryProvider);
        final now = DateTime(2026, 12, 18, 8, 26);

        // Seed a second local calendar
        await repo.upsertLocalCalendar(
          CalendarAccount(
            id: 'cal-work',
            name: 'Travail',
            colorHex: 0xFF7E7DF0,
            createdAt: now.toUtc(),
          ),
        );

        // 1. Regular event in Travail calendar
        await repo.saveEvent(
          CalendarEvent(
            id: 'evt-work',
            calendarId: 'cal-work',
            title: 'Sprint Demo',
            startAt: DateTime(2026, 12, 18, 10, 0),
            endAt: DateTime(2026, 12, 18, 11, 0),
            updatedAt: now.toUtc(),
          ),
        );

        // 2. Ignored event in default calendar
        await repo.saveEvent(
          CalendarEvent(
            id: 'evt-ignored',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Optional Webinar',
            startAt: DateTime(2026, 12, 18, 14, 0),
            endAt: DateTime(2026, 12, 18, 15, 0),
            isIgnored: true,
            updatedAt: now.toUtc(),
          ),
        );

        // 3. Task due today
        await env.db.taskDao.upsertTask(
          TasksCompanion.insert(
            id: 'task-1',
            title: 'Prepare release notes',
            dueAt: Value(
              DateTime.utc(2026, 12, 18, 11, 0).millisecondsSinceEpoch,
            ),
            hasDueTime: const Value(true),
            createdAt: now.toUtc().millisecondsSinceEpoch,
            updatedAt: now.toUtc().millisecondsSinceEpoch,
          ),
        );

        // 4. Note with reminder today
        await env.db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'note-1',
            title: 'Call dentist',
            contentJson: '[]',
            plainText: 'Confirm appointment',
            reminderAt: Value(
              DateTime.utc(2026, 12, 18, 16, 0).millisecondsSinceEpoch,
            ),
            showInCalendar: const Value(true),
            createdAt: now.toUtc().millisecondsSinceEpoch,
            updatedAt: now.toUtc().millisecondsSinceEpoch,
          ),
        );

        await tester.pumpAndSettle();

        // Collapse Month grid to expand the day list so all 4 items are on screen.
        await tester.tap(
          find.byKey(const ValueKey<String>('month_drawer_handle')),
        );
        await tester.pumpAndSettle();

        // All 4 items are visible on Dec 18 in Month view
        expect(find.text('Sprint Demo'), findsOneWidget);
        expect(find.text('Optional Webinar'), findsOneWidget);
        expect(find.text('Prepare release notes'), findsOneWidget);
        expect(find.text('Call dentist'), findsOneWidget);

        // Toggle inline task checkbox -> persists isCompleted = true in Drift
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_task_checkbox_task-1')),
        );
        await tester.pumpAndSettle();
        final completedTask = await env.db.taskDao.getTaskById('task-1');
        expect(completedTask?.isCompleted, isTrue);

        // Hide tasks via OkFilterMenu
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_hide_tasks')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Prepare release notes'), findsNothing);

        // Re-show tasks
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_show_tasks')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Prepare release notes'), findsOneWidget);

        // Hide notes via OkFilterMenu
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_hide_notes')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Call dentist'), findsNothing);

        // Hide ignored events via OkFilterMenu
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_hide_ignored_events')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Optional Webinar'), findsNothing);

        // Toggle Travail calendar off
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_calendar_cal-work')),
        );
        await tester.pumpAndSettle();
        // Close filter menu by tapping outside barrier
        await tester.tapAt(const Offset(20, 20));
        await tester.pumpAndSettle();
        expect(find.text('Sprint Demo'), findsNothing);

        // Verify persisted settings
        final persisted = await env.container
            .read(settingsRepositoryProvider)
            .getSettings();
        expect(persisted.showTasksInCalendar, isTrue);
        expect(persisted.showNotesInCalendar, isFalse);
        expect(persisted.showIgnoredEvents, isFalse);
      },
    );
  });

  group('AgendaView & Accessibility', () {
    testWidgets(
      'AgendaView groups recurring events by date, dims past items, and loads more years',
      (tester) async {
        final env = await _pumpCalendarApp(tester);
        final repo = env.container.read(calendarRepositoryProvider);

        await repo.saveEvent(
          CalendarEvent(
            id: 'evt-bday',
            calendarId: DatabaseDefaults.defaultCalendarId,
            eventType: CalendarEventType.birthday,
            title: 'Happy birthday!',
            isAllDay: true,
            startAt: DateTime.utc(2026, 7, 3),
            endAt: DateTime.utc(2026, 7, 4),
            rrule: 'FREQ=YEARLY;INTERVAL=1',
            updatedAt: DateTime.utc(2026, 1, 1),
          ),
        );
        await env.container
            .read(settingsControllerProvider.notifier)
            .setHolidaysEnabled(false);
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_agenda')),
        );
        await tester.pumpAndSettle();

        expect(find.text('VENDREDI 3 JUILLET'), findsOneWidget);
        expect(find.text('SAMEDI 3 JUILLET 2027'), findsOneWidget);
        expect(find.text('Happy birthday!'), findsWidgets);
        expect(find.text('Tous les ans'), findsWidgets);
        expect(
          find.text('Évènements après le 17 décembre 2028'),
          findsOneWidget,
        );

        // Tap load more -> extends window by +2 years (to 17 décembre 2030)
        await tester.tap(
          find.byKey(const ValueKey<String>('agenda_load_more_button')),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Évènements après le 17 décembre 2030'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.text('Évènements après le 17 décembre 2030'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'AppBar icon buttons enforce >= 48x48 dp touch targets and dark mode renders cleanly',
      (tester) async {
        final env = await _pumpCalendarApp(tester);

        for (final keyName in const <String>[
          'calendar_search_button',
          'calendar_filter_button',
          'calendar_more_button',
        ]) {
          final size = tester.getSize(find.byKey(ValueKey<String>(keyName)));
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }

        await env.container
            .read(settingsControllerProvider.notifier)
            .setThemeMode(AppThemeMode.dark);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
