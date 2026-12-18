// SPDX-License-Identifier: EUPL-1.2

/// Canonical identifiers and default seed values for [AppDatabase].
abstract final class DatabaseDefaults {
  /// Singleton primary key for `app_settings` and `weather_cache`.
  static const int singletonRowId = 1;

  /// Seeded default local calendar identifier.
  static const String defaultCalendarId = 'local-default';

  /// Seeded default local calendar name (`04-MODELE-DONNEES.md`).
  static const String defaultCalendarName = 'Mon agenda';

  /// Seeded default local calendar color (Blue `#2F7CF6`).
  static const int defaultCalendarColorHex = 0xFF2F7CF6;

  /// Local source type identifier.
  static const String sourceTypeLocal = 'local';

  /// Native OS calendar source type identifier.
  static const String sourceTypeNative = 'native';

  /// Seeded task list identifier for `Personnel`.
  static const String defaultTaskListPersonalId = 'list-personal';

  /// Seeded task list name `Personnel` (`07-SPEC-A-FAIRE.md`).
  static const String defaultTaskListPersonalName = 'Personnel';

  /// Blue `#2F7CF6` from `03-DESIGN-SYSTEM.md`.
  static const int defaultTaskListPersonalColorHex = 0xFF2F7CF6;

  /// Seeded task list identifier for `Travail`.
  static const String defaultTaskListWorkId = 'list-work';

  /// Seeded task list name `Travail` (`07-SPEC-A-FAIRE.md`).
  static const String defaultTaskListWorkName = 'Travail';

  /// Violet `#7E7DF0` from `03-DESIGN-SYSTEM.md`.
  static const int defaultTaskListWorkColorHex = 0xFF7E7DF0;

  /// Seeded task list identifier for `Courses`.
  static const String defaultTaskListShoppingId = 'list-shopping';

  /// Seeded task list name `Courses` (`07-SPEC-A-FAIRE.md`).
  static const String defaultTaskListShoppingName = 'Courses';

  /// Green `#2EAD6B` from `03-DESIGN-SYSTEM.md`.
  static const int defaultTaskListShoppingColorHex = 0xFF2EAD6B;
}
