// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-09: Create a note with title, interactive checklist, folder & tag assignment,
/// pin it, and verify it in the Pinned section in both list and grid modes.
void registerNotesRichEditorTests() {
  testWidgets(
    'E2E-09: creates a rich checklist note with folder, tag, and pin verified in list & grid views',
    (tester) async {
      final env = await launchOkAgenda(tester);

      // Switch to Notes tab and create a folder via the folder drawer.
      await tapKey(tester, 'nav_tab_notes');
      await tapKey(tester, 'notes_drawer_button');
      await tapKey(tester, 'notes_drawer_new_folder_button');
      await enterTextByKey(tester, 'note_folder_name_input', 'Projets');
      await tapKey(tester, 'note_folder_save_button');

      // Close drawer cleanly.
      await closeDrawer(tester);

      final folders = await env.database.select(env.database.noteFolders).get();
      expect(folders.length, 1);
      final folderId = folders.single.id;

      // Create a new note via FAB.
      await tapKey(tester, 'fab_add');
      const noteTitle = 'Checklist Déploiement';
      await enterTextByKey(tester, 'note_title_input', noteTitle);

      // Convert active block into an interactive checklist via toolbar.
      await tapKey(tester, 'note_toolbar_checklist');
      await enterTextByKey(tester, 'note_body_input', 'Signer le binaire');

      // Check the checklist item checkbox.
      final checklistCheckboxes = find.byIcon(
        Icons.check_box_outline_blank_rounded,
      );
      expect(checklistCheckboxes, findsWidgets);
      await tester.tap(checklistCheckboxes.first);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_box_rounded), findsWidgets);

      // Assign folder from editor overflow menu.
      await tapKey(tester, 'note_editor_more_button');
      await tapKey(tester, 'note_editor_menu_folder');
      await tapKey(tester, 'note_folder_option_$folderId');
      expect(byKey('note_meta_folder_chip'), findsOneWidget);

      // Create and assign a tag from editor overflow menu.
      await tapKey(tester, 'note_editor_more_button');
      await tapKey(tester, 'note_editor_menu_tags');
      await tapKey(tester, 'note_tags_sheet_new_tag');
      await enterTextByKey(tester, 'note_tag_name_input', 'Release');
      await tapKey(tester, 'note_tag_save_button');
      await tapKey(tester, 'note_tags_apply_button');
      expect(find.textContaining('Release'), findsWidgets);

      // Pin the note.
      await tapKey(tester, 'note_pin_button');

      // Wait for debounce auto-save & navigate back to Notes list.
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      await navigateBack(tester);

      // Verify note appears under Pinned section in default grid mode.
      expect(byKey('notes_grid_view'), findsOneWidget);
      expect(find.text('ÉPINGLÉES'), findsOneWidget);
      expect(find.text(noteTitle), findsOneWidget);

      // Toggle to List mode and verify note remains under Pinned section.
      await tapKey(tester, 'notes_layout_toggle');
      expect(byKey('notes_list_view'), findsOneWidget);
      expect(find.text('ÉPINGLÉES'), findsOneWidget);
      expect(find.text(noteTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerNotesRichEditorTests();
}
