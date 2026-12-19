// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-07: Quick-add a task dated today via bottom sheet, open detail to add 2 subtasks,
/// check off task & verify state, swipe left to postpone/delete with Undo.
void registerTasksQuickAddAndSwipeTests() {
  testWidgets(
    'E2E-07: quick-adds today task, adds 2 subtasks, toggles completion, and swipes left with Undo',
    (tester) async {
      final env = await launchOkAgenda(tester);

      // Navigate to À faire tab.
      await tapKey(tester, 'nav_tab_tasks');

      // Open quick-add bottom sheet and create a task due today.
      await tapKey(tester, 'fab_add');
      const taskTitle = 'Préparer la démo E2E';
      await enterTextByKey(tester, 'task_quick_add_input', taskTitle);

      // Set due date = Today.
      await tapKey(tester, 'task_quick_add_due_button');
      await tapKey(tester, 'quick_due_today');
      await tapKey(tester, 'quick_due_confirm_button');

      // Submit quick add.
      await tapKey(tester, 'task_quick_add_submit');
      expect(find.text(taskTitle), findsOneWidget);

      final savedTasks = await env.database.select(env.database.tasks).get();
      expect(savedTasks.length, 1);
      final taskId = savedTasks.single.id;

      // Open task detail to add 2 subtasks.
      await tapKey(tester, 'task_card_$taskId');
      expect(byKey('task_detail_title_input'), findsOneWidget);

      final detailScrollable = find
          .descendant(
            of: byKey('task_detail_scroll'),
            matching: find.byType(Scrollable),
          )
          .first;

      await scrollUntilVisibleSafe(
        tester,
        byKey('task_detail_add_subtask_input'),
        scrollable: detailScrollable,
      );
      await enterTextByKey(
        tester,
        'task_detail_add_subtask_input',
        'Vérifier les captures',
      );
      await tapKey(tester, 'task_detail_add_subtask_button');

      await enterTextByKey(
        tester,
        'task_detail_add_subtask_input',
        'Lancer la suite E2E',
      );
      await tapKey(tester, 'task_detail_add_subtask_button');

      expect(find.text('Vérifier les captures'), findsOneWidget);
      expect(find.text('Lancer la suite E2E'), findsOneWidget);

      // Return to Tasks list (subtasks are persisted immediately).
      await navigateBack(tester);
      expect(find.text(taskTitle), findsOneWidget);
      expect(find.textContaining('0/2'), findsOneWidget);

      // Check task off -> SnackBar with Undo appears; undo to restore active state.
      await tapKey(tester, 'task_checkbox_$taskId');
      expect(find.text('Terminées (1)'), findsOneWidget);
      expect(find.text('Annuler'), findsOneWidget);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text(taskTitle), findsOneWidget);

      // Swipe left to reveal quick actions, delete, then restore via Undo.
      await tester.drag(byKey('task_card_$taskId'), const Offset(-320, 0));
      await tester.pumpAndSettle();

      expect(byKey('task_swipe_postpone_$taskId'), findsOneWidget);
      expect(byKey('task_swipe_delete_$taskId'), findsOneWidget);

      await tapKey(tester, 'task_swipe_delete_$taskId');
      expect(find.text(taskTitle), findsNothing);
      expect(find.text('Annuler'), findsOneWidget);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text(taskTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerTasksQuickAddAndSwipeTests();
}
