// SPDX-License-Identifier: EUPL-1.2

/// OS permissions managed just-in-time by Ok-Agenda (`09-SPEC-TRANSVERSAL.md` section 3).
enum AppPermissionType {
  calendar,
  notifications,
  location,
  contacts,
  photos,
  camera,
}

/// Platform-independent permission status decoupled from `permission_handler`.
enum AppPermissionStatus {
  granted,
  limited,
  denied,
  permanentlyDenied,
  restricted,
  unavailable;

  /// Whether the feature has sufficient OS authorization to proceed.
  bool get isGranted => this == granted || this == limited;

  /// Whether the user must re-enable access from the OS Settings app.
  bool get requiresSettingsRedirect =>
      this == permanentlyDenied || this == restricted;
}

/// Graceful degradation mode applied when a permission is denied or revoked
/// (`09-SPEC-TRANSVERSAL.md` section 3).
enum PermissionFallbackMode {
  localCalendarsOnly,
  inAppRemindersOnly,
  manualWeatherCity,
  manualEmailEntry,
  continueWithoutImage,
}

/// Outcome returned by [PermissionService.requestJustInTime].
final class PermissionRequestResult {
  const PermissionRequestResult({
    required this.permission,
    required this.status,
    required this.fallbackMode,
    this.rationaleCancelled = false,
  });

  final AppPermissionType permission;
  final AppPermissionStatus status;
  final PermissionFallbackMode fallbackMode;

  /// `true` when the user dismissed the pre-OS rationale dialog before any OS
  /// prompt was triggered.
  final bool rationaleCancelled;

  bool get isGranted => status.isGranted;

  bool get shouldOpenSettings => status.requiresSettingsRedirect;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PermissionRequestResult &&
            other.permission == permission &&
            other.status == status &&
            other.fallbackMode == fallbackMode &&
            other.rationaleCancelled == rationaleCancelled;
  }

  @override
  int get hashCode =>
      Object.hash(permission, status, fallbackMode, rationaleCancelled);

  @override
  String toString() =>
      'PermissionRequestResult(permission: $permission, status: $status, '
      'fallbackMode: $fallbackMode, rationaleCancelled: $rationaleCancelled)';
}

/// Callback displaying a pre-OS explanation dialog before requesting an OS permission.
///
/// Must return `true` to proceed with the OS dialog, or `false` if the user cancels.
typedef PermissionRationaleHandler = Future<bool> Function(
  AppPermissionType permission,
);

/// Abstraction over OS permission plugins so [PermissionService] stays pure Dart
/// and 100 % unit-testable with fakes/mocks (`01-ARCHITECTURE-TECHNIQUE.md`).
abstract interface class PermissionGateway {
  Future<AppPermissionStatus> checkStatus(AppPermissionType permission);

  Future<AppPermissionStatus> request(AppPermissionType permission);

  Future<bool> openAppSettings();
}
