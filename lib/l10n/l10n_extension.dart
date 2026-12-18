// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';

/// Convenience accessor for [AppLocalizations] on [BuildContext].
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
