// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/permissions/permission_service.dart';

final class _FakePermissionGateway implements PermissionGateway {
  _FakePermissionGateway({
    Map<AppPermissionType, AppPermissionStatus>? initialStatuses,
    Map<AppPermissionType, AppPermissionStatus>? requestResults,
    this.openSettingsResult = true,
    this.throwOnCheck = false,
    this.throwOnRequest = false,
  }) : _statuses = Map<AppPermissionType, AppPermissionStatus>.of(
         initialStatuses ?? const <AppPermissionType, AppPermissionStatus>{},
       ),
       _requestResults = Map<AppPermissionType, AppPermissionStatus>.of(
         requestResults ?? const <AppPermissionType, AppPermissionStatus>{},
       );

  final Map<AppPermissionType, AppPermissionStatus> _statuses;
  final Map<AppPermissionType, AppPermissionStatus> _requestResults;
  bool openSettingsResult;
  bool throwOnCheck;
  bool throwOnRequest;

  int checkCalls = 0;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<AppPermissionStatus> checkStatus(AppPermissionType permission) async {
    checkCalls++;
    if (throwOnCheck) {
      throw StateError('Plugin missing');
    }
    return _statuses[permission] ?? AppPermissionStatus.denied;
  }

  @override
  Future<AppPermissionStatus> request(AppPermissionType permission) async {
    requestCalls++;
    if (throwOnRequest) {
      throw StateError('Request failed');
    }
    final next =
        _requestResults[permission] ??
        _statuses[permission] ??
        AppPermissionStatus.denied;
    _statuses[permission] = next;
    return next;
  }

  @override
  Future<bool> openAppSettings() async {
    openSettingsCalls++;
    return openSettingsResult;
  }
}

void main() {
  group('PermissionService', () {
    test(
      'returns immediately without rationale or OS prompt when already granted',
      () async {
        final gateway = _FakePermissionGateway(
          initialStatuses: <AppPermissionType, AppPermissionStatus>{
            AppPermissionType.calendar: AppPermissionStatus.granted,
          },
        );
        final service = PermissionService(gateway);
        var rationaleCalled = false;

        final result = await service.requestJustInTime(
          AppPermissionType.calendar,
          onRationale: (_) async {
            rationaleCalled = true;
            return true;
          },
        );

        expect(result.isGranted, isTrue);
        expect(result.status, AppPermissionStatus.granted);
        expect(result.fallbackMode, PermissionFallbackMode.localCalendarsOnly);
        expect(rationaleCalled, isFalse);
        expect(gateway.requestCalls, 0);
      },
    );

    test('treats limited status as granted without re-prompting', () async {
      final gateway = _FakePermissionGateway(
        initialStatuses: <AppPermissionType, AppPermissionStatus>{
          AppPermissionType.photos: AppPermissionStatus.limited,
        },
      );
      final service = PermissionService(gateway);

      final result = await service.requestJustInTime(AppPermissionType.photos);

      expect(result.isGranted, isTrue);
      expect(result.status, AppPermissionStatus.limited);
      expect(gateway.requestCalls, 0);
    });

    test(
      'aborts before OS prompt when user cancels rationale dialog',
      () async {
        final gateway = _FakePermissionGateway(
          initialStatuses: <AppPermissionType, AppPermissionStatus>{
            AppPermissionType.contacts: AppPermissionStatus.denied,
          },
          requestResults: <AppPermissionType, AppPermissionStatus>{
            AppPermissionType.contacts: AppPermissionStatus.granted,
          },
        );
        final service = PermissionService(gateway);
        var rationaleCalled = false;

        final result = await service.requestJustInTime(
          AppPermissionType.contacts,
          onRationale: (_) async {
            rationaleCalled = true;
            return false;
          },
        );

        expect(rationaleCalled, isTrue);
        expect(result.isGranted, isFalse);
        expect(result.rationaleCancelled, isTrue);
        expect(result.fallbackMode, PermissionFallbackMode.manualEmailEntry);
        expect(gateway.requestCalls, 0);
      },
    );

    test(
      'prompts OS after rationale accepted and returns granted or denied',
      () async {
        final gateway = _FakePermissionGateway(
          initialStatuses: <AppPermissionType, AppPermissionStatus>{
            AppPermissionType.location: AppPermissionStatus.denied,
            AppPermissionType.notifications: AppPermissionStatus.denied,
          },
          requestResults: <AppPermissionType, AppPermissionStatus>{
            AppPermissionType.location: AppPermissionStatus.denied,
            AppPermissionType.notifications: AppPermissionStatus.granted,
          },
        );
        final service = PermissionService(gateway);

        final locResult = await service.requestJustInTime(
          AppPermissionType.location,
          onRationale: (_) async => true,
        );
        expect(locResult.isGranted, isFalse);
        expect(locResult.rationaleCancelled, isFalse);
        expect(locResult.shouldOpenSettings, isFalse);
        expect(
          locResult.fallbackMode,
          PermissionFallbackMode.manualWeatherCity,
        );

        final notifResult = await service.requestJustInTime(
          AppPermissionType.notifications,
          onRationale: (_) async => true,
        );
        expect(notifResult.isGranted, isTrue);
        expect(
          notifResult.fallbackMode,
          PermissionFallbackMode.inAppRemindersOnly,
        );
        expect(gateway.requestCalls, 2);
      },
    );

    test('skips OS prompt and signals settings redirect when permanently denied or restricted', () async {
      final gateway = _FakePermissionGateway(
        initialStatuses: <AppPermissionType, AppPermissionStatus>{
          AppPermissionType.camera: AppPermissionStatus.permanentlyDenied,
          AppPermissionType.calendar: AppPermissionStatus.restricted,
        },
      );
      final service = PermissionService(gateway);
      var rationaleCalled = false;

      final camResult = await service.requestJustInTime(
        AppPermissionType.camera,
        onRationale: (_) async {
          rationaleCalled = true;
          return true;
        },
      );
      expect(camResult.isGranted, isFalse);
      expect(camResult.shouldOpenSettings, isTrue);
      expect(
        camResult.fallbackMode,
        PermissionFallbackMode.continueWithoutImage,
      );
      expect(rationaleCalled, isFalse);
      expect(gateway.requestCalls, 0);

      final calResult = await service.requestJustInTime(
        AppPermissionType.calendar,
      );
      expect(calResult.shouldOpenSettings, isTrue);
      expect(gateway.requestCalls, 0);

      final opened = await service.openSystemSettings();
      expect(opened, isTrue);
      expect(gateway.openSettingsCalls, 1);
    });

    test('handles plugin errors gracefully without throwing', () async {
      final checkErrorGateway = _FakePermissionGateway(throwOnCheck: true);
      final checkErrorService = PermissionService(checkErrorGateway);

      final checkResult = await checkErrorService.requestJustInTime(
        AppPermissionType.notifications,
      );
      expect(checkResult.status, AppPermissionStatus.unavailable);
      expect(checkResult.isGranted, isFalse);

      final reqErrorGateway = _FakePermissionGateway(
        initialStatuses: <AppPermissionType, AppPermissionStatus>{
          AppPermissionType.location: AppPermissionStatus.denied,
        },
        throwOnRequest: true,
        openSettingsResult: false,
      );
      final reqErrorService = PermissionService(reqErrorGateway);
      final reqResult = await reqErrorService.requestJustInTime(
        AppPermissionType.location,
      );
      expect(reqResult.status, AppPermissionStatus.unavailable);
      expect(await reqErrorService.openSystemSettings(), isFalse);
    });

    test('maps every AppPermissionType to its documented fallback mode', () {
      expect(
        PermissionService.fallbackFor(AppPermissionType.calendar),
        PermissionFallbackMode.localCalendarsOnly,
      );
      expect(
        PermissionService.fallbackFor(AppPermissionType.notifications),
        PermissionFallbackMode.inAppRemindersOnly,
      );
      expect(
        PermissionService.fallbackFor(AppPermissionType.location),
        PermissionFallbackMode.manualWeatherCity,
      );
      expect(
        PermissionService.fallbackFor(AppPermissionType.contacts),
        PermissionFallbackMode.manualEmailEntry,
      );
      expect(
        PermissionService.fallbackFor(AppPermissionType.photos),
        PermissionFallbackMode.continueWithoutImage,
      );
      expect(
        PermissionService.fallbackFor(AppPermissionType.camera),
        PermissionFallbackMode.continueWithoutImage,
      );
    });
  });
}
