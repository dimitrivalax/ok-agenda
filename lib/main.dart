// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  TimezoneService.ensureInitialized();
  final container = ProviderContainer();
  try {
    // Preload persisted settings (theme + locale) before removing splash
    // to prevent a light/dark flash on startup.
    await container.read(settingsRepositoryProvider).getSettings();
  } catch (_) {
    // Gracefully fall back to default settings if storage is unavailable.
  } finally {
    FlutterNativeSplash.remove();
  }

  runApp(
    UncontrolledProviderScope(container: container, child: const OkAgendaApp()),
  );
}
