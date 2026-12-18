// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/router/app_router.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/notes/data/note_providers.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/tasks/data/task_providers.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

import '../../calendar/calendar_fakes.dart';

Future<({AppDatabase db, ProviderContainer container})> _pumpSearchApp(
  WidgetTester tester, {
  String route = '/search?tab=events',
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final clock = FixedClock(DateTime(2026, 12, 18, 9, 0));
  final db = AppDatabase.memory(seedDefaultTaskLists: true, clock: clock);
  addTearDown(db.close);

  await tester.pumpWidget(
    ProviderScope(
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
      ],
      child: const OkAgendaApp(),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(OkAgendaApp)),
  );

  // Seed one event, one task, and one note sharing the keyword "Réunion".
  await container
      .read(calendarRepositoryProvider)
      .saveEvent(
        CalendarEvent(
          id: 'ev-search-1',
          calendarId: DatabaseDefaults.defaultCalendarId,
          title: 'Réunion Équipe',
          location: 'Paris',
          startAt: DateTime(2026, 12, 19, 10, 0).toUtc(),
          endAt: DateTime(2026, 12, 19, 11, 0).toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );
  await container
      .read(taskRepositoryProvider)
      .saveTask(
        TaskItem(
          id: 'task-search-1',
          title: 'Préparer réunion client',
          dueAt: DateTime.utc(2026, 12, 19),
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );
  await container
      .read(noteRepositoryProvider)
      .saveNote(
        NoteItem(
          id: 'note-search-1',
          title: 'Notes de réunion',
          blocks: <NoteBlock>[
            ParagraphBlock.plain(id: 'p-1', text: 'Points clés à aborder'),
          ],
          plainText: 'Points clés à aborder',
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );

  unawaited(container.read(appRouterProvider).push(route));
  await tester.pumpAndSettle();

  return (db: db, container: container);
}

void main() {
  group('SearchScreen (/search)', () {
    testWidgets(
      'debounces query, shows counts across all 3 tabs, records recent searches, and navigates to results',
      (tester) async {
        await _pumpSearchApp(tester);

        expect(
          find.byKey(const ValueKey<String>('search_input')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('search_tab_events')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('search_tab_tasks')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('search_tab_notes')),
          findsOneWidget,
        );

        // Type accent-free query matching accented items across all 3 tabs.
        await tester.enterText(
          find.byKey(const ValueKey<String>('search_input')),
          'reunion',
        );
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pumpAndSettle();

        // Tab counts are displayed once search completes.
        expect(find.text('Événements (1)'), findsOneWidget);
        expect(find.text('À faire (1)'), findsOneWidget);
        expect(find.text('Notes (1)'), findsOneWidget);

        // Events hit is visible.
        expect(
          find.byKey(const ValueKey<String>('search_event_hit_ev-search-1')),
          findsOneWidget,
        );

        // Switch to Tasks tab and verify task result.
        await tester.tap(
          find.byKey(const ValueKey<String>('search_tab_tasks')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('search_task_hit_task-search-1')),
          findsOneWidget,
        );

        // Switch to Notes tab and tap result to navigate to NoteEditorScreen.
        await tester.tap(
          find.byKey(const ValueKey<String>('search_tab_notes')),
        );
        await tester.pumpAndSettle();
        final noteHit = find.byKey(
          const ValueKey<String>('search_note_hit_note-search-1'),
        );
        expect(noteHit, findsOneWidget);

        await tester.tap(noteHit);
        await tester.pumpAndSettle();

        // Editor opened with note title input.
        expect(
          find.byKey(const ValueKey<String>('note_title_input')),
          findsOneWidget,
        );

        // Navigate back to Search and verify "reunion" was recorded as recent.
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('search_clear_button')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('search_recent_0')),
          findsOneWidget,
        );
        expect(find.text('reunion'), findsOneWidget);

        // Clear recent searches.
        await tester.tap(
          find.byKey(const ValueKey<String>('search_clear_recent_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('search_recent_0')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'shows empty state when query matches nothing and respects initial tab',
      (tester) async {
        await _pumpSearchApp(tester, route: '/search?tab=notes');

        await tester.enterText(
          find.byKey(const ValueKey<String>('search_input')),
          'introuvablexyz',
        );
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pumpAndSettle();

        expect(
          find.text('Aucun résultat pour « introuvablexyz »'),
          findsOneWidget,
        );
      },
    );
  });
}
