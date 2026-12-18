// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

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
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:path/path.dart' as p;

import '../calendar_fakes.dart';

const List<int> _kSamplePngBytes = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];

Future<
  ({
    AppDatabase db,
    FixedClock clock,
    ProviderContainer container,
    FakeLocalMediaStorage mediaStorage,
    Directory tempDir,
  })
>
_pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final tempDir = Directory.systemTemp.createTempSync('ok_agenda_detail_ui_');
  addTearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  final clock = FixedClock(DateTime(2026, 12, 18, 8, 26));
  final db = AppDatabase.memory(seedDefaultTaskLists: false, clock: clock);
  addTearDown(db.close);

  final mediaStorage = FakeLocalMediaStorage(tempDir);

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
        localMediaStorageProvider.overrideWithValue(mediaStorage),
        imagePickerGatewayProvider.overrideWithValue(FakeImagePickerGateway()),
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
    container: container,
    mediaStorage: mediaStorage,
    tempDir: tempDir,
  );
}

void main() {
  group('EventDetailScreen — display, zoom, linked notes & actions', () {
    testWidgets(
      'displays full event metadata, opens zoomable image viewer, shows linked notes, duplicates & toggles ignore',
      (tester) async {
        final env = await _pumpApp(tester);
        final srcFile = File(p.join(env.tempDir.path, 'pic.png'))
          ..writeAsBytesSync(_kSamplePngBytes);
        final storedImg = await env.mediaStorage.copyImageToStorage(
          srcFile.path,
        );

        final repo = env.container.read(calendarRepositoryProvider);
        await repo.saveEvent(
          CalendarEvent(
            id: 'evt-rich-1',
            calendarId: DatabaseDefaults.defaultCalendarId,
            eventType: CalendarEventType.importantDay,
            emoji: '🚀',
            title: 'Conférence Flutter',
            location: 'Palais des Congrès',
            description: 'Présentation Clean Architecture',
            startAt: DateTime.utc(2026, 12, 18, 10, 0),
            endAt: DateTime.utc(2026, 12, 18, 12, 0),
            timezoneId: 'Europe/Paris',
            priority: EventPriority.high,
            imagePath: storedImg,
            attendees: const <EventAttendee>[
              EventAttendee(name: 'Claire', email: 'claire@example.com'),
            ],
            reminders: const <EventReminder>[
              EventReminder(
                id: 'rem-1',
                eventId: 'evt-rich-1',
                minutesBefore: 15,
                notificationId: 101,
              ),
            ],
            updatedAt: env.clock.now().toUtc(),
          ),
        );

        // Insert a linked note in NoteDao.
        final nowMs = env.clock.now().toUtc().millisecondsSinceEpoch;
        await env.db.noteDao.upsertNote(
          NotesCompanion(
            id: const Value('note-linked-1'),
            title: const Value('Compte-rendu Keynote'),
            contentJson: const Value('[]'),
            plainText: const Value('Points clés retenus'),
            linkedEventId: const Value('evt-rich-1'),
            createdAt: Value(nowMs),
            updatedAt: Value(nowMs),
          ),
        );
        await tester.pumpAndSettle();

        // Tap the event in Month view to open EventDetailScreen.
        await tester.tap(find.text('🚀 Conférence Flutter'));
        await tester.pumpAndSettle();

        // Verify metadata sections.
        expect(find.text('🚀 Conférence Flutter'), findsOneWidget);
        expect(find.text('Jours importants'), findsOneWidget);
        expect(find.text('Mon agenda'), findsOneWidget);
        expect(find.text('Palais des Congrès'), findsOneWidget);
        expect(find.text('Haute'), findsOneWidget);
        expect(find.text('15 minutes avant'), findsOneWidget);
        expect(find.text('Claire'), findsOneWidget);
        expect(find.text('Présentation Clean Architecture'), findsOneWidget);

        final detailScroll = find
            .descendant(
              of: find.byKey(const ValueKey<String>('event_detail_scroll')),
              matching: find.byType(Scrollable),
            )
            .first;

        // Tap attached image -> opens InteractiveViewer zoom dialog.
        final imageFinder = find.byKey(
          const ValueKey<String>('event_detail_image'),
        );
        await tester.scrollUntilVisible(
          imageFinder,
          200,
          scrollable: detailScroll,
        );
        await tester.ensureVisible(imageFinder);
        await tester.pumpAndSettle();
        await tester.tap(imageFinder);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('event_detail_image_zoom_viewer')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('event_detail_image_zoom_close')),
        );
        await tester.pumpAndSettle();

        // Verify linked notes section.
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('event_detail_linked_notes_card')),
          200,
          scrollable: detailScroll,
        );
        expect(find.text('Notes liées'), findsOneWidget);
        expect(find.text('Compte-rendu Keynote'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('event_detail_add_note_button')),
          findsOneWidget,
        );

        // Toggle Ignore -> badge appears at top of Hero card & DB updates.
        await tester.tap(
          find.byKey(const ValueKey<String>('event_detail_ignore_button')),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('event_detail_ignored_badge')),
          -300,
          scrollable: detailScroll,
        );
        expect(
          find.byKey(const ValueKey<String>('event_detail_ignored_badge')),
          findsOneWidget,
        );
        expect((await repo.getEventById('evt-rich-1'))!.isIgnored, isTrue);

        // Toggle Unignore -> badge disappears.
        await tester.tap(
          find.byKey(const ValueKey<String>('event_detail_ignore_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('event_detail_ignored_badge')),
          findsNothing,
        );

        // Duplicate -> creates a second event in Drift.
        await tester.tap(
          find.byKey(const ValueKey<String>('event_detail_duplicate_button')),
        );
        await tester.pumpAndSettle();
        final allRows = await env.db.calendarDao.getEventsForCalendar(
          DatabaseDefaults.defaultCalendarId,
        );
        expect(allRows.length, 2);
      },
    );

    testWidgets('deletes a non-recurring event after confirmation dialog', (
      tester,
    ) async {
      final env = await _pumpApp(tester);
      final repo = env.container.read(calendarRepositoryProvider);
      await repo.saveEvent(
        CalendarEvent(
          id: 'evt-del-1',
          calendarId: DatabaseDefaults.defaultCalendarId,
          title: 'Rendez-vous dentiste',
          startAt: DateTime.utc(2026, 12, 18, 11, 0),
          endAt: DateTime.utc(2026, 12, 18, 12, 0),
          timezoneId: 'Europe/Paris',
          updatedAt: env.clock.now().toUtc(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rendez-vous dentiste'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('event_detail_delete_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('event_delete_confirm_button')),
      );
      await tester.pumpAndSettle();

      expect(await repo.getEventById('evt-del-1'), isNull);
      expect(find.text('Rendez-vous dentiste'), findsNothing);
    });

    testWidgets(
      'deleting a recurring event shows 3-choice dialog and supports excluding a single occurrence',
      (tester) async {
        final env = await _pumpApp(tester);
        final repo = env.container.read(calendarRepositoryProvider);
        await repo.saveEvent(
          CalendarEvent(
            id: 'evt-rec-del',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Sport matinal',
            startAt: DateTime.utc(2026, 12, 16, 7, 0),
            endAt: DateTime.utc(2026, 12, 16, 8, 0),
            timezoneId: 'UTC',
            rrule: 'FREQ=DAILY',
            updatedAt: env.clock.now().toUtc(),
          ),
        );
        await tester.pumpAndSettle();

        // Tap the 2026-12-18 occurrence in Month view.
        await tester.tap(find.text('Sport matinal'));
        await tester.pumpAndSettle();

        // Tap Delete -> 3-choice dialog appears.
        await tester.tap(
          find.byKey(const ValueKey<String>('event_detail_delete_button')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('delete_scope_this_only')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('delete_scope_this_and_following')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('delete_scope_all')),
          findsOneWidget,
        );

        // Choose "Cette occurrence uniquement" -> adds 2026-12-18 to exdates.
        await tester.tap(
          find.byKey(const ValueKey<String>('delete_scope_this_only')),
        );
        await tester.pumpAndSettle();

        final remainingSeries = await repo.getEventById('evt-rec-del');
        expect(remainingSeries, isNotNull);
        expect(remainingSeries!.exdates, contains('2026-12-18'));
        expect(find.text('Sport matinal'), findsNothing);
      },
    );
  });
}
