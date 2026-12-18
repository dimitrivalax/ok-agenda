// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';

void main() {
  group('Clock', () {
    test('FixedClock returns fixed timestamp and supports advance/setNow', () {
      final initial = DateTime(2026, 12, 18, 9);
      final clock = FixedClock(initial);

      expect(clock.now(), equals(initial));

      clock.advance(const Duration(minutes: 30));
      expect(clock.now(), equals(DateTime(2026, 12, 18, 9, 30)));

      final updated = DateTime(2027, 1, 1);
      clock.setNow(updated);
      expect(clock.now(), equals(updated));
    });

    test('clockProvider can be overridden in ProviderContainer', () {
      final fixed = DateTime(2026, 12, 18, 8, 30);
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(FixedClock(fixed))],
      );
      addTearDown(container.dispose);

      expect(container.read(clockProvider).now(), equals(fixed));
    });

    test('SystemClock returns current local time', () {
      const clock = SystemClock();
      final before = DateTime.now();
      final current = clock.now();
      final after = DateTime.now();

      expect(current.isBefore(before), isFalse);
      expect(current.isAfter(after), isFalse);
    });
  });
}
