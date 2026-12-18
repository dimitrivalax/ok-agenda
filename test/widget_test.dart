// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';

import 'features/calendar/calendar_fakes.dart';

void main() {
  testWidgets(
    'OkAgendaApp renders /calendar shell and reacts to themeMode and locale settings',
    (tester) async {
      final fixedClock = FixedClock(DateTime(2026, 12, 18, 8, 26));
      final db = AppDatabase.memory(
        seedDefaultTaskLists: false,
        clock: fixedClock,
      );
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(fixedClock),
            appDatabaseProvider.overrideWithValue(db),
            nativeCalendarGatewayProvider.overrideWithValue(
              FakeNativeCalendarGateway(),
            ),
            contactsGatewayProvider.overrideWithValue(FakeContactsGateway()),
            deviceTimezoneProviderProvider.overrideWithValue(
              FixedDeviceTimezoneProvider('Europe/Paris'),
            ),
          ],
          child: const OkAgendaApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('nav_tab_calendar')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('calendar_view_month')),
        findsOneWidget,
      );
      expect(find.text('Déc. 2026'), findsOneWidget);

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
      expect(find.text('Dec 2026'), findsOneWidget);
    },
  );
}
