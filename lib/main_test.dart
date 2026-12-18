// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

// ignore: depend_on_referenced_packages — dev-only E2E/MCP entry point.
import 'package:flutter_driver/driver_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';

/// Dedicated entry point for Flutter Driver / MCP interactive exploration and E2E tests.
void main() {
  enableFlutterDriverExtension();
  WidgetsFlutterBinding.ensureInitialized();

  final fixedClock = FixedClock(DateTime(2026, 12, 18, 8, 30));

  runApp(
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
}
