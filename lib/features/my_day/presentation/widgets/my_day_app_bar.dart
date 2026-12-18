// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_filter_menu.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/my_day/presentation/my_day_controller.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Top bar for `/my-day` (`06-SPEC-MA-JOURNEE.md` section 2.1):
/// Title + short date on the left; Calendar, Filter (`OkFilterMenu`), and More (`⋮`) on the right.
class MyDayAppBar extends ConsumerStatefulWidget {
  const MyDayAppBar({
    super.key,
    required this.displayedDate,
    required this.showingTomorrow,
  });

  final DateTime displayedDate;
  final bool showingTomorrow;

  @override
  ConsumerState<MyDayAppBar> createState() => _MyDayAppBarState();
}

class _MyDayAppBarState extends ConsumerState<MyDayAppBar> {
  final GlobalKey _filterButtonKey = GlobalKey();

  void _openCalendarOnDate() {
    ref
        .read(calendarControllerProvider.notifier)
        .selectDate(widget.displayedDate);
    context.go('/calendar');
  }

  Future<void> _openFilterMenu() async {
    final renderBox =
        _filterButtonKey.currentContext?.findRenderObject() as RenderBox?;
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    double topOffset = 64;
    double rightOffset = 16;
    if (renderBox != null && overlayBox != null) {
      final position = renderBox.localToGlobal(
        Offset.zero,
        ancestor: overlayBox,
      );
      topOffset = position.dy + renderBox.size.height + 4;
      rightOffset =
          (overlayBox.size.width - (position.dx + renderBox.size.width)).clamp(
            12.0,
            overlayBox.size.width - 280.0,
          );
    }

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.actionFilter,
      barrierColor: Colors.black.withValues(alpha: 0.12),
      transitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (dialogContext, _, _) {
        return SafeArea(
          child: Stack(
            children: <Widget>[
              Positioned(
                top: topOffset.clamp(12.0, 200.0),
                right: rightOffset,
                child: _MyDayFilterMenuOverlay(
                  onDismiss: () => Navigator.of(dialogContext).pop(),
                ),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
            alignment: Alignment.topRight,
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _handleMoreSelection(_MyDayMoreAction action) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    switch (action) {
      case _MyDayMoreAction.refreshWeather:
        await ref.read(weatherControllerProvider.notifier).refresh();
        if (!mounted) {
          return;
        }
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.weatherRefreshedMessage),
              behavior: SnackBarBehavior.floating,
            ),
          );
      case _MyDayMoreAction.syncNow:
        final result = await ref
            .read(myDayControllerProvider.notifier)
            .syncNativeCalendars();
        if (!mounted) {
          return;
        }
        final message = switch (result.status) {
          NativeSyncStatus.synced => l10n.calendarSyncCompleted,
          NativeSyncStatus.permissionDenied =>
            l10n.calendarSyncPermissionDenied,
          NativeSyncStatus.error => l10n.calendarSyncFailed,
        };
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              behavior: SnackBarBehavior.floating,
            ),
          );
      case _MyDayMoreAction.settings:
        unawaited(context.push('/settings'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();

    final shortDate = DateFormat.MMMMd(localeTag).format(widget.displayedDate);
    final hasActiveFilter =
        !settings.showIgnoredEvents ||
        !settings.showTasksInCalendar ||
        !settings.showNotesInCalendar;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 6, 6, 4),
      child: SizedBox(
        height: 56,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.showingTomorrow ? l10n.tomorrow : l10n.navMyDay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.pageTitle(colors),
                  ),
                  Text(
                    shortDate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            _MyDayIconButton(
              key: const ValueKey<String>('my_day_go_calendar'),
              icon: Icons.calendar_today_outlined,
              semanticLabel: l10n.myDayGoCalendarSemantic,
              onPressed: _openCalendarOnDate,
            ),
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                _MyDayIconButton(
                  key: const ValueKey<String>('my_day_filter_button'),
                  buttonKey: _filterButtonKey,
                  icon: Icons.filter_alt_outlined,
                  semanticLabel: l10n.actionFilter,
                  onPressed: _openFilterMenu,
                ),
                if (hasActiveFilter)
                  Positioned(
                    right: 11,
                    top: 11,
                    child: IgnorePointer(
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: colors.brandPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            _MyDayMoreButton(onSelected: _handleMoreSelection),
          ],
        ),
      ),
    );
  }
}

enum _MyDayMoreAction { refreshWeather, syncNow, settings }

class _MyDayMoreButton extends StatelessWidget {
  const _MyDayMoreButton({required this.onSelected});

  final ValueChanged<_MyDayMoreAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Semantics(
      button: true,
      label: l10n.actionMore,
      child: SizedBox(
        width: 48,
        height: 48,
        child: PopupMenuButton<_MyDayMoreAction>(
          key: const ValueKey<String>('my_day_more_button'),
          tooltip: l10n.actionMore,
          onSelected: onSelected,
          color: colors.surface,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          icon: Icon(
            Icons.more_vert_rounded,
            color: colors.textPrimary,
            size: 24,
          ),
          constraints: const BoxConstraints(minWidth: 200),
          itemBuilder: (context) => <PopupMenuEntry<_MyDayMoreAction>>[
            PopupMenuItem<_MyDayMoreAction>(
              key: const ValueKey<String>('my_day_more_refresh_weather'),
              value: _MyDayMoreAction.refreshWeather,
              child: Text(l10n.myDayRefreshWeather),
            ),
            PopupMenuItem<_MyDayMoreAction>(
              key: const ValueKey<String>('my_day_more_sync'),
              value: _MyDayMoreAction.syncNow,
              child: Text(l10n.myDaySyncAction),
            ),
            const PopupMenuDivider(height: 1),
            PopupMenuItem<_MyDayMoreAction>(
              key: const ValueKey<String>('my_day_more_settings'),
              value: _MyDayMoreAction.settings,
              child: Text(l10n.settingsTitle),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyDayIconButton extends StatelessWidget {
  const _MyDayIconButton({
    super.key,
    this.buttonKey,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final GlobalKey? buttonKey;
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        key: buttonKey,
        width: 48,
        height: 48,
        child: IconButton(
          onPressed: onPressed,
          tooltip: semanticLabel,
          icon: Icon(icon, size: 22, color: colors.textPrimary),
        ),
      ),
    );
  }
}

class _MyDayFilterMenuOverlay extends ConsumerWidget {
  const _MyDayFilterMenuOverlay({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final calendars =
        ref.watch(calendarAccountsProvider).asData?.value ??
        const <CalendarAccount>[];
    final settingsController = ref.read(settingsControllerProvider.notifier);
    final calendarController = ref.read(calendarControllerProvider.notifier);

    return OkFilterMenu(
      showIgnoredEvents: settings.showIgnoredEvents,
      showTasks: settings.showTasksInCalendar,
      showNotes: settings.showNotesInCalendar,
      calendars: calendars,
      onShowIgnoredEventsChanged: (value) {
        unawaited(settingsController.setShowIgnoredEvents(value));
        onDismiss();
      },
      onShowTasksChanged: (value) {
        unawaited(settingsController.setShowTasksInCalendar(value));
        onDismiss();
      },
      onShowNotesChanged: (value) {
        unawaited(settingsController.setShowNotesInCalendar(value));
        onDismiss();
      },
      onCalendarVisibilityChanged: (calendarId, isVisible) {
        unawaited(
          calendarController.setCalendarVisibility(
            calendarId,
            isVisible: isVisible,
          ),
        );
      },
    );
  }
}
