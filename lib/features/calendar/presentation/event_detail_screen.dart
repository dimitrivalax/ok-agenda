// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_grouped_card.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/event_detail_providers.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/event_form_pickers.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Complete event detail screen (`/calendar/event/:id`, `05-SPEC-CALENDRIER.md` section 4).
class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({
    super.key,
    required this.eventId,
    this.occurrenceStart,
  });

  final String eventId;
  final DateTime? occurrenceStart;

  Future<void> _handleEdit(BuildContext context, CalendarEvent event) async {
    final basePath = '/event/${Uri.encodeComponent(event.id)}/edit';
    final uri = event.isRecurring && occurrenceStart != null
        ? Uri(
            path: basePath,
            queryParameters: <String, String>{
              'occurrence': occurrenceStart!.toUtc().toIso8601String(),
            },
          ).toString()
        : basePath;
    await context.push(uri);
  }

  Future<void> _handleDuplicate(
    BuildContext context,
    WidgetRef ref,
    CalendarEvent event,
  ) async {
    await ref.read(eventDetailActionsProvider.notifier).duplicateEvent(event);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.eventDuplicatedMessage)),
      );
    }
  }

  Future<void> _handleToggleIgnore(
    BuildContext context,
    WidgetRef ref,
    CalendarEvent event,
  ) async {
    await ref.read(eventDetailActionsProvider.notifier).toggleIgnored(event);
  }

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    CalendarEvent event,
  ) async {
    final l10n = context.l10n;
    RecurrenceEditScope? chosenScope;

    if (event.isRecurring) {
      chosenScope = await showRecurrenceScopeDialog(context, isDelete: true);
      if (chosenScope == null || !context.mounted) {
        return;
      }
    } else {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.eventDeleteConfirmTitle),
          content: Text(l10n.eventDeleteConfirmMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.actionCancel),
            ),
            TextButton(
              key: const ValueKey<String>('event_delete_confirm_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                l10n.actionDelete,
                style: TextStyle(color: context.okColors.danger),
              ),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) {
        return;
      }
      chosenScope = RecurrenceEditScope.allEvents;
    }

    await ref
        .read(eventDetailActionsProvider.notifier)
        .deleteEvent(
          event,
          scope: chosenScope,
          occurrenceStart: occurrenceStart ?? event.startAt,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.eventDeletedMessage)));
      context.pop();
    }
  }

  Future<void> _copyLocation(BuildContext context, String location) async {
    await Clipboard.setData(ClipboardData(text: location));
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.eventLocationCopied)));
    }
  }

  void _openImageViewer(BuildContext context, String imagePath) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (dialogContext) =>
          _FullScreenImageZoomDialog(imagePath: imagePath),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final eventAsync = ref.watch(eventDetailProvider(eventId));
    final calendars =
        ref.watch(calendarAccountsProvider).asData?.value ??
        const <CalendarAccount>[];
    final linkedNotes =
        ref.watch(linkedNotesForEventProvider(eventId)).asData?.value ??
        const <LinkedEventNote>[];
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final deviceTimezoneId =
        ref.watch(deviceTimezoneIdProvider).asData?.value ?? 'UTC';
    final tzService = ref.watch(timezoneServiceProvider);
    final nowUtc = ref.watch(clockProvider).now().toUtc();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          l10n.eventDetailTitle,
          style: AppTypography.cardTitle(colors)
              .copyWith(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: eventAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text(l10n.eventNotFound, style: AppTypography.body(colors)),
        ),
        data: (event) {
          if (event == null) {
            return Center(
              child: Text(
                l10n.eventNotFound,
                style: AppTypography.body(colors),
              ),
            );
          }

          CalendarAccount? calendar;
          for (final cal in calendars) {
            if (cal.id == event.calendarId) {
              calendar = cal;
              break;
            }
          }

          final occStart = occurrenceStart ?? event.startAt;
          final occEnd = occurrenceStart != null
              ? occStart.add(event.duration)
              : event.endAt;
          final displayRange = tzService.projectEventRange(
            event,
            occurrenceStartAt: occStart,
            occurrenceEndAt: occEnd,
            lockTimezone: settings.lockTimezone,
            lockedTimezoneId: settings.lockedTimezoneId,
            deviceTimezoneId: settings.lockTimezone
                ? deviceTimezoneId
                : event.timezoneId,
          );

          final hasDescription =
              event.description != null && event.description!.trim().isNotEmpty;
          final hasImage =
              event.imagePath != null && event.imagePath!.trim().isNotEmpty;

          return Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  key: const ValueKey<String>('event_detail_scroll'),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.xs,
                    AppSpacing.screenHorizontal,
                    AppSpacing.xl,
                  ),
                  children: <Widget>[
                    _EventHeroCard(
                      event: event,
                      calendar: calendar,
                      displayStart: displayRange.start,
                      displayEnd: displayRange.end,
                      timezoneLabel: formatTimezoneLabel(
                        displayRange.timezoneId,
                        tzService,
                        nowUtc,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.cardGap),
                    _EventMetadataCard(
                      event: event,
                      onCopyLocation: (loc) => _copyLocation(context, loc),
                    ),
                    if (hasDescription || hasImage) ...<Widget>[
                      const SizedBox(height: AppSpacing.cardGap),
                      _EventDescriptionImageCard(
                        description: event.description,
                        imagePath: event.imagePath,
                        onImageTap: hasImage
                            ? () => _openImageViewer(context, event.imagePath!)
                            : null,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.cardGap),
                    _LinkedNotesCard(
                      eventId: event.id,
                      notes: linkedNotes,
                      onAddLinkedNote: () {
                        final uri = Uri(
                          path: '/notes/new',
                          queryParameters: <String, String>{
                            'linkedEventId': event.id,
                          },
                        );
                        context.push(uri.toString());
                      },
                      onOpenNote: (noteId) =>
                          context.push('/notes/${Uri.encodeComponent(noteId)}'),
                    ),
                  ],
                ),
              ),
              _EventDetailBottomBar(
                isIgnored: event.isIgnored,
                onEdit: () => _handleEdit(context, event),
                onDuplicate: () => _handleDuplicate(context, ref, event),
                onToggleIgnore: () => _handleToggleIgnore(context, ref, event),
                onDelete: () => _handleDelete(context, ref, event),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EventHeroCard extends StatelessWidget {
  const _EventHeroCard({
    required this.event,
    required this.calendar,
    required this.displayStart,
    required this.displayEnd,
    required this.timezoneLabel,
  });

  final CalendarEvent event;
  final CalendarAccount? calendar;
  final DateTime displayStart;
  final DateTime displayEnd;
  final String timezoneLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);

    final calColor = Color(calendar?.colorHex ?? 0xFF2F7CF6);
    final calName = calendar?.name ?? 'Mon agenda';

    final (typeIcon, typeLabel) = switch (event.eventType) {
      CalendarEventType.birthday => (
        Icons.cake_outlined,
        l10n.eventTypeBirthday,
      ),
      CalendarEventType.importantDay => (
        Icons.star_rounded,
        l10n.eventTypeImportant,
      ),
      CalendarEventType.defaultEvent => (
        Icons.event_outlined,
        l10n.eventTypeDefault,
      ),
    };

    final displayTitle = (event.emoji != null && event.emoji!.isNotEmpty)
        ? '${event.emoji} ${event.title}'
        : event.title;

    final DateTime inclusiveEndDay;
    if (event.isAllDay &&
        displayEnd.hour == 0 &&
        displayEnd.minute == 0 &&
        displayEnd.second == 0 &&
        CalendarDateUtils.stripTime(displayEnd)
            .isAfter(CalendarDateUtils.stripTime(displayStart))) {
      inclusiveEndDay = DateTime(
        displayEnd.year,
        displayEnd.month,
        displayEnd.day - 1,
      );
    } else {
      inclusiveEndDay = displayEnd;
    }

    final sameDay = CalendarDateUtils.isSameDay(displayStart, inclusiveEndDay);
    final dateText = sameDay
        ? CalendarDateUtils.formatLongDate(displayStart, locale)
        : '${CalendarDateUtils.formatLongDate(displayStart, locale)} → '
              '${CalendarDateUtils.formatLongDate(inclusiveEndDay, locale)}';
    final timeText = event.isAllDay
        ? l10n.allDay
        : CalendarDateUtils.formatTimeRange(displayStart, displayEnd);

    return OkGroupedCard(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingHorizontal),
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.brandPrimaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(typeIcon, size: 14, color: colors.brandPrimary),
                      const SizedBox(width: 5),
                      Text(
                        typeLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.brandPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: calColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(calName, style: AppTypography.caption(colors)),
                    ],
                  ),
                ),
                if (event.isIgnored)
                  Container(
                    key: const ValueKey<String>('event_detail_ignored_badge'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      l10n.eventIgnoredLabel,
                      style: AppTypography.caption(colors),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              displayTitle,
              style: AppTypography.pageTitle(colors).copyWith(
                decoration: event.isIgnored ? TextDecoration.lineThrough : null,
                color: event.isIgnored
                    ? colors.textSecondary
                    : colors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '$dateText · $timeText',
                        style: AppTypography.body(colors),
                      ),
                      if (!event.isAllDay) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          timezoneLabel,
                          style: AppTypography.caption(colors),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (event.isRecurring) ...<Widget>[
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.repeat_rounded,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      humanizeDetailedRrule(event.rrule, locale, l10n),
                      style: AppTypography.body(colors),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _EventMetadataCard extends StatelessWidget {
  const _EventMetadataCard({required this.event, required this.onCopyLocation});

  final CalendarEvent event;
  final ValueChanged<String> onCopyLocation;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final rows = <Widget>[];

    if (event.location != null && event.location!.trim().isNotEmpty) {
      final location = event.location!.trim();
      rows.add(
        InkWell(
          key: const ValueKey<String>('event_detail_location_tile'),
          onTap: () => onCopyLocation(location),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPaddingHorizontal,
              vertical: AppSpacing.cardPaddingVertical,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.location_on_outlined,
                  size: 20,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(location, style: AppTypography.body(colors)),
                ),
                const SizedBox(width: 8),
                Icon(Icons.copy_rounded, size: 16, color: colors.textTertiary),
              ],
            ),
          ),
        ),
      );
    }

    // Priority row
    final priorityColor = priorityAccentColor(event.priority, colors);
    rows.add(
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPaddingHorizontal,
          vertical: AppSpacing.cardPaddingVertical,
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.flag_outlined, size: 20, color: colors.textSecondary),
            const SizedBox(width: 12),
            Text(l10n.eventPriorityLabel, style: AppTypography.body(colors)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: priorityColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: priorityColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    formatEventPriority(event.priority, l10n),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: priorityColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // Reminders row
    rows.add(
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPaddingHorizontal,
          vertical: AppSpacing.cardPaddingVertical,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.notifications_none_rounded,
              size: 20,
              color: colors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: event.reminders.isEmpty
                  ? Text(
                      l10n.eventNoReminders,
                      style: AppTypography.body(colors)
                          .copyWith(color: colors.textSecondary),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: event.reminders
                          .map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                formatReminderOffset(r.minutesBefore, l10n),
                                style: AppTypography.body(colors),
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );

    // Attendees row
    if (event.attendees.isNotEmpty) {
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: AppSpacing.cardPaddingVertical,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.people_outline_rounded,
                size: 20,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: event.attendees.map((attendee) {
                    final hasName =
                        attendee.name != null &&
                        attendee.name!.trim().isNotEmpty;
                    final title = hasName
                        ? attendee.name!
                        : (attendee.email ?? '');
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(title, style: AppTypography.body(colors)),
                          if (hasName &&
                              attendee.email != null &&
                              attendee.email!.isNotEmpty)
                            Text(
                              attendee.email!,
                              style: AppTypography.caption(colors),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return OkGroupedCard(children: rows);
  }
}

class _EventDescriptionImageCard extends StatelessWidget {
  const _EventDescriptionImageCard({
    required this.description,
    required this.imagePath,
    required this.onImageTap,
  });

  final String? description;
  final String? imagePath;
  final VoidCallback? onImageTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final rows = <Widget>[];

    if (description != null && description!.trim().isNotEmpty) {
      rows.add(
        Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPaddingHorizontal),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.notes_rounded, size: 20, color: colors.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: SelectableText(
                  description!.trim(),
                  style: AppTypography.body(colors),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (imagePath != null && imagePath!.trim().isNotEmpty) {
      rows.add(
        Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPaddingHorizontal),
          child: Semantics(
            button: true,
            label: l10n.eventAttachmentZoomSemantic,
            child: InkWell(
              key: const ValueKey<String>('event_detail_image'),
              borderRadius: BorderRadius.circular(14),
              onTap: onImageTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(
                  File(imagePath!),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 110,
                    width: double.infinity,
                    color: colors.surfaceVariant,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.broken_image_outlined,
                          color: colors.textTertiary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.eventImageLoadError,
                          style: AppTypography.caption(colors),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return OkGroupedCard(children: rows);
  }
}

class _LinkedNotesCard extends StatelessWidget {
  const _LinkedNotesCard({
    required this.eventId,
    required this.notes,
    required this.onAddLinkedNote,
    required this.onOpenNote,
  });

  final String eventId;
  final List<LinkedEventNote> notes;
  final VoidCallback onAddLinkedNote;
  final ValueChanged<String> onOpenNote;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    final rows = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.cardPaddingHorizontal,
          AppSpacing.cardPaddingVertical,
          AppSpacing.cardPaddingHorizontal,
          AppSpacing.sm,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.sticky_note_2_outlined,
              size: 20,
              color: colors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.eventLinkedNotesTitle,
                style: AppTypography.cardTitle(colors),
              ),
            ),
          ],
        ),
      ),
      if (notes.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.cardPaddingHorizontal,
            AppSpacing.xs,
            AppSpacing.cardPaddingHorizontal,
            AppSpacing.md,
          ),
          child: Text(
            l10n.eventNoLinkedNotes,
            style: AppTypography.caption(colors),
          ),
        )
      else
        for (final note in notes)
          InkWell(
            key: ValueKey<String>('event_detail_linked_note_${note.id}'),
            onTap: () => onOpenNote(note.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.cardPaddingHorizontal,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          note.title.trim().isNotEmpty
                              ? note.title.trim()
                              : l10n.notesUntitled,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(colors)
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                        if (note.plainText.trim().isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            note.plainText.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(colors),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    note.isPinned
                        ? Icons.push_pin_rounded
                        : Icons.chevron_right_rounded,
                    size: 18,
                    color: note.isPinned
                        ? colors.brandPrimary
                        : colors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
      InkWell(
        key: const ValueKey<String>('event_detail_add_note_button'),
        onTap: onAddLinkedNote,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: AppSpacing.cardPaddingVertical,
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.add_rounded, size: 20, color: colors.brandPrimary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.eventAddLinkedNote,
                  style: AppTypography.body(colors).copyWith(
                    color: colors.brandPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ];

    return OkGroupedCard(
      key: const ValueKey<String>('event_detail_linked_notes_card'),
      children: rows,
    );
  }
}

class _EventDetailBottomBar extends StatelessWidget {
  const _EventDetailBottomBar({
    required this.isIgnored,
    required this.onEdit,
    required this.onDuplicate,
    required this.onToggleIgnore,
    required this.onDelete,
  });

  final bool isIgnored;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onToggleIgnore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.divider, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _DetailActionButton(
                  buttonKey: const ValueKey<String>('event_detail_edit_button'),
                  icon: Icons.edit_outlined,
                  label: l10n.actionEdit,
                  color: colors.textPrimary,
                  onTap: onEdit,
                ),
              ),
              Expanded(
                child: _DetailActionButton(
                  buttonKey: const ValueKey<String>(
                    'event_detail_duplicate_button',
                  ),
                  icon: Icons.copy_outlined,
                  label: l10n.actionDuplicate,
                  color: colors.textPrimary,
                  onTap: onDuplicate,
                ),
              ),
              Expanded(
                child: _DetailActionButton(
                  buttonKey: const ValueKey<String>(
                    'event_detail_ignore_button',
                  ),
                  icon: isIgnored
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  label: isIgnored ? l10n.actionUnignore : l10n.actionIgnore,
                  color: colors.textPrimary,
                  onTap: onToggleIgnore,
                ),
              ),
              Expanded(
                child: _DetailActionButton(
                  buttonKey: const ValueKey<String>(
                    'event_detail_delete_button',
                  ),
                  icon: Icons.delete_outline_rounded,
                  label: l10n.actionDelete,
                  color: colors.danger,
                  onTap: onDelete,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailActionButton extends StatelessWidget {
  const _DetailActionButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final Key buttonKey;
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        key: buttonKey,
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 22, color: color),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FullScreenImageZoomDialog extends StatelessWidget {
  const _FullScreenImageZoomDialog({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: InteractiveViewer(
              key: const ValueKey<String>('event_detail_image_zoom_viewer'),
              minScale: 0.8,
              maxScale: 5.0,
              child: Center(
                child: Image.file(
                  File(imagePath),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Text(
                    l10n.eventImageLoadError,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  key: const ValueKey<String>('event_detail_image_zoom_close'),
                  tooltip: l10n.actionClose,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
