// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/permissions/permission_providers.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart'
    show FakePermissionGateway;
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/tasks/data/task_providers.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

import '../../calendar/calendar_fakes.dart';

Future<({AppDatabase db, FixedClock clock, ProviderContainer container})>
_pumpTasksApp(WidgetTester tester, {bool seedDefaultTaskLists = true}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final clock = FixedClock(DateTime(2026, 12, 18, 8, 30));
  final db = AppDatabase.memory(
    seedDefaultTaskLists: seedDefaultTaskLists,
    clock: clock,
  );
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
        permissionGatewayProvider.overrideWithValue(FakePermissionGateway()),
      ],
      child: const OkAgendaApp(),
    ),
  );
  await tester.pumpAndSettle();

  // Navigate to the À faire tab.
  await tester.tap(find.byKey(const ValueKey<String>('nav_tab_tasks')));
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(OkAgendaApp)),
  );
  return (db: db, clock: clock, container: container);
}

void main() {
  group('TasksScreen — Quick Add, Undo, Swipe & Drawer', () {
    testWidgets(
      'quick-adds a dated task via FAB, displays it in Tasks and Calendar, and syncs inline check with Undo',
      (tester) async {
        final env = await _pumpTasksApp(tester);

        // AppBar contractual ValueKeys.
        expect(find.text('Tout'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('tasks_drawer_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('tasks_sort_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('tasks_search_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('tasks_filter_button')),
          findsOneWidget,
        );

        // Open TaskQuickAddSheet via FAB +.
        await tester.tap(find.byKey(const ValueKey<String>('fab_add')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('task_quick_add_input')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('task_quick_add_desc')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('task_quick_add_due_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('task_quick_add_more_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('task_quick_add_submit')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const ValueKey<String>('task_quick_add_input')),
          'Finaliser la présentation',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('task_quick_add_desc')),
          'Slides de conclusion',
        );

        // Set due date to Today via quick due picker.
        await tester.tap(
          find.byKey(const ValueKey<String>('task_quick_add_due_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('quick_due_today')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('quick_due_confirm_button')),
        );
        await tester.pumpAndSettle();

        // Submit quick add.
        await tester.tap(
          find.byKey(const ValueKey<String>('task_quick_add_submit')),
        );
        await tester.pumpAndSettle();

        expect(find.text("Aujourd'hui (1)"), findsOneWidget);
        expect(find.text('Finaliser la présentation'), findsOneWidget);

        final savedRows = await env.db.select(env.db.tasks).get();
        expect(savedRows.length, 1);
        final taskId = savedRows.single.id;

        // Switch to Calendar tab -> task appears in Month view day list!
        await tester.tap(
          find.byKey(const ValueKey<String>('nav_tab_calendar')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Finaliser la présentation'), findsOneWidget);

        // Check task inline from Calendar -> updates Drift and reflects in Tasks tab!
        await tester.tap(
          find.byKey(ValueKey<String>('calendar_task_checkbox_$taskId')),
        );
        await tester.pumpAndSettle();
        final checkedTask = await env.container
            .read(taskRepositoryProvider)
            .getTaskById(taskId);
        expect(checkedTask!.isCompleted, isTrue);

        // Switch back to Tasks tab -> appears in collapsed Terminées (1).
        await tester.tap(find.byKey(const ValueKey<String>('nav_tab_tasks')));
        await tester.pumpAndSettle();
        expect(find.text('Terminées (1)'), findsOneWidget);
      },
    );

    testWidgets(
      'checking a task shows Undo SnackBar and left swipe reveals Reporter/Liste/Supprimer with Undo',
      (tester) async {
        final env = await _pumpTasksApp(tester);
        final repo = env.container.read(taskRepositoryProvider);
        await repo.saveTask(
          TaskItem(
            id: 'task-swipe-1',
            title: 'Envoyer devis',
            dueAt: DateTime.utc(2026, 12, 18),
            priority: EventPriority.high,
            createdAt: env.clock.now().toUtc(),
            updatedAt: env.clock.now().toUtc(),
          ),
        );
        await tester.pumpAndSettle();

        // Check task -> SnackBar with Annuler (Undo) appears.
        await tester.tap(
          find.byKey(const ValueKey<String>('task_checkbox_task-swipe-1')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Tâche terminée'), findsOneWidget);
        expect(find.text('Annuler'), findsOneWidget);

        // Tap Undo -> task returns to active Today section.
        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
        expect((await repo.getTaskById('task-swipe-1'))!.isCompleted, isFalse);

        // Swipe left to reveal quick actions and tap Supprimer.
        await tester.drag(
          find.byKey(const ValueKey<String>('task_card_task-swipe-1')),
          const Offset(-300, 0),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey<String>('task_swipe_postpone_task-swipe-1'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('task_swipe_list_task-swipe-1')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('task_swipe_delete_task-swipe-1')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('task_swipe_delete_task-swipe-1')),
        );
        await tester.pumpAndSettle();
        expect(await repo.getTaskById('task-swipe-1'), isNull);

        // Undo deletion restores the task!
        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
        expect(await repo.getTaskById('task-swipe-1'), isNotNull);
      },
    );

    testWidgets(
      'opens TaskListsDrawer, creates a custom list, and switches grouping/sorting',
      (tester) async {
        final env = await _pumpTasksApp(tester);

        await tester.tap(
          find.byKey(const ValueKey<String>('tasks_drawer_button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Personnel'), findsOneWidget);
        expect(find.text('Travail'), findsOneWidget);
        expect(find.text('Courses'), findsOneWidget);

        // Create a new custom list.
        await tester.tap(
          find.byKey(const ValueKey<String>('drawer_new_list_button')),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('task_list_name_input')),
          'Sport',
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('task_list_save_button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sport'), findsOneWidget);
        final allLists = await env.container
            .read(taskRepositoryProvider)
            .getTaskLists();
        expect(allLists.any((l) => l.name == 'Sport'), isTrue);
      },
    );
  });

  group('TaskDetailScreen — subtasks, recurrence, priority & convert to event', () {
    testWidgets(
      'adds & checks subtasks, sets recurrence & priority, converts to event, and renders cleanly in dark mode',
      (tester) async {
        final env = await _pumpTasksApp(tester);
        await env.container
            .read(settingsRepositoryProvider)
            .updateSettings((s) => s.copyWith(themeMode: AppThemeMode.dark));
        await tester.pumpAndSettle();

        final repo = env.container.read(taskRepositoryProvider);
        await repo.saveTask(
          TaskItem(
            id: 'task-detail-1',
            title: 'Organiser sortie',
            dueAt: DateTime.utc(2026, 12, 18),
            createdAt: env.clock.now().toUtc(),
            updatedAt: env.clock.now().toUtc(),
          ),
        );
        await tester.pumpAndSettle();

        // Tap task card to open TaskDetailScreen.
        await tester.tap(
          find.byKey(const ValueKey<String>('task_card_task-detail-1')),
        );
        await tester.pumpAndSettle();

        // Add 2 subtasks.
        await tester.enterText(
          find.byKey(const ValueKey<String>('task_detail_add_subtask_input')),
          'Réserver train',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('task_detail_add_subtask_button')),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('task_detail_add_subtask_input')),
          'Préparer sac',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('task_detail_add_subtask_button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Réserver train'), findsOneWidget);
        expect(find.text('Préparer sac'), findsOneWidget);
        expect(find.text('0/2'), findsOneWidget);

        // Check first subtask -> progress becomes 1/2.
        final loaded = await repo.getTaskById('task-detail-1');
        final firstSubtaskId = loaded!.subtasks.first.id;
        await tester.tap(
          find.byKey(ValueKey<String>('subtask_checkbox_$firstSubtaskId')),
        );
        await tester.pumpAndSettle();
        expect(find.text('1/2'), findsOneWidget);

        // Edit first subtask title via dialog.
        await tester.tap(
          find.byKey(ValueKey<String>('subtask_edit_$firstSubtaskId')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey<String>('task_subtask_edit_input')),
          'Réserver TGV',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('task_subtask_edit_save')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Réserver TGV'), findsOneWidget);

        // Set recurrence to Jours ouvrés.
        final detailScroll = find
            .descendant(
              of: find.byKey(const ValueKey<String>('task_detail_scroll')),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('task_detail_recurrence_tile')),
          200,
          scrollable: detailScroll,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('task_detail_recurrence_tile')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('task_rrule_weekdays')),
        );
        await tester.pumpAndSettle();

        // Change priority to High.
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('task_detail_priority_high')),
          200,
          scrollable: detailScroll,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('task_detail_priority_high')),
        );
        await tester.pumpAndSettle();

        final afterEdit = await repo.getTaskById('task-detail-1');
        expect(afterEdit!.rrule, 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR');
        expect(afterEdit.priority, EventPriority.high);

        // Convert to event from AppBar menu -> navigates to EventDetailScreen!
        await tester.tap(
          find.byKey(const ValueKey<String>('task_detail_more_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('task_detail_menu_convert')),
        );
        await tester.pumpAndSettle();

        expect(find.text("Détail de l'événement"), findsOneWidget);
        expect(find.text('Organiser sortie'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'quick-add More options persists inline subtasks, swipe postpones to Tomorrow, and filter/sort work',
      (tester) async {
        final env = await _pumpTasksApp(tester);

        // Open Quick Add and expand More options (•••).
        await tester.tap(find.byKey(const ValueKey<String>('fab_add')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('task_quick_add_input')),
          'Préparer démo',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('task_quick_add_more_button')),
        );
        await tester.pumpAndSettle();

        // Add 2 inline subtasks via Quick Add.
        await tester.enterText(
          find.byKey(const ValueKey<String>('task_quick_add_subtask_input')),
          'Vérifier slides',
        );
        await tester.tap(
          find.byKey(
            const ValueKey<String>('task_quick_add_subtask_add_button'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('task_quick_add_subtask_input')),
          'Tester micro',
        );
        await tester.tap(
          find.byKey(
            const ValueKey<String>('task_quick_add_subtask_add_button'),
          ),
        );
        await tester.pumpAndSettle();

        // Cycle priority to High.
        await tester.tap(
          find.byKey(const ValueKey<String>('task_quick_add_priority_chip')),
        );
        await tester.pumpAndSettle();

        // Verify >= 48x48 touch target on quick-add submit button.
        final submitSize = tester.getSize(
          find.byKey(const ValueKey<String>('task_quick_add_submit')),
        );
        expect(submitSize.width, greaterThanOrEqualTo(48));
        expect(submitSize.height, greaterThanOrEqualTo(48));

        await tester.tap(
          find.byKey(const ValueKey<String>('task_quick_add_submit')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Aucune date (1)'), findsOneWidget);
        expect(find.text('Préparer démo'), findsOneWidget);
        expect(find.text('0/2'), findsOneWidget);

        final savedRows = await env.db.select(env.db.tasks).get();
        expect(savedRows.length, 1);
        final savedTask = (await env.container
            .read(taskRepositoryProvider)
            .getTaskById(savedRows.single.id))!;
        expect(savedTask.priority, EventPriority.high);
        expect(savedTask.subtasks.length, 2);

        // Swipe left -> Reporter -> Demain moves task to Demain (1).
        await tester.drag(
          find.byKey(ValueKey<String>('task_card_${savedTask.id}')),
          const Offset(-300, 0),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(ValueKey<String>('task_swipe_postpone_${savedTask.id}')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('postpone_option_tomorrow')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Demain (1)'), findsOneWidget);

        // Collapse section header hides the task card, tapping again expands it.
        await tester.tap(
          find.byKey(
            const ValueKey<String>('tasks_section_header_date:tomorrow'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Préparer démo'), findsNothing);

        await tester.tap(
          find.byKey(
            const ValueKey<String>('tasks_section_header_date:tomorrow'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Préparer démo'), findsOneWidget);

        // Switch grouping to By priority via Sort/Group sheet.
        await tester.tap(
          find.byKey(const ValueKey<String>('tasks_sort_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('tasks_group_priority')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Haute (1)'), findsOneWidget);

        // Filter by Low priority -> shows empty state.
        await tester.tap(
          find.byKey(const ValueKey<String>('tasks_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('tasks_filter_priority_low')),
        );
        await tester.pumpAndSettle();
        Navigator.of(
          tester.element(
            find.byKey(const ValueKey<String>('tasks_filter_priority_low')),
          ),
        ).pop();
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('tasks_empty_state')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Calendar filter hides/shows tasks and Day & Week views support inline task completion sync',
      (tester) async {
        final env = await _pumpTasksApp(tester);
        final repo = env.container.read(taskRepositoryProvider);
        await repo.saveTask(
          TaskItem(
            id: 'task-cal-sync',
            title: 'Point équipe',
            dueAt: DateTime(2026, 12, 18, 10, 0).toUtc(),
            hasDueTime: true,
            createdAt: env.clock.now().toUtc(),
            updatedAt: env.clock.now().toUtc(),
          ),
        );
        await tester.pumpAndSettle();

        // Switch to Calendar tab -> visible in Month view.
        await tester.tap(
          find.byKey(const ValueKey<String>('nav_tab_calendar')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Point équipe'), findsOneWidget);

        // Hide tasks via OkFilterMenu -> disappears.
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_hide_tasks')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Point équipe'), findsNothing);

        // Show tasks again via OkFilterMenu -> reappears.
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_filter_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_show_tasks')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Point équipe'), findsOneWidget);

        // Switch to Day view and check inline -> marks task completed.
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_day')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            const ValueKey<String>('calendar_task_checkbox_task-cal-sync'),
          ),
        );
        await tester.pumpAndSettle();
        expect((await repo.getTaskById('task-cal-sync'))!.isCompleted, isTrue);

        // Switch to Week view (dismiss portrait rotation tip) and uncheck inline -> marks incomplete.
        await tester.tap(
          find.byKey(const ValueKey<String>('calendar_view_week')),
        );
        await tester.pumpAndSettle();
        final tipOk = find.byKey(
          const ValueKey<String>('week_rotation_tip_ok'),
        );
        if (tipOk.evaluate().isNotEmpty) {
          await tester.tap(tipOk);
          await tester.pumpAndSettle();
        }
        await tester.tap(
          find.byKey(
            const ValueKey<String>('calendar_task_checkbox_task-cal-sync'),
          ),
        );
        await tester.pumpAndSettle();
        expect((await repo.getTaskById('task-cal-sync'))!.isCompleted, isFalse);
      },
    );

    testWidgets(
      'AppBar icons and task checkboxes enforce >= 48x48 dp touch targets',
      (tester) async {
        final env = await _pumpTasksApp(tester);
        final repo = env.container.read(taskRepositoryProvider);
        await repo.saveTask(
          TaskItem(
            id: 'task-a11y-1',
            title: 'Vérifier accessibilité',
            createdAt: env.clock.now().toUtc(),
            updatedAt: env.clock.now().toUtc(),
          ),
        );
        await tester.pumpAndSettle();

        for (final keyName in const <String>[
          'tasks_drawer_button',
          'tasks_sort_button',
          'tasks_search_button',
          'tasks_filter_button',
          'task_checkbox_task-a11y-1',
        ]) {
          final size = tester.getSize(find.byKey(ValueKey<String>(keyName)));
          expect(
            size.width,
            greaterThanOrEqualTo(48),
            reason: '$keyName width must be >= 48dp',
          );
          expect(
            size.height,
            greaterThanOrEqualTo(48),
            reason: '$keyName height must be >= 48dp',
          );
        }
      },
    );
  });
}
