// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';

void main() {
  testWidgets(
    'OkAgendaApp renders bootstrap screen and reacts to themeMode and locale settings',
    (tester) async {
      final db = AppDatabase.memory(
        seedDefaultTaskLists: false,
        clock: FixedClock(DateTime.utc(2026, 12, 18, 8, 30)),
      );
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const OkAgendaApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('bootstrap_title')), findsOneWidget);
      expect(find.text('Ok-Agenda'), findsOneWidget);

      final initialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(initialApp.themeMode, ThemeMode.system);
      expect(initialApp.locale, const Locale('fr'));

      final container = ProviderScope.containerOf(
        tester.element(find.byType(OkAgendaApp)),
      );
      final controller = container.read(settingsControllerProvider.notifier);
      await controller.setThemeMode(AppThemeMode.dark);
      await controller.setLocaleCode(AppLocaleCode.en);
      await tester.pumpAndSettle();

      final updatedApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(updatedApp.themeMode, ThemeMode.dark);
      expect(updatedApp.locale, const Locale('en'));
    },
  );
}
