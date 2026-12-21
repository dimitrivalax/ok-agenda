// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/permissions/permission_providers.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart'
    show FakePermissionGateway;
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/notes/data/note_providers.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';

import '../../calendar/calendar_fakes.dart';

Future<
  ({
    AppDatabase db,
    FixedClock clock,
    FakeNotificationPlatformAdapter notificationAdapter,
    ProviderContainer container,
  })
>
_pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  // Friday Dec 18, 2026 at 09:00 local.
  final clock = FixedClock(DateTime(2026, 12, 18, 9, 0));
  final db = AppDatabase.memory(seedDefaultTaskLists: true, clock: clock);
  final notificationAdapter = FakeNotificationPlatformAdapter();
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
          notificationAdapter,
        ),
        deviceTimezoneProviderProvider.overrideWithValue(
          FixedDeviceTimezoneProvider('Europe/Paris'),
        ),
        permissionGatewayProvider.overrideWithValue(FakePermissionGateway()),
      ],
      child: const OkAgendaApp(),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(OkAgendaApp)),
  );
  return (
    db: db,
    clock: clock,
    notificationAdapter: notificationAdapter,
    container: container,
  );
}

void main() {
  group('Lot 8 — Note reminders in Calendar, notifications & event links', () {
    testWidgets(
      'adds a note reminder (show_in_calendar ON by default), schedules notification, shows & hides it in Calendar, taps to open editor, and deletes reminder',
      (tester) async {
        final env = await _pumpApp(tester);

        // Navigate to Notes tab and create a note.
        await tester.tap(find.byKey(const ValueKey<String>('nav_tab_notes')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('fab_add')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('note_title_input')),
          'Appeler assurance',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('note_body_input')),
          'Numéro de dossier 8821',
        );
        await tester.pumpAndSettle();

        // Open NoteReminderSheet via note_reminder_button.
        await tester.tap(
          find.byKey(const ValueKey<String>('note_reminder_button')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('note_reminder_sheet')),
          findsOneWidget,
        );

        // Switch 'Afficher dans le calendrier' must be enabled by default.
        final showSwitch = tester.widget<SwitchListTile>(
          find.byKey(const ValueKey<String>('note_show_in_calendar_switch')),
        );
        expect(showSwitch.value, isTrue);

        // Tap shortcut "Dans 1 heure" (10:00 today) and save.
        await tester.tap(
          find.byKey(const ValueKey<String>('note_reminder_shortcut_1h')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('note_reminder_save_button')),
        );
        await tester.pumpAndSettle();

        // Metadata chip appears showing reminder + calendar visibility.
        expect(
          find.byKey(const ValueKey<String>('note_meta_reminder_chip')),
          findsOneWidget,
        );

        // Local notification was scheduled on ok_agenda_notes channel.
        final noteNotifs = env.notificationAdapter.scheduled.values
            .where((n) => n.channel == NotificationChannelType.notes)
            .toList();
        expect(noteNotifs, hasLength(1));
        expect(noteNotifs.single.channel.channelId, 'ok_agenda_notes');
        expect(noteNotifs.single.title, 'Appeler assurance');
        expect(noteNotifs.single.payload.type, NotificationTargetType.note);
        final savedNoteId = noteNotifs.single.payload.id;
        expect(noteNotifs.single.payload.toRoutePath(), '/notes/$savedNoteId');

        // Go back to NotesScreen, then switch to Calendar tab (Month view).
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('nav_tab_calendar')),
        );
        await tester.pumpAndSettle();

        // Note appears in Month view's selected-day list (Dec 18).
        final monthNoteFinder = find.byKey(
          ValueKey<String>('calendar_note_item_$savedNoteId'),
        );
        expect(monthNoteFinder, findsOneWidget);
        expect(find.text('Appeler assurance'), findsOneWidget);

        // Switch to Day view -> note appears as timed block at 10:00.
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_day')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(ValueKey<String>('calendar_note_day_$savedNoteId')),
          findsOneWidget,
        );

        // Switch to Agenda view -> note appears chronologically.
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_agenda')),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          monthNoteFinder,
          200,
          scrollable: find.descendant(
            of: find.byKey(const ValueKey<String>('calendar_agenda_list')),
            matching: find.byType(Scrollable),
          ),
        );
        expect(monthNoteFinder, findsOneWidget);

        // Open OkFilterMenu -> hide notes -> note disappears from Calendar!
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_hide_notes')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Appeler assurance'), findsNothing);

        // Re-show notes via OkFilterMenu -> note reappears!
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_show_notes')),
        );
        await tester.pumpAndSettle();
        expect(monthNoteFinder, findsOneWidget);

        // Switch back to Month view and tap the note card to open NoteEditorScreen directly!
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_month')),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(monthNoteFinder);
        await tester.pumpAndSettle();
        await tester.tap(monthNoteFinder);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('note_title_input')),
          findsOneWidget,
        );
        expect(find.text('Appeler assurance'), findsOneWidget);

        // Open NoteReminderSheet and delete the reminder -> notification canceled & removed from Calendar.
        await tester.tap(
          find.byKey(const ValueKey<String>('note_reminder_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('note_reminder_delete_button')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('note_meta_reminder_chip')),
          findsNothing,
        );
        expect(
          env.notificationAdapter.scheduled.values.where(
            (n) => n.channel == NotificationChannelType.notes,
          ),
          isEmpty,
        );

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text('Appeler assurance'), findsNothing);
      },
    );

    testWidgets(
      'links a note to an event or date, displays linked notes in EventDetailScreen, and routes notification taps to /notes/:id',
      (tester) async {
        final env = await _pumpApp(tester);

        // Seed a calendar event on Dec 18, 2026.
        final calendarRepo = env.container.read(calendarRepositoryProvider);
        await calendarRepo.saveEvent(
          CalendarEvent(
            id: 'evt-meeting-1',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Atelier Produit',
            emoji: '💡',
            startAt: DateTime(2026, 12, 18, 14, 0).toUtc(),
            endAt: DateTime(2026, 12, 18, 15, 0).toUtc(),
            timezoneId: 'Europe/Paris',
            updatedAt: env.clock.now().toUtc(),
          ),
        );

        // Seed a note to link.
        final noteRepo = env.container.read(noteRepositoryProvider);
        await noteRepo.saveNote(
          NoteItem(
            id: 'note-cr-1',
            title: 'Compte-rendu atelier',
            createdAt: env.clock.now().toUtc(),
            updatedAt: env.clock.now().toUtc(),
          ),
        );
        await tester.pumpAndSettle();

        // Simulate tapping a local notification for note-cr-1 -> navigates directly to /notes/note-cr-1!
        env.notificationAdapter.simulateTap(
          const NotificationPayload(
            type: NotificationTargetType.note,
            id: 'note-cr-1',
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('note_title_input')),
          findsOneWidget,
        );
        expect(find.text('Compte-rendu atelier'), findsOneWidget);

        // Open overflow menu -> Link to an event or date -> pick 'Atelier Produit'.
        await tester.tap(
          find.byKey(const ValueKey<String>('note_editor_more_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('note_editor_menu_link_calendar')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('note_calendar_link_sheet')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(
            const ValueKey<String>('note_link_event_option_evt-meeting-1'),
          ),
        );
        await tester.pumpAndSettle();

        // Metadata chip displays the linked event title and opens EventDetailScreen on tap.
        final linkedChip = find.byKey(
          const ValueKey<String>('note_meta_linked_chip'),
        );
        expect(linkedChip, findsOneWidget);
        expect(find.text('💡 Atelier Produit'), findsOneWidget);

        await tester.tap(linkedChip);
        await tester.pumpAndSettle();

        // EventDetailScreen displays 'Compte-rendu atelier' in Linked Notes card.
        expect(
          find.byKey(const ValueKey<String>('event_detail_linked_notes_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const ValueKey<String>('event_detail_linked_note_note-cr-1'),
          ),
          findsOneWidget,
        );

        // Tap 'Ajouter une note liée' from EventDetailScreen to create a second linked note.
        final addLinkedButton = find.byKey(
          const ValueKey<String>('event_detail_add_note_button'),
        );
        await tester.scrollUntilVisible(
          addLinkedButton,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(addLinkedButton);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('note_title_input')),
          'Actions post-atelier',
        );
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Both linked notes now appear in EventDetailScreen!
        expect(find.text('Compte-rendu atelier'), findsOneWidget);
        expect(find.text('Actions post-atelier'), findsOneWidget);

        // Now link a note to a date (Dec 18) without a reminder and verify all-day display in Calendar.
        await noteRepo.saveNote(
          NoteItem(
            id: 'note-date-only',
            title: 'Mémo du jour',
            linkedDate: DateTime.utc(2026, 12, 18),
            showInCalendar: true,
            createdAt: env.clock.now().toUtc(),
            updatedAt: env.clock.now().toUtc(),
          ),
        );

        // Navigate back to Calendar Month view.
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey<String>('calendar_note_item_note-date-only'),
          ),
          findsOneWidget,
        );
        expect(find.text('Mémo du jour'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
