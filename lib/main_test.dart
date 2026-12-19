// SPDX-License-Identifier: EUPL-1.2

// ignore: depend_on_referenced_packages — dev-only E2E/MCP entry point.
import 'package:flutter_driver/driver_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart';

/// Dedicated entry point for Flutter Driver / MCP interactive exploration and E2E tests.
///
/// Injects an isolated in-memory Drift database and deterministic platform fakes
/// ([FakeNativeCalendarGateway], [FakeContactsGateway], [FakeWeatherGateway],
/// [FakeLocationService], [FakeNotificationService], [FakePermissionGateway],
/// [FakeImagePickerGateway], [FixedClock]) so E2E runs never depend on network,
/// GPS hardware, or OS permission popups.
void main() {
  enableFlutterDriverExtension();
  WidgetsFlutterBinding.ensureInitialized();

  final environment = TestAppEnvironment();

  runApp(environment.createScope(child: const OkAgendaApp()));
}
