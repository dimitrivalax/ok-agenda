// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-10: Key cross-feature journey — add a reminder on a note with
/// `show_in_calendar = ON`, verify it appears in Calendar (Month & Day) and My Day,
/// tap from Calendar to open the note editor, and hide it via `Hide notes` filter.
void registerNoteReminderInCalendarTests() {
  testWidgets(
    'E2E-10: projects note reminder into Calendar Month/Day and My Day, opens editor on tap, and respects filter',
    (tester) async {
      await launchOkAgenda(tester);

      // Go to Notes tab and create a note with reminder (show_in_calendar defaults to ON).
      await tapKey(tester, 'nav_tab_notes');
      await tapKey(tester, 'fab_add');

      const noteTitle = 'Appeler le notaire';
      await enterTextByKey(tester, 'note_title_input', noteTitle);
      await enterTextByKey(
        tester,
        'note_body_input',
        'Apporter la pièce d’identité',
      );

      // Open Reminder sheet, confirm show_in_calendar is ON by default, and save.
      await tapKey(tester, 'note_reminder_button');
      expect(byKey('note_reminder_sheet'), findsOneWidget);
      final showInCalendarSwitch = tester.widget<SwitchListTile>(
        byKey('note_show_in_calendar_switch'),
      );
      expect(showInCalendarSwitch.value, isTrue);

      await tapKey(tester, 'note_reminder_save_button');
      expect(byKey('note_meta_reminder_chip'), findsOneWidget);

      // Return to Notes list.
      await navigateBack(tester);
      expect(find.text(noteTitle), findsOneWidget);

      // Switch to Calendar (Événements) — Month view shows the note reminder on today.
      await tapKey(tester, 'nav_tab_calendar');
      expect(find.textContaining(noteTitle), findsWidgets);

      // Switch to Day view — note reminder also appears in Day view.
      await tapKey(tester, 'calendar_view_day');
      expect(find.textContaining(noteTitle), findsWidgets);

      // Tap note reminder directly from Calendar -> opens NoteEditorScreen!
      await tester.tap(find.textContaining(noteTitle).first);
      await tester.pumpAndSettle();
      expect(byKey('note_title_input'), findsOneWidget);
      expect(find.text(noteTitle), findsWidgets);

      // Navigate back to Calendar, then check Ma journée also displays the note reminder.
      await navigateBack(tester);
      await tapKey(tester, 'nav_tab_my_day');
      expect(find.textContaining(noteTitle), findsWidgets);

      // Return to Calendar and hide notes via OkFilterMenu.
      await tapKey(tester, 'nav_tab_calendar');
      await tapKey(tester, 'calendar_view_month');
      expect(find.textContaining(noteTitle), findsWidgets);

      await tapKey(tester, 'calendar_filter_button');
      await tapKey(tester, 'filter_hide_notes');
      expect(find.textContaining(noteTitle), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerNoteReminderInCalendarTests();
}
