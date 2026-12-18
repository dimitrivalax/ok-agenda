// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/permissions/permission_handler_gateway.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/permissions/permission_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'permission_providers.g.dart';

/// Provides the platform [PermissionGateway] (overridable in unit, widget, and E2E tests).
@Riverpod(keepAlive: true)
PermissionGateway permissionGateway(Ref ref) {
  return const PermissionHandlerGateway();
}

/// Provides the central just-in-time [PermissionService].
@Riverpod(keepAlive: true)
PermissionService permissionService(Ref ref) {
  final gateway = ref.watch(permissionGatewayProvider);
  return PermissionService(gateway);
}
