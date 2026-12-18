// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_state.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/calendar_item_tile.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

sealed class _AgendaListEntry {
  const _AgendaListEntry();
}

final class _AgendaDateHeaderEntry extends _AgendaListEntry {
  const _AgendaDateHeaderEntry(this.date);

  final DateTime date;
}

final class _AgendaItemEntry extends _AgendaListEntry {
  const _AgendaItemEntry(this.item);

  final CalendarItem item;
}

final class _AgendaLoadMoreEntry extends _AgendaListEntry {
  const _AgendaLoadMoreEntry(this.windowEndDate);

  final DateTime windowEndDate;
}

/// Chronological Agenda view (`Événements`) grouped by uppercase date headers,
/// past items dimmed, and an extensible future pagination button
/// (`05-SPEC-CALENDRIER.md` section 2.5, Honor screenshot `082657`).
class AgendaView extends ConsumerWidget {
  const AgendaView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final uiState = ref.watch(calendarControllerProvider);
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final now = ref.watch(clockProvider).now();
    final today = CalendarDateUtils.stripTime(now);
    final timezoneService = ref.watch(timezoneServiceProvider);
    final deviceTimezoneId =
        ref.watch(deviceTimezoneIdProvider).asData?.value ?? 'UTC';

    final windowStart = CalendarDateUtils.addMonthsClamped(
      today,
      -uiState.agendaMonthsBefore,
    );
    final windowEndExclusive = CalendarDateUtils.addMonthsClamped(
      today,
      uiState.agendaMonthsAfter,
    );
    final windowEndDisplay = DateTime(
      windowEndExclusive.year,
      windowEndExclusive.month,
      windowEndExclusive.day - 1,
    );

    final range = CalendarDateRange(
      start: DateTime.utc(windowStart.year, windowStart.month, windowStart.day),
      end: DateTime.utc(
        windowEndExclusive.year,
        windowEndExclusive.month,
        windowEndExclusive.day,
      ),
    );
    final items =
        ref.watch(calendarItemsForRangeProvider(range)).asData?.value ??
        const <CalendarItem>[];

    // Group items chronologically by their starting calendar day.
    final entries = <_AgendaListEntry>[];
    DateTime? lastDay;
    for (final item in items) {
      final start = CalendarDateUtils.displayStart(
        item,
        settings: settings,
        timezoneService: timezoneService,
        deviceTimezoneId: deviceTimezoneId,
      );
      final day = CalendarDateUtils.stripTime(start);
      if (lastDay == null || !CalendarDateUtils.isSameDay(lastDay, day)) {
        entries.add(_AgendaDateHeaderEntry(day));
        lastDay = day;
      }
      entries.add(_AgendaItemEntry(item));
    }
    entries.add(_AgendaLoadMoreEntry(windowEndDisplay));

    if (items.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.event_note_outlined,
                size: 56,
                color: colors.textTertiary.withValues(alpha: 0.65),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.noEvents,
                style: TextStyle(fontSize: 15, color: colors.textSecondary),
              ),
              const SizedBox(height: 16),
              _AgendaLoadMoreButton(
                windowEndDate: windowEndDisplay,
                locale: locale,
                onPressed: () => ref
                    .read(calendarControllerProvider.notifier)
                    .loadMoreAgenda(),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      key: const ValueKey<String>('calendar_agenda_list'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        8,
        AppSpacing.screenHorizontal,
        96,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return switch (entry) {
          _AgendaDateHeaderEntry(:final date) => Padding(
            padding: EdgeInsets.only(
              top: index == 0 ? 4 : 18,
              bottom: 8,
              left: 4,
            ),
            child: Text(
              CalendarDateUtils.formatAgendaGroupHeader(date, today, locale),
              style: AppTypography.sectionHeader(colors),
            ),
          ),
          _AgendaItemEntry(:final item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CalendarItemCard(
              item: item,
              now: now,
              settings: settings,
              timezoneService: timezoneService,
              deviceTimezoneId: deviceTimezoneId,
              dimPastItems: true,
              onTap: () => openCalendarItemDetail(context, item),
              onToggleTask: (task) => unawaited(
                ref
                    .read(calendarControllerProvider.notifier)
                    .toggleTaskCompleted(task),
              ),
            ),
          ),
          _AgendaLoadMoreEntry(:final windowEndDate) => Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 16),
            child: Center(
              child: _AgendaLoadMoreButton(
                windowEndDate: windowEndDate,
                locale: locale,
                onPressed: () => ref
                    .read(calendarControllerProvider.notifier)
                    .loadMoreAgenda(),
              ),
            ),
          ),
        };
      },
    );
  }
}

class _AgendaLoadMoreButton extends StatelessWidget {
  const _AgendaLoadMoreButton({
    required this.windowEndDate,
    required this.locale,
    required this.onPressed,
  });

  final DateTime windowEndDate;
  final Locale locale;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final formattedDate = CalendarDateUtils.formatLongDate(
      windowEndDate,
      locale,
    );

    return TextButton(
      key: const ValueKey<String>('agenda_load_more_button'),
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: colors.brandPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Text(
        l10n.agendaEventsAfter(formattedDate),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: colors.brandPrimary,
        ),
      ),
    );
  }
}
