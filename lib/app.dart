// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/notifications/local_notification_service.dart';
import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/router/app_router.dart';
import 'package:ok_agenda/core/theme/app_theme.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';

/// Root widget for Ok-Agenda, driven reactively by [appThemeModeProvider],
/// [appLocaleProvider], [appRouterProvider], and local notification tap routing.
class OkAgendaApp extends ConsumerStatefulWidget {
  const OkAgendaApp({super.key});

  @override
  ConsumerState<OkAgendaApp> createState() => _OkAgendaAppState();
}

class _OkAgendaAppState extends ConsumerState<OkAgendaApp> {
  StreamSubscription<NotificationPayload>? _notificationTapSub;

  @override
  void initState() {
    super.initState();
    final notificationService = ref.read(localNotificationServiceProvider);
    unawaited(_initNotificationsSafely(notificationService));
    _notificationTapSub = notificationService.onNotificationTapped.listen((
      payload,
    ) {
      if (!mounted) {
        return;
      }
      ref.read(appRouterProvider).push(payload.toRoutePath());
    });
  }

  Future<void> _initNotificationsSafely(
    LocalNotificationService service,
  ) async {
    try {
      await service.initialize();
    } catch (_) {
      // Headless/unsupported platforms without notification plugin registration.
    }
  }

  @override
  void dispose() {
    unawaited(_notificationTapSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
