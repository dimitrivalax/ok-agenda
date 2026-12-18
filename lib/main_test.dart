// SPDX-License-Identifier: EUPL-1.2

// ignore: depend_on_referenced_packages — dev-only E2E/MCP entry point.
import 'package:flutter_driver/driver_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';

/// Dedicated entry point for Flutter Driver / MCP interactive exploration and E2E tests.
void main() {
  enableFlutterDriverExtension();
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(
          FixedClock(DateTime(2026, 12, 18, 8, 30)),
        ),
      ],
      child: const OkAgendaApp(),
    ),
  );
}
