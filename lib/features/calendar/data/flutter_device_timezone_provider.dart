// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';

/// Production [DeviceTimezoneProvider] backed by `flutter_timezone`.
///
/// This adapter is the only file in the codebase allowed to import
/// `package:flutter_timezone/flutter_timezone.dart`.
final class FlutterDeviceTimezoneProvider implements DeviceTimezoneProvider {
  const FlutterDeviceTimezoneProvider();

  @override
  Future<String> getLocalTimezoneId() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      return info.identifier.isEmpty ? 'UTC' : info.identifier;
    } catch (_) {
      return 'UTC';
    }
  }
}
