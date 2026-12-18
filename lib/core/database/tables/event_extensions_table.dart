// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';

/// Persistent enriched metadata attached to native OS events (`event_extensions`).
@DataClassName('EventExtensionRow')
class EventExtensions extends Table {
  @override
  String get tableName => 'event_extensions';

  /// Composite key `<nativeCalendarId>::<nativeEventId>`.
  TextColumn get nativeKey => text()();

  /// Event category: `defaultEvent`, `birthday`, or `importantDay`.
  TextColumn get eventType =>
      text().withDefault(const Constant('defaultEvent'))();

  /// Optional emoji/icon.
  TextColumn get emoji => text().nullable()();

  /// Priority level: `low`, `medium`, or `high`.
  TextColumn get priority => text().withDefault(const Constant('medium'))();

  /// Optional relative path to a locally attached image.
  TextColumn get imagePath => text().nullable()();

  /// Last update timestamp in epoch milliseconds UTC.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {nativeKey};
}
