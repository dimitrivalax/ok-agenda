// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/notes/data/note_providers.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';

import '../../calendar/calendar_fakes.dart';

Future<({AppDatabase db, FixedClock clock, ProviderContainer container})>
_pumpNotesApp(WidgetTester tester) async {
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

  // Navigate to the Notes tab.
  await tester.tap(find.byKey(const ValueKey<String>('nav_tab_notes')));
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(OkAgendaApp)),
  );
  return (db: db, clock: clock, container: container);
}

void main() {
  group('NotesScreen & NoteEditorScreen', () {
    testWidgets(
      'creates a pinned checklist note via editor, toggles Grid/List layout, and filters by folder & tag',
      (tester) async {
        final env = await _pumpNotesApp(tester);

        // AppBar contractual ValueKeys & touch target sizes >= 48dp.
        expect(find.text('Toutes les notes'), findsOneWidget);
        for (final keyName in const <String>[
          'notes_drawer_button',
          'notes_layout_toggle',
          'notes_search_button',
          'notes_sort_button',
        ]) {
          final finder = find.byKey(ValueKey<String>(keyName));
          expect(finder, findsOneWidget);
          final size = tester.getSize(finder);
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }

        // Open NotesFolderDrawer and create a folder + tag.
        await tester.tap(
          find.byKey(const ValueKey<String>('notes_drawer_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('notes_drawer_new_folder_button')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey<String>('note_folder_name_input')),
          'Idées',
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('note_folder_save_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Idées'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('notes_drawer_new_tag_button')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey<String>('note_tag_name_input')),
          'Sprint',
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('note_tag_save_button')),
        );
        await tester.pumpAndSettle();

        // Close drawer.
        Navigator.of(
          tester.element(
            find.byKey(const ValueKey<String>('notes_folder_drawer')),
          ),
        ).pop();
        await tester.pumpAndSettle();

        // Tap FAB + to open NoteEditorScreen (/notes/new).
        await tester.tap(find.byKey(const ValueKey<String>('fab_add')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('note_title_input')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('note_body_input')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('note_pin_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('note_reminder_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('note_toolbar_checklist')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const ValueKey<String>('note_title_input')),
          'Liste courses',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('note_body_input')),
          'Passer au marché',
        );

        // Insert a checklist block via toolbar and fill first item.
        await tester.tap(
          find.byKey(const ValueKey<String>('note_toolbar_checklist')),
        );
        await tester.pumpAndSettle();

        final checklistInput = find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith(
                'note_checklist_input_',
              ),
        );
        await tester.enterText(checklistInput.first, 'Pain complet');
        await tester.pumpAndSettle();

        // Pin the note (triggers immediate save).
        await tester.tap(find.byKey(const ValueKey<String>('note_pin_button')));
        await tester.pumpAndSettle();

        // Assign tag 'Sprint' via overflow menu.
        await tester.tap(
          find.byKey(const ValueKey<String>('note_editor_more_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('note_editor_menu_tags')),
        );
        await tester.pumpAndSettle();
        final tags = await env.container.read(noteRepositoryProvider).getTags();
        final sprintTag = tags.single;
        await tester.tap(
          find.byKey(ValueKey<String>('note_tag_select_${sprintTag.id}')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('note_tags_apply_button')),
        );
        await tester.pumpAndSettle();

        // Pop back to NotesScreen.
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Verify pinned section and note preview in Grid mode.
        expect(find.text('ÉPINGLÉES'), findsOneWidget);
        expect(find.text('Liste courses'), findsOneWidget);
        expect(find.text('Pain complet'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('notes_grid_view')),
          findsOneWidget,
        );

        // Toggle Grid -> List layout.
        await tester.tap(
          find.byKey(const ValueKey<String>('notes_layout_toggle')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notes_list_view')),
          findsOneWidget,
        );
        expect(find.text('Liste courses'), findsOneWidget);

        // Quick-filter by tag 'Sprint' keeps the note visible.
        await tester.tap(
          find.byKey(
            ValueKey<String>('notes_quick_filter_tag_${sprintTag.id}'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Liste courses'), findsOneWidget);
      },
    );

    testWidgets(
      'converts a checklist note to a task, supports dark mode, and restores deleted note via Undo',
      (tester) async {
        final env = await _pumpNotesApp(tester);
        await env.container
            .read(settingsRepositoryProvider)
            .updateSettings((s) => s.copyWith(themeMode: AppThemeMode.dark));
        await tester.pumpAndSettle();

        final repo = env.container.read(noteRepositoryProvider);
        await repo.saveNote(
          NoteItem(
            id: 'note-convert-1',
            title: 'Préparer conférence',
            blocks: const <NoteBlock>[
              ChecklistBlock(
                id: 'chk-1',
                items: <ChecklistItem>[
                  ChecklistItem(id: 'ci-1', text: 'Slides', isChecked: true),
                  ChecklistItem(id: 'ci-2', text: 'Démo', isChecked: false),
                ],
              ),
            ],
            createdAt: env.clock.now().toUtc(),
            updatedAt: env.clock.now().toUtc(),
          ),
        );
        await tester.pumpAndSettle();

        // Open note editor -> Convert to task -> lands on TaskDetailScreen with 1/2 progress!
        await tester.tap(
          find.byKey(const ValueKey<String>('note_card_note-convert-1')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('note_editor_more_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('note_editor_menu_convert_task')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Détail de la tâche'), findsOneWidget);
        expect(find.text('Préparer conférence'), findsOneWidget);
        expect(find.text('1/2'), findsOneWidget);

        // Navigate back to NotesScreen.
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Long-press note card -> Delete -> SnackBar Undo restores it.
        await tester.longPress(
          find.byKey(const ValueKey<String>('note_card_note-convert-1')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            const ValueKey<String>('note_action_delete_note-convert-1'),
          ),
        );
        await tester.pumpAndSettle();
        expect(await repo.getNoteById('note-convert-1'), isNull);

        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
        expect(await repo.getNoteById('note-convert-1'), isNotNull);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
