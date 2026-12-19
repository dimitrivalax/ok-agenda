// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_filter_menu.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_state.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Top bar for `/calendar`: dynamic period title + quick month/year picker,
/// contextual Today button, Search, Filter (`OkFilterMenu`), and More (`⋮`).
class CalendarAppBar extends ConsumerStatefulWidget {
  const CalendarAppBar({super.key, this.compact = false});

  final bool compact;

  @override
  ConsumerState<CalendarAppBar> createState() => _CalendarAppBarState();
}

class _CalendarAppBarState extends ConsumerState<CalendarAppBar> {
  final GlobalKey _filterButtonKey = GlobalKey();

  bool _shouldShowTodayButton({
    required CalendarUiState uiState,
    required DateTime today,
    required int firstDayOfWeek,
  }) {
    return switch (uiState.viewMode) {
      CalendarViewMode.year => uiState.focusedMonth.year != today.year,
      CalendarViewMode.month => !CalendarDateUtils.isSameMonth(
        uiState.focusedMonth,
        today,
      ),
      CalendarViewMode.week => !CalendarDateUtils.isSameDay(
        CalendarDateUtils.startOfWeek(uiState.selectedDate, firstDayOfWeek),
        CalendarDateUtils.startOfWeek(today, firstDayOfWeek),
      ),
      CalendarViewMode.day => !CalendarDateUtils.isSameDay(
        uiState.selectedDate,
        today,
      ),
      CalendarViewMode.agenda => !CalendarDateUtils.isSameDay(
        uiState.selectedDate,
        today,
      ),
    };
  }

  Future<void> _openMonthYearPicker() async {
    final uiState = ref.read(calendarControllerProvider);
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (_) => _MonthYearPickerDialog(initialDate: uiState.focusedMonth),
    );
    if (picked == null || !mounted) {
      return;
    }
    final controller = ref.read(calendarControllerProvider.notifier);
    if (uiState.viewMode == CalendarViewMode.year) {
      controller.setFocusedYear(picked.year);
    } else if (uiState.viewMode == CalendarViewMode.month) {
      controller.setFocusedMonth(picked.year, picked.month);
    } else {
      controller.selectDate(DateTime(picked.year, picked.month, 1));
    }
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
                child: _CalendarFilterMenuOverlay(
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

  Future<void> _handleMoreSelection(_CalendarMoreAction action) async {
    final controller = ref.read(calendarControllerProvider.notifier);
    switch (action) {
      case _CalendarMoreAction.goToToday:
        controller.goToToday();
      case _CalendarMoreAction.syncNow:
        final result = await controller.syncNativeCalendars();
        if (!mounted) {
          return;
        }
        final l10n = context.l10n;
        final message = switch (result.status) {
          NativeSyncStatus.synced => l10n.calendarSyncCompleted,
          NativeSyncStatus.permissionDenied =>
            l10n.calendarSyncPermissionDenied,
          NativeSyncStatus.error => l10n.calendarSyncFailed,
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
        );
      case _CalendarMoreAction.manageCalendars:
        unawaited(context.push('/settings/calendars'));
      case _CalendarMoreAction.settings:
        unawaited(context.push('/settings'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final uiState = ref.watch(calendarControllerProvider);
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final today = CalendarDateUtils.stripTime(ref.watch(clockProvider).now());

    final titleAnchor = switch (uiState.viewMode) {
      CalendarViewMode.week || CalendarViewMode.day => uiState.selectedDate,
      _ => uiState.focusedMonth,
    };
    final title = CalendarDateUtils.formatPeriodTitle(
      titleAnchor,
      uiState.viewMode,
      locale,
    );
    final showToday = _shouldShowTodayButton(
      uiState: uiState,
      today: today,
      firstDayOfWeek: settings.firstDayOfWeek,
    );
    final hasActiveFilter =
        !settings.showIgnoredEvents ||
        !settings.showTasksInCalendar ||
        !settings.showNotesInCalendar;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        widget.compact ? 2 : 6,
        6,
        widget.compact ? 2 : 4,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.compact ? 48 : 52),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  button: true,
                  header: true,
                  excludeSemantics: true,
                  label: '$title, ${l10n.calendarSelectMonthYear}',
                  child: InkWell(
                    key: const ValueKey<String>('calendar_period_title'),
                    onTap: _openMonthYearPicker,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.pageTitle(colors),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20,
                            color: colors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (showToday)
              _TodayContextualButton(
                dayNumber: today.day,
                onPressed: () =>
                    ref.read(calendarControllerProvider.notifier).goToToday(),
              ),
            _AppBarIconButton(
              key: const ValueKey<String>('calendar_search_button'),
              icon: Icons.search_rounded,
              semanticLabel: l10n.actionSearch,
              onPressed: () => context.push('/search?tab=events'),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                _AppBarIconButton(
                  key: const ValueKey<String>('calendar_filter_button'),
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
            _MoreMenuButton(onSelected: _handleMoreSelection),
          ],
        ),
      ),
    );
  }
}

enum _CalendarMoreAction { goToToday, syncNow, manageCalendars, settings }

class _MoreMenuButton extends StatelessWidget {
  const _MoreMenuButton({required this.onSelected});

  final ValueChanged<_CalendarMoreAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return PopupMenuButton<_CalendarMoreAction>(
      key: const ValueKey<String>('calendar_more_button'),
      tooltip: l10n.actionMore,
      onSelected: onSelected,
      color: colors.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      icon: Icon(Icons.more_vert_rounded, color: colors.textPrimary, size: 24),
      constraints: const BoxConstraints(minWidth: 200),
      itemBuilder: (context) => <PopupMenuEntry<_CalendarMoreAction>>[
        PopupMenuItem<_CalendarMoreAction>(
          key: const ValueKey<String>('calendar_more_today'),
          value: _CalendarMoreAction.goToToday,
          child: Text(l10n.calendarGoToToday),
        ),
        PopupMenuItem<_CalendarMoreAction>(
          key: const ValueKey<String>('calendar_more_sync'),
          value: _CalendarMoreAction.syncNow,
          child: Text(l10n.calendarSyncNow),
        ),
        PopupMenuItem<_CalendarMoreAction>(
          key: const ValueKey<String>('calendar_more_manage_calendars'),
          value: _CalendarMoreAction.manageCalendars,
          child: Text(l10n.calendarManageCalendars),
        ),
        const PopupMenuDivider(height: 1),
        PopupMenuItem<_CalendarMoreAction>(
          key: const ValueKey<String>('calendar_more_settings'),
          value: _CalendarMoreAction.settings,
          child: Text(l10n.settingsTitle),
        ),
      ],
    );
  }
}

class _AppBarIconButton extends StatelessWidget {
  const _AppBarIconButton({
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
    return SizedBox(
      key: buttonKey,
      width: 48,
      height: 48,
      child: IconButton(
        onPressed: onPressed,
        tooltip: semanticLabel,
        icon: Icon(icon, size: 24, color: colors.textPrimary),
      ),
    );
  }
}

class _TodayContextualButton extends StatelessWidget {
  const _TodayContextualButton({
    required this.dayNumber,
    required this.onPressed,
  });

  final int dayNumber;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Semantics(
      button: true,
      label: l10n.calendarGoToToday,
      excludeSemantics: true,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Tooltip(
          message: l10n.calendarGoToToday,
          excludeFromSemantics: true,
          child: InkWell(
            key: const ValueKey<String>('calendar_today_button'),
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Center(
              child: Container(
                width: 24,
                height: 24,
                padding: const EdgeInsets.all(1),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: colors.brandPrimary, width: 1.8),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$dayNumber',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colors.brandPrimary,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarFilterMenuOverlay extends ConsumerWidget {
  const _CalendarFilterMenuOverlay({required this.onDismiss});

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

class _MonthYearPickerDialog extends StatefulWidget {
  const _MonthYearPickerDialog({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_MonthYearPickerDialog> createState() => _MonthYearPickerDialogState();
}

class _MonthYearPickerDialogState extends State<_MonthYearPickerDialog> {
  late int _selectedYear;
  late int _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedYear = widget.initialDate.year;
    _selectedMonth = widget.initialDate.month;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);

    return Dialog(
      key: const ValueKey<String>('calendar_month_year_picker'),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  IconButton(
                    key: const ValueKey<String>('picker_prev_year'),
                    tooltip: l10n.calendarPreviousYear,
                    onPressed: () => setState(() => _selectedYear -= 1),
                    icon: Icon(
                      Icons.chevron_left_rounded,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    '$_selectedYear',
                    key: const ValueKey<String>('picker_year_label'),
                    style: AppTypography.pageTitle(colors),
                  ),
                  IconButton(
                    key: const ValueKey<String>('picker_next_year'),
                    tooltip: l10n.calendarNextYear,
                    onPressed: () => setState(() => _selectedYear += 1),
                    icon: Icon(
                      Icons.chevron_right_rounded,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 12,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.1,
                ),
                itemBuilder: (context, index) {
                  final month = index + 1;
                  final isSelected = month == _selectedMonth;
                  final label = CalendarDateUtils.formatShortMonthName(
                    _selectedYear,
                    month,
                    locale,
                  );
                  return _PickerMonthChip(
                    key: ValueKey<String>('picker_month_$month'),
                    label: label,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedMonth = month),
                  );
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      l10n.actionCancel,
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const ValueKey<String>('picker_confirm_button'),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.brandPrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(DateTime(_selectedYear, _selectedMonth, 1)),
                    child: Text(l10n.actionOk),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerMonthChip extends StatelessWidget {
  const _PickerMonthChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Material(
      color: isSelected ? colors.brandPrimary : colors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
