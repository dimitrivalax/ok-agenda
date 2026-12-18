// SPDX-License-Identifier: EUPL-1.2

/// Base sealed hierarchy for domain and infrastructure failures in Ok-Agenda.
sealed class AppFailure {
  const AppFailure(this.message, {this.cause});

  final String message;
  final Object? cause;
}

final class DatabaseFailure extends AppFailure {
  const DatabaseFailure(super.message, {super.cause});
}

final class PermissionFailure extends AppFailure {
  const PermissionFailure(super.message, {super.cause});
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, {super.cause});
}

final class SyncFailure extends AppFailure {
  const SyncFailure(super.message, {super.cause});
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.cause});
}
