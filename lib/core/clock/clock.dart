// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Injectable time source so domain logic and tests remain deterministic.
abstract interface class Clock {
  DateTime now();
}

/// Production [Clock] backed by the system wall clock.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// Deterministic [Clock] implementation for unit, widget, and E2E tests.
final class FixedClock implements Clock {
  FixedClock(this._fixedNow);

  DateTime _fixedNow;

  @override
  DateTime now() => _fixedNow;

  void setNow(DateTime value) {
    _fixedNow = value;
  }

  void advance(Duration delta) {
    _fixedNow = _fixedNow.add(delta);
  }
}

final clockProvider = Provider<Clock>((ref) => const SystemClock());
