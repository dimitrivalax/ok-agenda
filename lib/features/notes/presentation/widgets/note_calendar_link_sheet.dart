// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_segmented_pill.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Result emitted by [showNoteCalendarLinkSheet].
final class NoteCalendarLinkResult {
  const NoteCalendarLinkResult({
    this.linkedEventId,
    this.linkedDate,
    required this.showInCalendar,
    this.isRemoved = false,
  });

  const NoteCalendarLinkResult.removed({required this.showInCalendar})
    : linkedEventId = null,
      linkedDate = null,
      isRemoved = true;

  final String? linkedEventId;
  final DateTime? linkedDate;
  final bool showInCalendar;
  final bool isRemoved;
}

enum _LinkTab { event, date }

/// Opens the « Lien avec le calendrier » sheet letting the user attach a note
/// to a specific calendar event (`linked_event_id`) or calendar date (`linked_date`)
/// (`08-SPEC-NOTES.md` §3.4).
Future<NoteCalendarLinkResult?> showNoteCalendarLinkSheet(
  BuildContext context, {
  required DateTime now,
  String? initialLinkedEventId,
  DateTime? initialLinkedDate,
  bool initialShowInCalendar = true,
}) {
  return showModalBottomSheet<NoteCalendarLinkResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => NoteCalendarLinkSheet(
      now: now,
      initialLinkedEventId: initialLinkedEventId,
      initialLinkedDate: initialLinkedDate,
      initialShowInCalendar: initialShowInCalendar,
    ),
  );
}

/// Bottom sheet allowing a note to be linked to an event or a date.
class NoteCalendarLinkSheet extends ConsumerStatefulWidget {
  const NoteCalendarLinkSheet({
    super.key,
    required this.now,
    this.initialLinkedEventId,
    this.initialLinkedDate,
    this.initialShowInCalendar = true,
  });

  final DateTime now;
  final String? initialLinkedEventId;
  final DateTime? initialLinkedDate;
  final bool initialShowInCalendar;

  @override
  ConsumerState<NoteCalendarLinkSheet> createState() =>
      _NoteCalendarLinkSheetState();
}

class _NoteCalendarLinkSheetState extends ConsumerState<NoteCalendarLinkSheet> {
  final TextEditingController _searchController = TextEditingController();
  late _LinkTab _activeTab;
  late DateTime _selectedDate;
  late bool _showInCalendar;
  late Stream<List<CalendarEvent>> _eventsStream;

  bool get _hasExistingLink =>
      (widget.initialLinkedEventId != null &&
          widget.initialLinkedEventId!.isNotEmpty) ||
      widget.initialLinkedDate != null;

  @override
  void initState() {
    super.initState();
    _activeTab =
        widget.initialLinkedDate != null &&
            (widget.initialLinkedEventId == null ||
                widget.initialLinkedEventId!.isEmpty)
        ? _LinkTab.date
        : _LinkTab.event;
    final initialDay = (widget.initialLinkedDate ?? widget.now).toLocal();
    _selectedDate = DateTime(initialDay.year, initialDay.month, initialDay.day);
    _showInCalendar = widget.initialShowInCalendar;

    final nowUtc = widget.now.toUtc();
    _eventsStream = ref
        .read(calendarRepositoryProvider)
        .watchEventsInRange(
          nowUtc.subtract(const Duration(days: 90)),
          nowUtc.add(const Duration(days: 365)),
        );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  void _selectEvent(CalendarEvent event) {
    Navigator.of(context).pop(
      NoteCalendarLinkResult(
        linkedEventId: event.id,
        linkedDate: null,
        showInCalendar: _showInCalendar,
      ),
    );
  }

  void _saveDateLink() {
    Navigator.of(context).pop(
      NoteCalendarLinkResult(
        linkedEventId: null,
        linkedDate: DateTime.utc(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
        ),
        showInCalendar: _showInCalendar,
      ),
    );
  }

  void _removeLink() {
    Navigator.of(context)
        .pop(NoteCalendarLinkResult.removed(showInCalendar: _showInCalendar));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final query = _searchController.text.trim().toLowerCase();

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          AppSpacing.lg + bottomInset,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          child: Column(
            key: const ValueKey<String>('note_calendar_link_sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OkSheetHandle(),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.noteLinkCalendarTitle,
                      style: AppTypography.cardTitle(colors)
                          .copyWith(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (_hasExistingLink)
                    TextButton(
                      key: const ValueKey<String>('note_link_remove_button'),
                      onPressed: _removeLink,
                      child: Text(
                        l10n.noteLinkRemove,
                        style: TextStyle(color: colors.danger),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              OkSegmentedPill<_LinkTab>(
                selectedValue: _activeTab,
                onChanged: (tab) => setState(() => _activeTab = tab),
                options: <OkSegmentOption<_LinkTab>>[
                  OkSegmentOption<_LinkTab>(
                    key: const ValueKey<String>('note_link_tab_event'),
                    value: _LinkTab.event,
                    label: l10n.noteLinkToEventTab,
                  ),
                  OkSegmentOption<_LinkTab>(
                    key: const ValueKey<String>('note_link_tab_date'),
                    value: _LinkTab.date,
                    label: l10n.noteLinkToDateTab,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (_activeTab == _LinkTab.event) ...<Widget>[
                TextField(
                  key: const ValueKey<String>('note_link_event_search'),
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.noteLinkSearchEventHint,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: colors.textSecondary,
                    ),
                    filled: true,
                    fillColor: colors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Flexible(
                  child: StreamBuilder<List<CalendarEvent>>(
                    stream: _eventsStream,
                    builder: (context, snapshot) {
                      final allEvents =
                          snapshot.data ?? const <CalendarEvent>[];
                      final filtered = query.isEmpty
                          ? allEvents
                          : allEvents.where((event) {
                              final haystack =
                                  '${event.title} ${event.location ?? ''}'
                                      .toLowerCase();
                              return haystack.contains(query);
                            }).toList();

                      if (filtered.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Text(
                              l10n.noteLinkNoEvents,
                              style: AppTypography.body(colors)
                                  .copyWith(color: colors.textSecondary),
                            ),
                          ),
                        );
                      }

                      return ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: colors.divider),
                        itemBuilder: (context, index) {
                          final event = filtered[index];
                          final isSelected =
                              event.id == widget.initialLinkedEventId;
                          final startLocal = event.startAt.toLocal();
                          final dateLabel = CalendarDateUtils.formatLongDate(
                            startLocal,
                            locale,
                          );
                          final subtitle = event.isAllDay
                              ? '$dateLabel · ${l10n.allDay}'
                              : '$dateLabel · ${CalendarDateUtils.formatTime(startLocal)}';
                          final displayTitle =
                              event.emoji != null && event.emoji!.isNotEmpty
                              ? '${event.emoji} ${event.title}'
                              : event.title;
                          return ListTile(
                            key: ValueKey<String>(
                              'note_link_event_option_${event.id}',
                            ),
                            leading: Icon(
                              Icons.event_outlined,
                              color: isSelected
                                  ? colors.brandPrimary
                                  : colors.textSecondary,
                            ),
                            title: Text(
                              displayTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body(colors).copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              subtitle,
                              style: AppTypography.caption(colors),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_rounded,
                                    color: colors.brandPrimary,
                                  )
                                : null,
                            onTap: () => _selectEvent(event),
                          );
                        },
                      );
                    },
                  ),
                ),
              ] else ...<Widget>[
                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    key: const ValueKey<String>('note_link_date_picker_button'),
                    leading: Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                      color: colors.textSecondary,
                    ),
                    title: Text(
                      l10n.noteLinkPickDate,
                      style: AppTypography.body(colors),
                    ),
                    trailing: Text(
                      CalendarDateUtils.formatLongDate(_selectedDate, locale),
                      style: AppTypography.body(colors).copyWith(
                        color: colors.brandPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SwitchListTile(
                    key: const ValueKey<String>(
                      'note_link_show_in_calendar_switch',
                    ),
                    value: _showInCalendar,
                    activeThumbColor: Colors.white,
                    activeTrackColor: colors.brandPrimary,
                    title: Text(
                      l10n.noteShowInCalendarLabel,
                      style: AppTypography.body(colors)
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      l10n.noteShowInCalendarSubtitle,
                      style: AppTypography.caption(colors),
                    ),
                    onChanged: (value) =>
                        setState(() => _showInCalendar = value),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  key: const ValueKey<String>('note_link_date_save_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.brandPrimary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  onPressed: _saveDateLink,
                  child: Text(l10n.actionSave),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
