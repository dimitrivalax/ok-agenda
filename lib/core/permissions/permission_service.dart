// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/permissions/permission_models.dart';

/// Central just-in-time permission coordinator implementing the matrix in
/// `09-SPEC-TRANSVERSAL.md` section 3:
/// - Never requests permissions in a burst on first launch.
/// - Invokes a clear rationale callback before the OS dialog when permission is
///   not yet granted.
/// - Detects permanent denial / OS restriction and exposes deterministic
///   graceful degradation modes.
final class PermissionService {
  const PermissionService(this._gateway);

  final PermissionGateway _gateway;

  /// Checks the current status of [permission] without prompting the user.
  Future<AppPermissionStatus> check(AppPermissionType permission) async {
    try {
      return await _gateway.checkStatus(permission);
    } catch (_) {
      return AppPermissionStatus.unavailable;
    }
  }

  /// Requests [permission] just-in-time with an optional pre-OS [onRationale].
  ///
  /// Flow:
  /// 1. If already granted/limited → returns immediately (no rationale, no OS popup).
  /// 2. If permanently denied / restricted → returns immediately with
  ///    `shouldOpenSettings == true` so the caller can guide the user to OS settings
  ///    or fall back gracefully without triggering a dead-end OS prompt.
  /// 3. If unavailable → returns unavailable with graceful degradation mode.
  /// 4. Otherwise (`denied`) → invokes [onRationale] if supplied; if cancelled,
  ///    returns `rationaleCancelled: true` without invoking the OS dialog.
  /// 5. Otherwise invokes the OS prompt via [_gateway.request].
  Future<PermissionRequestResult> requestJustInTime(
    AppPermissionType permission, {
    PermissionRationaleHandler? onRationale,
  }) async {
    final fallback = fallbackFor(permission);
    final currentStatus = await check(permission);

    if (currentStatus.isGranted) {
      return PermissionRequestResult(
        permission: permission,
        status: currentStatus,
        fallbackMode: fallback,
      );
    }

    if (currentStatus.requiresSettingsRedirect ||
        currentStatus == AppPermissionStatus.unavailable) {
      return PermissionRequestResult(
        permission: permission,
        status: currentStatus,
        fallbackMode: fallback,
      );
    }

    if (onRationale != null) {
      final proceed = await onRationale(permission);
      if (!proceed) {
        return PermissionRequestResult(
          permission: permission,
          status: AppPermissionStatus.denied,
          fallbackMode: fallback,
          rationaleCancelled: true,
        );
      }
    }

    try {
      final requestedStatus = await _gateway.request(permission);
      return PermissionRequestResult(
        permission: permission,
        status: requestedStatus,
        fallbackMode: fallback,
      );
    } catch (_) {
      return PermissionRequestResult(
        permission: permission,
        status: AppPermissionStatus.unavailable,
        fallbackMode: fallback,
      );
    }
  }

  /// Opens the platform OS application settings screen.
  Future<bool> openSystemSettings() async {
    try {
      return await _gateway.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  /// Maps each permission to its documented graceful degradation fallback.
  static PermissionFallbackMode fallbackFor(AppPermissionType permission) {
    return switch (permission) {
      AppPermissionType.calendar => PermissionFallbackMode.localCalendarsOnly,
      AppPermissionType.notifications =>
        PermissionFallbackMode.inAppRemindersOnly,
      AppPermissionType.location => PermissionFallbackMode.manualWeatherCity,
      AppPermissionType.contacts => PermissionFallbackMode.manualEmailEntry,
      AppPermissionType.photos ||
      AppPermissionType.camera => PermissionFallbackMode.continueWithoutImage,
    };
  }
}
