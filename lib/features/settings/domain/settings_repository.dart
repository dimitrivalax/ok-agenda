// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/settings/domain/app_settings.dart';

/// Contract for reading and mutating persistent application settings.
abstract interface class SettingsRepository {
  /// Emits the current [AppSettings] whenever any setting changes.
  Stream<AppSettings> watchSettings();

  /// Loads the current [AppSettings] snapshot.
  Future<AppSettings> getSettings();

  /// Persists the entire [settings] object.
  Future<void> saveSettings(AppSettings settings);

  /// Atomically reads, transforms, and persists settings.
  Future<void> updateSettings(
    AppSettings Function(AppSettings current) transform,
  );

  /// Restores all preferences to specification defaults.
  Future<void> resetToDefaults();
}
