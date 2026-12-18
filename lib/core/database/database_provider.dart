// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_provider.g.dart';

/// Provides the singleton [AppDatabase] and closes it when the container disposes.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final clock = ref.watch(clockProvider);
  final db = AppDatabase.open(clock: clock);
  ref.onDispose(() {
    unawaited(db.close());
  });
  return db;
}
