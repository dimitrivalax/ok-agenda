// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-03: Full Event CRUD (Important day, emoji, title, location, High priority,
/// reminder) verified in Month & Agenda views, then edited and deleted.
void registerEventCrudTests() {
  testWidgets(
    'E2E-03: creates, views in Month and Agenda, edits, and deletes a complete event',
    (tester) async {
      await launchOkAgenda(tester);

      // Open EventFormSheet from Calendar FAB.
      await tapKey(tester, 'fab_add');
      expect(byKey('event_title_input'), findsOneWidget);

      // Select Important Day type.
      await tapKey(tester, 'event_type_important');

      // Pick an emoji.
      await tapKey(tester, 'event_emoji_button');
      await tapKey(tester, 'emoji_option_0');

      // Enter event title.
      const originalTitle = 'Soutenance Ok-Agenda';
      await enterTextByKey(tester, 'event_title_input', originalTitle);

      final formScrollable = find
          .descendant(
            of: byKey('event_form_scroll'),
            matching: find.byType(Scrollable),
          )
          .first;

      // Add an extra reminder (30 min before).
      await scrollAndTapKey(
        tester,
        'event_add_reminder_button',
        scrollable: formScrollable,
      );
      await tapKey(tester, 'reminder_preset_30');

      // Enter location.
      await scrollUntilVisibleSafe(
        tester,
        byKey('event_location_input'),
        scrollable: formScrollable,
      );
      await enterTextByKey(tester, 'event_location_input', 'Salle Turing');

      // Set High priority.
      await scrollAndTapKey(
        tester,
        'event_priority_high',
        scrollable: formScrollable,
      );

      // Save event.
      await tapKey(tester, 'event_save_button');
      await clearSnackBars(tester);

      // Verify in Month view selected day drawer.
      expect(find.textContaining(originalTitle), findsWidgets);

      // Verify in Agenda view.
      await tapKey(tester, 'calendar_view_agenda');
      expect(byKey('calendar_agenda_list'), findsOneWidget);
      await scrollUntilVisibleSafe(
        tester,
        find.textContaining(originalTitle),
        scrollable: find.descendant(
          of: byKey('calendar_agenda_list'),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.textContaining(originalTitle), findsWidgets);

      // Open detail screen and verify location & high priority.
      await tester.tap(find.textContaining(originalTitle).first);
      await tester.pumpAndSettle();
      expect(find.text('Salle Turing'), findsOneWidget);
      expect(find.text('Haute'), findsOneWidget);

      // Edit event title.
      await tapKey(tester, 'event_detail_edit_button');
      const updatedTitle = 'Soutenance Finale Ok-Agenda';
      await enterTextByKey(tester, 'event_title_input', updatedTitle);
      await tapKey(tester, 'event_save_button');
      await clearSnackBars(tester);

      // Verify updated title on detail screen.
      expect(find.textContaining(updatedTitle), findsWidgets);

      // Delete event.
      await tapKey(tester, 'event_detail_delete_button');
      await tapKey(tester, 'event_delete_confirm_button');

      // Back in Agenda view, event must no longer appear.
      expect(find.textContaining(updatedTitle), findsNothing);
      expect(find.textContaining(originalTitle), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerEventCrudTests();
}
