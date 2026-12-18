// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

/// Production [PermissionGateway] backed by `package:permission_handler`.
///
/// This adapter is the only file in the codebase allowed to import
/// `package:permission_handler/permission_handler.dart`.
final class PermissionHandlerGateway implements PermissionGateway {
  const PermissionHandlerGateway();

  @override
  Future<AppPermissionStatus> checkStatus(AppPermissionType permission) async {
    try {
      final status = await _mapPermission(permission).status;
      return _mapStatus(status);
    } catch (_) {
      return AppPermissionStatus.unavailable;
    }
  }

  @override
  Future<AppPermissionStatus> request(AppPermissionType permission) async {
    try {
      final status = await _mapPermission(permission).request();
      return _mapStatus(status);
    } catch (_) {
      return AppPermissionStatus.unavailable;
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await ph.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  ph.Permission _mapPermission(AppPermissionType permission) {
    return switch (permission) {
      AppPermissionType.calendar => ph.Permission.calendarFullAccess,
      AppPermissionType.notifications => ph.Permission.notification,
      AppPermissionType.location => ph.Permission.locationWhenInUse,
      AppPermissionType.contacts => ph.Permission.contacts,
      AppPermissionType.photos => ph.Permission.photos,
      AppPermissionType.camera => ph.Permission.camera,
    };
  }

  AppPermissionStatus _mapStatus(ph.PermissionStatus status) {
    if (status.isGranted) {
      return AppPermissionStatus.granted;
    }
    if (status.isLimited || status.isProvisional) {
      return AppPermissionStatus.limited;
    }
    if (status.isPermanentlyDenied) {
      return AppPermissionStatus.permanentlyDenied;
    }
    if (status.isRestricted) {
      return AppPermissionStatus.restricted;
    }
    return AppPermissionStatus.denied;
  }
}
