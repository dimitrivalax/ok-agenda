// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_grouped_card.dart';
import 'package:ok_agenda/core/widgets/ok_segmented_pill.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/search/domain/search_models.dart';
import 'package:ok_agenda/features/search/presentation/search_controller.dart';
import 'package:ok_agenda/features/search/presentation/widgets/highlighted_text.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Unified 3-tab search screen (`/search`, `09-SPEC-TRANSVERSAL.md` section 1).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialTab = SearchTab.events});

  final SearchTab initialTab;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _applyRecentQuery(String query) {
    _textController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    unawaited(
      ref
          .read(searchControllerProvider(widget.initialTab).notifier)
          .submitQuery(query),
    );
  }

  void _clearInput() {
    _textController.clear();
    ref.read(searchControllerProvider(widget.initialTab).notifier).clearQuery();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final provider = searchControllerProvider(widget.initialTab);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final showCounts =
        state.hasActiveQuery &&
        !state.isSearching &&
        state.debouncedQuery.isNotEmpty;

    String tabLabel(SearchTab tab, String base) {
      if (!showCounts) {
        return base;
      }
      return l10n.searchTabWithCount(base, state.results.countFor(tab));
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _SearchTopBar(
              controller: _textController,
              focusNode: _focusNode,
              hasText: state.query.isNotEmpty,
              onBack: () => context.pop(),
              onChanged: notifier.onQueryChanged,
              onSubmitted: (value) => unawaited(notifier.submitQuery(value)),
              onClear: _clearInput,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                4,
                AppSpacing.screenHorizontal,
                12,
              ),
              child: OkSegmentedPill<SearchTab>(
                selectedValue: state.selectedTab,
                onChanged: notifier.setSelectedTab,
                options: <OkSegmentOption<SearchTab>>[
                  OkSegmentOption<SearchTab>(
                    key: const ValueKey<String>('search_tab_events'),
                    value: SearchTab.events,
                    label: tabLabel(SearchTab.events, l10n.searchTabEvents),
                  ),
                  OkSegmentOption<SearchTab>(
                    key: const ValueKey<String>('search_tab_tasks'),
                    value: SearchTab.tasks,
                    label: tabLabel(SearchTab.tasks, l10n.searchTabTasks),
                  ),
                  OkSegmentOption<SearchTab>(
                    key: const ValueKey<String>('search_tab_notes'),
                    value: SearchTab.notes,
                    label: tabLabel(SearchTab.notes, l10n.searchTabNotes),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _SearchBody(
                state: state,
                onSelectRecent: _applyRecentQuery,
                onRecordRecent: notifier.recordCurrentQueryAsRecent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchTopBar extends StatelessWidget {
  const _SearchTopBar({
    required this.controller,
    required this.focusNode,
    required this.hasText,
    required this.onBack,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasText;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, AppSpacing.screenHorizontal, 8),
      child: Row(
        children: <Widget>[
          IconButton(
            key: const ValueKey<String>('search_back_button'),
            tooltip: l10n.searchBack,
            onPressed: onBack,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: colors.textPrimary,
            ),
          ),
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 14),
                  Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      key: const ValueKey<String>('search_input'),
                      controller: controller,
                      focusNode: focusNode,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      style: AppTypography.body(colors),
                      onChanged: onChanged,
                      onSubmitted: onSubmitted,
                      decoration: InputDecoration(
                        hintText: l10n.searchHint,
                        hintStyle: AppTypography.body(colors)
                            .copyWith(color: colors.textTertiary),
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                    ),
                  ),
                  if (hasText)
                    Semantics(
                      button: true,
                      label: l10n.searchClear,
                      child: InkWell(
                        key: const ValueKey<String>('search_clear_button'),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        onTap: onClear,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBody extends ConsumerWidget {
  const _SearchBody({
    required this.state,
    required this.onSelectRecent,
    required this.onRecordRecent,
  });

  final SearchUiState state;
  final ValueChanged<String> onSelectRecent;
  final VoidCallback onRecordRecent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;

    if (!state.hasActiveQuery || state.debouncedQuery.isEmpty) {
      return _SearchPreQueryView(
        selectedTab: state.selectedTab,
        upcomingPreview: state.upcomingPreview,
        isLoadingPreview: state.isLoadingPreview,
        onSelectRecent: onSelectRecent,
      );
    }

    final activeCount = state.results.countFor(state.selectedTab);
    if (activeCount == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.search_off_rounded,
                size: 52,
                color: colors.textTertiary,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.searchNoResults(state.debouncedQuery),
                textAlign: TextAlign.center,
                style: AppTypography.body(colors)
                    .copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return switch (state.selectedTab) {
      SearchTab.events => _EventResultsList(
        hits: state.results.events,
        query: state.debouncedQuery,
        onItemTapped: onRecordRecent,
      ),
      SearchTab.tasks => _TaskResultsList(
        hits: state.results.tasks,
        query: state.debouncedQuery,
        onItemTapped: onRecordRecent,
      ),
      SearchTab.notes => _NoteResultsList(
        hits: state.results.notes,
        query: state.debouncedQuery,
        onItemTapped: onRecordRecent,
      ),
    };
  }
}

class _SearchPreQueryView extends ConsumerWidget {
  const _SearchPreQueryView({
    required this.selectedTab,
    required this.upcomingPreview,
    required this.isLoadingPreview,
    required this.onSelectRecent,
  });

  final SearchTab selectedTab;
  final UnifiedSearchResult upcomingPreview;
  final bool isLoadingPreview;
  final ValueChanged<String> onSelectRecent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final recentQueries = ref.watch(recentSearchesProvider);

    final hasPreview = upcomingPreview.countFor(selectedTab) > 0;
    if (recentQueries.isEmpty && !isLoadingPreview && !hasPreview) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.search_rounded, size: 52, color: colors.textTertiary),
              const SizedBox(height: 12),
              Text(
                l10n.searchEmptyUpcoming,
                textAlign: TextAlign.center,
                style: AppTypography.body(colors)
                    .copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        4,
        AppSpacing.screenHorizontal,
        24,
      ),
      children: <Widget>[
        if (recentQueries.isNotEmpty) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.searchRecentTitle,
                  style: AppTypography.sectionHeader(colors),
                ),
              ),
              TextButton(
                key: const ValueKey<String>('search_clear_recent_button'),
                onPressed: () {
                  ref.read(recentSearchesProvider.notifier).clear();
                },
                style: TextButton.styleFrom(
                  foregroundColor: colors.brandPrimary,
                  minimumSize: const Size(48, 36),
                ),
                child: Text(l10n.searchClearRecent),
              ),
            ],
          ),
          const SizedBox(height: 6),
          OkGroupedCard(
            children: <Widget>[
              for (var i = 0; i < recentQueries.length; i++)
                _RecentQueryTile(
                  index: i,
                  query: recentQueries[i],
                  onTap: () => onSelectRecent(recentQueries[i]),
                  onRemove: () {
                    ref
                        .read(recentSearchesProvider.notifier)
                        .remove(recentQueries[i]);
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        if (hasPreview) ...<Widget>[
          Text(
            selectedTab == SearchTab.notes
                ? l10n.searchRecentNotesTitle
                : l10n.searchUpcomingTitle,
            style: AppTypography.sectionHeader(colors),
          ),
          const SizedBox(height: 8),
          switch (selectedTab) {
            SearchTab.events => _EventResultsList(
              hits: upcomingPreview.events,
              query: '',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
            ),
            SearchTab.tasks => _TaskResultsList(
              hits: upcomingPreview.tasks,
              query: '',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
            ),
            SearchTab.notes => _NoteResultsList(
              hits: upcomingPreview.notes,
              query: '',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
            ),
          },
        ],
      ],
    );
  }
}

class _RecentQueryTile extends StatelessWidget {
  const _RecentQueryTile({
    required this.index,
    required this.query,
    required this.onTap,
    required this.onRemove,
  });

  final int index;
  final String query;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    return ListTile(
      key: ValueKey<String>('search_recent_$index'),
      dense: true,
      leading: Icon(
        Icons.history_rounded,
        size: 20,
        color: colors.textSecondary,
      ),
      title: Text(
        query,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.body(colors),
      ),
      trailing: IconButton(
        key: ValueKey<String>('search_recent_remove_$index'),
        tooltip: l10n.searchRemoveRecent,
        onPressed: onRemove,
        icon: Icon(Icons.close_rounded, size: 18, color: colors.textTertiary),
      ),
      onTap: onTap,
    );
  }
}

class _EventResultsList extends ConsumerWidget {
  const _EventResultsList({
    required this.hits,
    required this.query,
    this.onItemTapped,
    this.shrinkWrap = false,
    this.physics,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.screenHorizontal,
      4,
      AppSpacing.screenHorizontal,
      24,
    ),
  });

  final List<EventSearchHit> hits;
  final String query;
  final VoidCallback? onItemTapped;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final locale = Localizations.localeOf(context);
    final now = ref.watch(clockProvider).now();
    final today = CalendarDateUtils.stripTime(now);
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final timezoneService = ref.watch(timezoneServiceProvider);
    final deviceTimezoneId =
        ref.watch(deviceTimezoneIdProvider).asData?.value ?? 'UTC';

    // Group chronologically by display start date (same layout as Agenda view).
    final entries = <Object>[];
    DateTime? lastDay;
    for (final hit in hits) {
      final start = CalendarDateUtils.displayStart(
        hit.item,
        settings: settings,
        timezoneService: timezoneService,
        deviceTimezoneId: deviceTimezoneId,
      );
      final day = CalendarDateUtils.stripTime(start);
      if (lastDay == null || !CalendarDateUtils.isSameDay(lastDay, day)) {
        entries.add(day);
        lastDay = day;
      }
      entries.add(hit);
    }

    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        if (entry is DateTime) {
          return Padding(
            padding: EdgeInsets.only(top: index == 0 ? 4 : 16, bottom: 8),
            child: Text(
              CalendarDateUtils.formatAgendaGroupHeader(entry, today, locale),
              style: AppTypography.sectionHeader(colors),
            ),
          );
        }
        final hit = entry as EventSearchHit;
        final displayStart = CalendarDateUtils.displayStart(
          hit.item,
          settings: settings,
          timezoneService: timezoneService,
          deviceTimezoneId: deviceTimezoneId,
        );
        final displayEnd = CalendarDateUtils.displayEnd(
          hit.item,
          settings: settings,
          timezoneService: timezoneService,
          deviceTimezoneId: deviceTimezoneId,
        );
        final isPast = hit.item.isAllDay
            ? CalendarDateUtils.stripTime(displayStart).isBefore(today)
            : displayEnd.isBefore(now);

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _EventSearchCard(
            hit: hit,
            query: query,
            displayStart: displayStart,
            displayEnd: displayEnd,
            isPast: isPast,
            onTap: () {
              onItemTapped?.call();
              final item = hit.item;
              if (item is EventCalendarItem) {
                final uri = item.event.isRecurring
                    ? Uri(
                        path: '/calendar/event/${item.event.id}',
                        queryParameters: <String, String>{
                          'occurrence': item.startAt.toUtc().toIso8601String(),
                        },
                      ).toString()
                    : '/calendar/event/${item.event.id}';
                unawaited(context.push(uri));
              }
            },
          ),
        );
      },
    );
  }
}

class _EventSearchCard extends StatelessWidget {
  const _EventSearchCard({
    required this.hit,
    required this.query,
    required this.displayStart,
    required this.displayEnd,
    required this.isPast,
    required this.onTap,
  });

  final EventSearchHit hit;
  final String query;
  final DateTime displayStart;
  final DateTime displayEnd;
  final bool isPast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final item = hit.item;
    final barColor = Color(item.colorHex);
    final timeLabel = item.isAllDay
        ? l10n.allDay
        : CalendarDateUtils.formatTimeRange(displayStart, displayEnd);

    String? secondaryText = hit.matchedContext;
    if (secondaryText == null) {
      if (item is EventCalendarItem) {
        secondaryText = item.event.location?.trim().isNotEmpty == true
            ? item.event.location
            : item.calendarName;
      } else if (item is HolidayCalendarItem) {
        secondaryText = l10n.holidayLabel;
      } else if (item is ContactBirthdayCalendarItem) {
        secondaryText = l10n.birthdayLabel;
      }
    }

    final emoji = item is EventCalendarItem ? item.event.emoji : null;
    final titleText = emoji != null && emoji.isNotEmpty
        ? '$emoji ${item.title}'
        : item.title;

    return Opacity(
      opacity: isPast ? 0.65 : 1.0,
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey<String>('search_event_hit_${item.id}'),
          onTap: item is EventCalendarItem ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPaddingHorizontal,
              vertical: AppSpacing.cardPaddingVertical,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      HighlightedText(
                        text: titleText,
                        query: query,
                        style: AppTypography.cardTitle(colors),
                      ),
                      const SizedBox(height: 3),
                      Text(timeLabel, style: AppTypography.caption(colors)),
                      if (secondaryText != null &&
                          secondaryText.trim().isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        HighlightedText(
                          text: secondaryText,
                          query: query,
                          style: AppTypography.caption(colors)
                              .copyWith(color: colors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                if (item is EventCalendarItem)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.textTertiary,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskResultsList extends StatelessWidget {
  const _TaskResultsList({
    required this.hits,
    required this.query,
    this.onItemTapped,
    this.shrinkWrap = false,
    this.physics,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.screenHorizontal,
      4,
      AppSpacing.screenHorizontal,
      24,
    ),
  });

  final List<TaskSearchHit> hits;
  final String query;
  final VoidCallback? onItemTapped;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      itemCount: hits.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final hit = hits[index];
        return _TaskSearchCard(
          hit: hit,
          query: query,
          onTap: () {
            onItemTapped?.call();
            unawaited(context.push('/tasks/${hit.task.id}'));
          },
        );
      },
    );
  }
}

class _TaskSearchCard extends StatelessWidget {
  const _TaskSearchCard({
    required this.hit,
    required this.query,
    required this.onTap,
  });

  final TaskSearchHit hit;
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final task = hit.task;

    final priorityColor = switch (task.priority) {
      EventPriority.high => colors.danger,
      EventPriority.medium => colors.warning,
      EventPriority.low => colors.textTertiary,
    };

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey<String>('search_task_hit_${task.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: AppSpacing.cardPaddingVertical,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  task.isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: task.isCompleted ? colors.success : priorityColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    HighlightedText(
                      text: task.title,
                      query: query,
                      style: AppTypography.cardTitle(colors).copyWith(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted
                            ? colors.textSecondary
                            : colors.textPrimary,
                      ),
                    ),
                    if (task.description != null &&
                        task.description!.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 3),
                      HighlightedText(
                        text: task.description!.trim(),
                        query: query,
                        maxLines: 2,
                        style: AppTypography.body(
                          colors,
                        ).copyWith(color: colors.textSecondary, fontSize: 13),
                      ),
                    ],
                    if (hit.matchedSubtaskTitle != null) ...<Widget>[
                      const SizedBox(height: 4),
                      HighlightedText(
                        text: l10n.searchSubtaskMatch(hit.matchedSubtaskTitle!),
                        query: query,
                        style: AppTypography.caption(colors)
                            .copyWith(color: colors.brandPrimary),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        if (task.dueAt != null)
                          Text(
                            CalendarDateUtils.formatLongDate(
                              task.dueAt!.toLocal(),
                              locale,
                            ),
                            style: AppTypography.caption(colors),
                          ),
                        if (hit.listName != null && hit.listName!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Color(
                                hit.listColorHex ??
                                    colors.brandPrimary.toARGB32(),
                              ).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: HighlightedText(
                              text: hit.listName!,
                              query: query,
                              style: AppTypography.caption(colors).copyWith(
                                color: Color(
                                  hit.listColorHex ??
                                      colors.brandPrimary.toARGB32(),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textTertiary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteResultsList extends StatelessWidget {
  const _NoteResultsList({
    required this.hits,
    required this.query,
    this.onItemTapped,
    this.shrinkWrap = false,
    this.physics,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.screenHorizontal,
      4,
      AppSpacing.screenHorizontal,
      24,
    ),
  });

  final List<NoteSearchHit> hits;
  final String query;
  final VoidCallback? onItemTapped;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      itemCount: hits.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final hit = hits[index];
        return _NoteSearchCard(
          hit: hit,
          query: query,
          onTap: () {
            onItemTapped?.call();
            unawaited(context.push('/notes/${hit.note.id}'));
          },
        );
      },
    );
  }
}

class _NoteSearchCard extends StatelessWidget {
  const _NoteSearchCard({
    required this.hit,
    required this.query,
    required this.onTap,
  });

  final NoteSearchHit hit;
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final note = hit.note;
    final displayTitle = note.title.trim().isNotEmpty
        ? note.title.trim()
        : l10n.noteEditorTitle;
    final bodyPreview = note.plainText.trim();

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey<String>('search_note_hit_${note.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: AppSpacing.cardPaddingVertical,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (note.isPinned) ...<Widget>[
                          Icon(
                            Icons.push_pin_rounded,
                            size: 14,
                            color: colors.brandPrimary,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: HighlightedText(
                            text: displayTitle,
                            query: query,
                            style: AppTypography.cardTitle(colors),
                          ),
                        ),
                      ],
                    ),
                    if (bodyPreview.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      HighlightedText(
                        text: bodyPreview,
                        query: query,
                        maxLines: 2,
                        style: AppTypography.body(
                          colors,
                        ).copyWith(color: colors.textSecondary, fontSize: 13.5),
                      ),
                    ],
                    if (hit.folderName != null ||
                        note.tags.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: <Widget>[
                          if (hit.folderName != null &&
                              hit.folderName!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceVariant,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              child: HighlightedText(
                                text: hit.folderName!,
                                query: query,
                                style: AppTypography.caption(colors),
                              ),
                            ),
                          for (final tag in note.tags)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Color(tag.colorHex)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              child: HighlightedText(
                                text: '#${tag.name}',
                                query: query,
                                style: AppTypography.caption(colors)
                                    .copyWith(color: Color(tag.colorHex)),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textTertiary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
