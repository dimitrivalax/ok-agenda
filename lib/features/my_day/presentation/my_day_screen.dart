// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/calendar_item_tile.dart';
import 'package:ok_agenda/features/my_day/domain/my_day_agenda_use_case.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/my_day/presentation/my_day_controller.dart';
import 'package:ok_agenda/features/my_day/presentation/widgets/my_day_agenda_list.dart';
import 'package:ok_agenda/features/my_day/presentation/widgets/my_day_app_bar.dart';
import 'package:ok_agenda/features/my_day/presentation/widgets/weather_banner_card.dart';
import 'package:ok_agenda/features/my_day/presentation/widgets/weather_detail_sheet.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Main « Ma journée » screen (`/my-day`, `06-SPEC-MA-JOURNEE.md`).
///
/// Displays the dynamic weather & greeting banner, overdue tasks (today only),
/// all-day section, unified chronological schedule, illustrated empty state,
/// and swipe-up / tap transition to the Tomorrow view.
class MyDayScreen extends ConsumerStatefulWidget {
  const MyDayScreen({super.key});

  @override
  ConsumerState<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends ConsumerState<MyDayScreen> {
  double _accumulatedBottomOverscroll = 0;
  double _accumulatedTopOverscroll = 0;

  Future<void> _handleWeatherCardTap({required bool showingTomorrow}) async {
    final weatherState = ref.read(weatherControllerProvider).asData?.value;
    final settings =
        ref.read(appSettingsProvider).asData?.value ?? const AppSettings();

    if (weatherState is WeatherUnconfigured) {
      if (settings.weatherUseGps) {
        final next = await ref
            .read(weatherControllerProvider.notifier)
            .enableGpsAndRefresh();
        if (!mounted) {
          return;
        }
        if (next is WeatherPermissionDenied || next is WeatherUnconfigured) {
          await showWeatherCitySearchSheet(context);
        }
      } else {
        await showWeatherCitySearchSheet(context);
      }
      return;
    }

    if (weatherState is WeatherPermissionDenied &&
        weatherState.cachedSnapshot == null) {
      await showWeatherCitySearchSheet(context);
      return;
    }

    await showWeatherDetailSheet(context, showingTomorrow: showingTomorrow);
  }

  Future<void> _handleToggleTask(TaskCalendarItem task) async {
    final controller = ref.read(myDayControllerProvider.notifier);
    final result = await controller.toggleTaskCompleted(task);
    if (!mounted || result == null || !result.task.isCompleted) {
      return;
    }
    final l10n = context.l10n;
    final message = result.nextRecurringTask != null
        ? l10n.taskRecurringCompletedSnackbar
        : l10n.taskCompletedSnackbar;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: l10n.actionUndo,
            onPressed: () {
              unawaited(controller.undoTaskCompletion(result));
            },
          ),
        ),
      );
  }

  Future<void> _handlePostponeAllOverdue(
    List<TaskCalendarItem> overdueTasks,
  ) async {
    final count = await ref
        .read(myDayControllerProvider.notifier)
        .postponeAllOverdueToToday(overdueTasks);
    if (!mounted || count <= 0) {
      return;
    }
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.myDayOverduePostponedMessage(count)),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  bool _onScrollNotification(
    ScrollNotification notification,
    bool showingTomorrow,
  ) {
    if (notification is OverscrollNotification) {
      if (!showingTomorrow && notification.overscroll > 0) {
        _accumulatedBottomOverscroll += notification.overscroll;
        if (_accumulatedBottomOverscroll >= 44) {
          _accumulatedBottomOverscroll = 0;
          ref.read(myDayControllerProvider.notifier).showTomorrow();
        }
      } else if (showingTomorrow && notification.overscroll < 0) {
        _accumulatedTopOverscroll += -notification.overscroll;
        if (_accumulatedTopOverscroll >= 44) {
          _accumulatedTopOverscroll = 0;
          ref.read(myDayControllerProvider.notifier).showToday();
        }
      }
    } else if (notification is ScrollUpdateNotification) {
      final metrics = notification.metrics;
      if (!showingTomorrow && metrics.pixels > metrics.maxScrollExtent + 56) {
        ref.read(myDayControllerProvider.notifier).showTomorrow();
      } else if (showingTomorrow &&
          metrics.pixels < metrics.minScrollExtent - 56) {
        ref.read(myDayControllerProvider.notifier).showToday();
      }
    } else if (notification is ScrollEndNotification) {
      _accumulatedBottomOverscroll = 0;
      _accumulatedTopOverscroll = 0;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final uiState = ref.watch(myDayControllerProvider);
    final showingTomorrow = uiState.showingTomorrow;
    final now = ref.watch(clockProvider).now();
    final displayedDate = DateTime(
      now.year,
      now.month,
      now.day + uiState.dayOffset,
    );

    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final weatherAsync = ref.watch(weatherControllerProvider);
    final agendaAsync = ref.watch(
      myDayAgendaForOffsetProvider(uiState.dayOffset),
    );
    final timezoneService = ref.watch(timezoneServiceProvider);
    final deviceTimezoneId =
        ref.watch(deviceTimezoneIdProvider).asData?.value ?? 'UTC';

    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            MyDayAppBar(
              displayedDate: displayedDate,
              showingTomorrow: showingTomorrow,
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final isTomorrowChild =
                      child.key ==
                      const ValueKey<String>('my_day_page_tomorrow');
                  final beginOffset = isTomorrowChild
                      ? const Offset(0, 0.14)
                      : const Offset(0, -0.14);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: beginOffset,
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _MyDayPageBody(
                  key: ValueKey<String>(
                    showingTomorrow
                        ? 'my_day_page_tomorrow'
                        : 'my_day_page_today',
                  ),
                  showingTomorrow: showingTomorrow,
                  displayedDate: displayedDate,
                  now: now,
                  settings: settings,
                  weatherAsync: weatherAsync,
                  agendaAsync: agendaAsync,
                  timezoneService: timezoneService,
                  deviceTimezoneId: deviceTimezoneId,
                  onScrollNotification: (notification) =>
                      _onScrollNotification(notification, showingTomorrow),
                  onWeatherTap: () => unawaited(
                    _handleWeatherCardTap(showingTomorrow: showingTomorrow),
                  ),
                  onToggleTask: (task) => unawaited(_handleToggleTask(task)),
                  onPostponeAllOverdue: (tasks) =>
                      unawaited(_handlePostponeAllOverdue(tasks)),
                  onShowTomorrow: () =>
                      ref.read(myDayControllerProvider.notifier).showTomorrow(),
                  onShowToday: () =>
                      ref.read(myDayControllerProvider.notifier).showToday(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyDayPageBody extends StatelessWidget {
  const _MyDayPageBody({
    super.key,
    required this.showingTomorrow,
    required this.displayedDate,
    required this.now,
    required this.settings,
    required this.weatherAsync,
    required this.agendaAsync,
    required this.timezoneService,
    required this.deviceTimezoneId,
    required this.onScrollNotification,
    required this.onWeatherTap,
    required this.onToggleTask,
    required this.onPostponeAllOverdue,
    required this.onShowTomorrow,
    required this.onShowToday,
  });

  final bool showingTomorrow;
  final DateTime displayedDate;
  final DateTime now;
  final AppSettings settings;
  final AsyncValue<WeatherState> weatherAsync;
  final AsyncValue<MyDayAgenda> agendaAsync;
  final TimezoneService timezoneService;
  final String deviceTimezoneId;
  final bool Function(ScrollNotification) onScrollNotification;
  final VoidCallback onWeatherTap;
  final ValueChanged<TaskCalendarItem> onToggleTask;
  final ValueChanged<List<TaskCalendarItem>> onPostponeAllOverdue;
  final VoidCallback onShowTomorrow;
  final VoidCallback onShowToday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final agenda = agendaAsync.asData?.value;

    return NotificationListener<ScrollNotification>(
      onNotification: onScrollNotification,
      child: Column(
        children: <Widget>[
          if (showingTomorrow)
            _DayTransitionHintBar(
              key: const ValueKey<String>('my_day_today_hint'),
              icon: Icons.keyboard_arrow_down_rounded,
              label: l10n.myDaySwipeDownTodayHint,
              avoidFab: false,
              onTap: onShowToday,
              onSwipeVertical: (velocity) {
                if (velocity > 120) {
                  onShowToday();
                }
              },
            ),
          Expanded(
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    8,
                    AppSpacing.screenHorizontal,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: WeatherBannerCard(
                      key: const ValueKey<String>('my_day_weather_card'),
                      weatherAsync: weatherAsync,
                      unit: settings.weatherUnit,
                      now: now,
                      displayedDate: displayedDate,
                      showingTomorrow: showingTomorrow,
                      onTap: onWeatherTap,
                    ),
                  ),
                ),
                if (agendaAsync.isLoading && agenda == null)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (agenda == null || agenda.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: MyDayEmptyState(showingTomorrow: showingTomorrow),
                    ),
                  )
                else ...<Widget>[
                  if (agenda.overdueTasks.isNotEmpty) ...<Widget>[
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: MyDayOverdueHeader(
                          count: agenda.overdueTasks.length,
                          onPostponeAll: () =>
                              onPostponeAllOverdue(agenda.overdueTasks),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal,
                      ),
                      sliver: SliverList.separated(
                        itemCount: agenda.overdueTasks.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final task = agenda.overdueTasks[index];
                          return MyDayItemCard(
                            item: task,
                            agenda: agenda,
                            settings: settings,
                            timezoneService: timezoneService,
                            deviceTimezoneId: deviceTimezoneId,
                            isOverdue: true,
                            onTap: () => openCalendarItemDetail(context, task),
                            onToggleTask: onToggleTask,
                          );
                        },
                      ),
                    ),
                  ],
                  if (agenda.allDayItems.isNotEmpty) ...<Widget>[
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: MyDaySectionHeader(title: l10n.allDay),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal,
                      ),
                      sliver: SliverList.separated(
                        itemCount: agenda.allDayItems.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final item = agenda.allDayItems[index];
                          return MyDayItemCard(
                            item: item,
                            agenda: agenda,
                            settings: settings,
                            timezoneService: timezoneService,
                            deviceTimezoneId: deviceTimezoneId,
                            onTap: () => openCalendarItemDetail(context, item),
                            onToggleTask: onToggleTask,
                          );
                        },
                      ),
                    ),
                  ],
                  if (agenda.timedItems.isNotEmpty) ...<Widget>[
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: MyDaySectionHeader(
                          title: showingTomorrow
                              ? l10n.myDaySectionTomorrowSchedule
                              : l10n.myDaySectionSchedule,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal,
                      ),
                      sliver: SliverList.separated(
                        itemCount: agenda.timedItems.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final item = agenda.timedItems[index];
                          return MyDayItemCard(
                            item: item,
                            agenda: agenda,
                            settings: settings,
                            timezoneService: timezoneService,
                            deviceTimezoneId: deviceTimezoneId,
                            onTap: () => openCalendarItemDetail(context, item),
                            onToggleTask: onToggleTask,
                          );
                        },
                      ),
                    ),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 88)),
                ],
              ],
            ),
          ),
          if (!showingTomorrow)
            _DayTransitionHintBar(
              key: const ValueKey<String>('my_day_tomorrow_hint'),
              icon: Icons.keyboard_arrow_up_rounded,
              label: l10n.myDaySwipeUpTomorrowHint,
              avoidFab: true,
              onTap: onShowTomorrow,
              onSwipeVertical: (velocity) {
                if (velocity < -120) {
                  onShowTomorrow();
                }
              },
            ),
        ],
      ),
    );
  }
}

class _DayTransitionHintBar extends StatelessWidget {
  const _DayTransitionHintBar({
    super.key,
    required this.icon,
    required this.label,
    required this.avoidFab,
    required this.onTap,
    required this.onSwipeVertical,
  });

  final IconData icon;
  final String label;
  final bool avoidFab;
  final VoidCallback onTap;
  final ValueChanged<double> onSwipeVertical;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          onSwipeVertical(velocity);
        },
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 6, avoidFab ? 84 : 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, size: 18, color: colors.textSecondary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
