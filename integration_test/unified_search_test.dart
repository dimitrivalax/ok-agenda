// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-11: Unified search across Events, Tasks, and Notes for a common keyword,
/// opening one result of each type.
void registerUnifiedSearchTests() {
  testWidgets(
    'E2E-11: searches a common keyword across Events, Tasks, and Notes and opens each result',
    (tester) async {
      await launchOkAgenda(tester);

      const keyword = 'Horizon';

      // 1. Create an Event containing keyword.
      await tapKey(tester, 'fab_add');
      await enterTextByKey(tester, 'event_title_input', 'Réunion $keyword');
      await tapKey(tester, 'event_save_button');

      // 2. Create a Task containing keyword.
      await tapKey(tester, 'nav_tab_tasks');
      await tapKey(tester, 'fab_add');
      await enterTextByKey(tester, 'task_quick_add_input', 'Tâche $keyword');
      await tapKey(tester, 'task_quick_add_submit');

      // 3. Create a Note containing keyword.
      await tapKey(tester, 'nav_tab_notes');
      await tapKey(tester, 'fab_add');
      await enterTextByKey(tester, 'note_title_input', 'Note $keyword');
      await enterTextByKey(tester, 'note_body_input', 'Plan stratégique');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      await navigateBack(tester);

      // 4. Open unified Search from Calendar AppBar.
      await tapKey(tester, 'nav_tab_calendar');
      await tapKey(tester, 'calendar_search_button');
      expect(byKey('search_input'), findsOneWidget);

      await enterTextByKey(tester, 'search_input', keyword);
      // Allow search debounce to settle.
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      // Open Event hit -> navigates to EventDetailScreen.
      await tapKey(tester, 'search_tab_events');
      expect(find.textContaining('Réunion $keyword'), findsWidgets);
      await tester.tap(find.textContaining('Réunion $keyword').first);
      await tester.pumpAndSettle();
      expect(byKey('event_detail_edit_button'), findsOneWidget);
      await navigateBack(tester);

      // Open Task hit -> navigates to TaskDetailScreen.
      await tapKey(tester, 'search_tab_tasks');
      expect(find.textContaining('Tâche $keyword'), findsWidgets);
      await tester.tap(find.textContaining('Tâche $keyword').first);
      await tester.pumpAndSettle();
      expect(byKey('task_detail_title_input'), findsOneWidget);
      await navigateBack(tester);

      // Open Note hit -> navigates to NoteEditorScreen.
      await tapKey(tester, 'search_tab_notes');
      expect(find.textContaining('Note $keyword'), findsWidgets);
      await tester.tap(find.textContaining('Note $keyword').first);
      await tester.pumpAndSettle();
      expect(byKey('note_title_input'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerUnifiedSearchTests();
}
