// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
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

class _OkAgendaAppState extends ConsumerState<OkAgendaApp>
    with WidgetsBindingObserver {
  StreamSubscription<NotificationPayload>? _notificationTapSub;
  bool _resyncInFlight = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final notificationService = ref.read(localNotificationServiceProvider);
    _notificationTapSub = notificationService.onNotificationTapped.listen(
      _handleNotificationTap,
    );
    unawaited(_bootstrapNotificationsSafely(notificationService));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final notificationService = ref.read(localNotificationServiceProvider);
      unawaited(_resyncNotificationsSafely(notificationService));
    }
  }

  void _handleNotificationTap(NotificationPayload payload) {
    if (!mounted) {
      return;
    }
    ref.read(appRouterProvider).push(payload.toRoutePath());
  }

  Future<void> _bootstrapNotificationsSafely(
    LocalNotificationService service,
  ) async {
    try {
      await service.initialize();
      final launchPayload = await service.getLaunchNotificationPayload();
      if (launchPayload != null && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleNotificationTap(launchPayload);
        });
      }
      await _resyncNotificationsSafely(service);
    } catch (_) {
      // Headless/unsupported platforms without notification plugin registration.
    }
  }

  Future<void> _resyncNotificationsSafely(
    LocalNotificationService service,
  ) async {
    if (_resyncInFlight || !mounted) {
      return;
    }
    _resyncInFlight = true;
    try {
      final db = ref.read(appDatabaseProvider);
      final settings = await ref.read(settingsRepositoryProvider).getSettings();
      if (!mounted) {
        return;
      }
      await service.rescheduleFromDatabase(
        calendarDao: db.calendarDao,
        taskDao: db.taskDao,
        noteDao: db.noteDao,
        notificationsEnabled: settings.notificationsEnabled,
        allDayReminderMinutes: settings.allDayReminderMinutes,
      );
    } catch (_) {
      // Ignore resync failures on headless platforms or disposed test scopes.
    } finally {
      _resyncInFlight = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
