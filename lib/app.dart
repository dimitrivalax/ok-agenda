// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/router/app_router.dart';
import 'package:ok_agenda/core/theme/app_theme.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';

/// Root widget for Ok-Agenda, driven reactively by [appThemeModeProvider],
/// [appLocaleProvider], and [appRouterProvider].
class OkAgendaApp extends ConsumerWidget {
  const OkAgendaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appThemeModeProvider);
    final locale = ref.watch(appLocaleProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Ok-Agenda',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
