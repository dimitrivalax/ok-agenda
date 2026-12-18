// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Bootstrap E2E smoke test', (tester) async {
    final fixedClock = FixedClock(DateTime(2026, 12, 18, 8, 30));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(fixedClock),
          appDatabaseProvider.overrideWith((ref) {
            final db = AppDatabase.memory(
              seedDefaultTaskLists: false,
              clock: fixedClock,
            );
            ref.onDispose(() {
              unawaited(db.close());
            });
            return db;
          }),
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
  });
}
