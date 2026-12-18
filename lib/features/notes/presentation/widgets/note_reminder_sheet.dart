// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Result emitted by [showNoteReminderSheet].
final class NoteReminderResult {
  const NoteReminderResult({
    required this.reminderAt,
    required this.reminderRrule,
    required this.showInCalendar,
    this.isDeleted = false,
  });

  const NoteReminderResult.deleted({required this.showInCalendar})
    : reminderAt = null,
      reminderRrule = null,
      isDeleted = true;

  final DateTime? reminderAt;
  final String? reminderRrule;
  final bool showInCalendar;
  final bool isDeleted;
}

/// Opens the Honor-styled « Rappel de note » bottom sheet (`08-SPEC-NOTES.md` §3.1).
Future<NoteReminderResult?> showNoteReminderSheet(
  BuildContext context, {
  required DateTime now,
  DateTime? initialReminderAt,
  String? initialRrule,
  bool initialShowInCalendar = true,
}) {
  return showModalBottomSheet<NoteReminderResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => NoteReminderSheet(
      now: now,
      initialReminderAt: initialReminderAt,
      initialRrule: initialRrule,
      initialShowInCalendar: initialReminderAt != null
          ? initialShowInCalendar
          : true,
    ),
  );
}

/// Bottom sheet configuring a note's reminder date/time, optional recurrence,
/// and « Afficher dans le calendrier » toggle (`08-SPEC-NOTES.md` §3.1).
class NoteReminderSheet extends StatefulWidget {
  const NoteReminderSheet({
    super.key,
    required this.now,
    this.initialReminderAt,
    this.initialRrule,
    this.initialShowInCalendar = true,
  });

  final DateTime now;
  final DateTime? initialReminderAt;
  final String? initialRrule;
  final bool initialShowInCalendar;

  @override
  State<NoteReminderSheet> createState() => _NoteReminderSheetState();
}

class _NoteReminderSheetState extends State<NoteReminderSheet> {
  static const List<String?> _rrulePresets = <String?>[
    null,
    'FREQ=DAILY',
    'FREQ=WEEKLY',
    'FREQ=MONTHLY',
    'FREQ=YEARLY',
  ];

  late DateTime _selectedDateTime;
  late String? _selectedRrule;
  late bool _showInCalendar;

  bool get _hasExistingReminder => widget.initialReminderAt != null;

  @override
  void initState() {
    super.initState();
    final localNow = widget.now.toLocal();
    if (widget.initialReminderAt != null) {
      _selectedDateTime = widget.initialReminderAt!.toLocal();
      _showInCalendar = widget.initialShowInCalendar;
    } else {
      final inOneHour = localNow.add(const Duration(hours: 1));
      _selectedDateTime = DateTime(
        inOneHour.year,
        inOneHour.month,
        inOneHour.day,
        inOneHour.hour,
        inOneHour.minute,
      );
      _showInCalendar = true;
    }
    _selectedRrule = _normalizePresetRrule(widget.initialRrule);
  }

  static String? _normalizePresetRrule(String? raw) {
    final trimmed = raw?.trim().toUpperCase();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    if (trimmed.contains('FREQ=DAILY')) {
      return 'FREQ=DAILY';
    }
    if (trimmed.contains('FREQ=WEEKLY')) {
      return 'FREQ=WEEKLY';
    }
    if (trimmed.contains('FREQ=MONTHLY')) {
      return 'FREQ=MONTHLY';
    }
    if (trimmed.contains('FREQ=YEARLY')) {
      return 'FREQ=YEARLY';
    }
    return raw;
  }

  DateTime _shortcutInOneHour() {
    final next = widget.now.toLocal().add(const Duration(hours: 1));
    return DateTime(next.year, next.month, next.day, next.hour, next.minute);
  }

  DateTime _shortcutTonight() {
    final localNow = widget.now.toLocal();
    final tonight = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
      18,
      0,
    );
    if (!tonight.isAfter(localNow)) {
      return DateTime(localNow.year, localNow.month, localNow.day + 1, 18, 0);
    }
    return tonight;
  }

  DateTime _shortcutTomorrowMorning() {
    final localNow = widget.now.toLocal();
    return DateTime(localNow.year, localNow.month, localNow.day + 1, 9, 0);
  }

  DateTime _shortcutNextWeek() {
    final localNow = widget.now.toLocal();
    return DateTime(localNow.year, localNow.month, localNow.day + 7, 9, 0);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _selectedDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _pickCustomDateTime() async {
    await _pickDate();
    if (!mounted) {
      return;
    }
    await _pickTime();
  }

  void _save() {
    Navigator.of(context).pop(
      NoteReminderResult(
        reminderAt: _selectedDateTime.toUtc(),
        reminderRrule: _selectedRrule,
        showInCalendar: _showInCalendar,
      ),
    );
  }

  void _deleteReminder() {
    Navigator.of(context)
        .pop(NoteReminderResult.deleted(showInCalendar: _showInCalendar));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final inOneHour = _shortcutInOneHour();
    final tonight = _shortcutTonight();
    final tomorrowMorning = _shortcutTomorrowMorning();
    final nextWeek = _shortcutNextWeek();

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
            maxHeight: MediaQuery.sizeOf(context).height * 0.86,
          ),
          child: Column(
            key: const ValueKey<String>('note_reminder_sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OkSheetHandle(),
              Text(
                l10n.noteReminderSheetTitle,
                style: AppTypography.cardTitle(colors)
                    .copyWith(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.md),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          _ReminderShortcutChip(
                            chipKey: const ValueKey<String>(
                              'note_reminder_shortcut_1h',
                            ),
                            label: l10n.noteReminderInOneHour,
                            selected: _selectedDateTime == inOneHour,
                            onTap: () =>
                                setState(() => _selectedDateTime = inOneHour),
                          ),
                          _ReminderShortcutChip(
                            chipKey: const ValueKey<String>(
                              'note_reminder_shortcut_tonight',
                            ),
                            label: l10n.noteReminderTonight,
                            selected: _selectedDateTime == tonight,
                            onTap: () =>
                                setState(() => _selectedDateTime = tonight),
                          ),
                          _ReminderShortcutChip(
                            chipKey: const ValueKey<String>(
                              'note_reminder_shortcut_tomorrow',
                            ),
                            label: l10n.noteReminderTomorrowMorning,
                            selected: _selectedDateTime == tomorrowMorning,
                            onTap: () => setState(
                              () => _selectedDateTime = tomorrowMorning,
                            ),
                          ),
                          _ReminderShortcutChip(
                            chipKey: const ValueKey<String>(
                              'note_reminder_shortcut_next_week',
                            ),
                            label: l10n.noteReminderNextWeek,
                            selected: _selectedDateTime == nextWeek,
                            onTap: () =>
                                setState(() => _selectedDateTime = nextWeek),
                          ),
                          ActionChip(
                            key: const ValueKey<String>(
                              'note_reminder_shortcut_custom',
                            ),
                            avatar: Icon(
                              Icons.edit_calendar_outlined,
                              size: 16,
                              color: colors.brandPrimary,
                            ),
                            label: Text(l10n.noteReminderCustomDateTime),
                            onPressed: _pickCustomDateTime,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Material(
                        color: colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: <Widget>[
                            ListTile(
                              key: const ValueKey<String>(
                                'note_reminder_date_button',
                              ),
                              leading: Icon(
                                Icons.calendar_today_outlined,
                                size: 20,
                                color: colors.textSecondary,
                              ),
                              title: Text(
                                l10n.noteReminderDateLabel,
                                style: AppTypography.body(colors),
                              ),
                              trailing: Text(
                                CalendarDateUtils.formatLongDate(
                                  _selectedDateTime,
                                  locale,
                                ),
                                style: AppTypography.body(colors).copyWith(
                                  color: colors.brandPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: _pickDate,
                            ),
                            Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: colors.divider,
                            ),
                            ListTile(
                              key: const ValueKey<String>(
                                'note_reminder_time_button',
                              ),
                              leading: Icon(
                                Icons.access_time_rounded,
                                size: 20,
                                color: colors.textSecondary,
                              ),
                              title: Text(
                                l10n.noteReminderTimeLabel,
                                style: AppTypography.body(colors),
                              ),
                              trailing: Text(
                                CalendarDateUtils.formatTime(_selectedDateTime),
                                style: AppTypography.body(colors).copyWith(
                                  color: colors.brandPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: _pickTime,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.eventRecurrenceLabel,
                        style: AppTypography.sectionHeader(colors),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final preset in _rrulePresets)
                            ChoiceChip(
                              key: ValueKey<String>(
                                'note_reminder_rrule_${preset ?? 'never'}',
                              ),
                              label: Text(_rruleLabel(context, preset)),
                              selected: _selectedRrule == preset,
                              onSelected: (_) =>
                                  setState(() => _selectedRrule = preset),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Material(
                        color: colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: SwitchListTile(
                          key: const ValueKey<String>(
                            'note_show_in_calendar_switch',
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  if (_hasExistingReminder) ...<Widget>[
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey<String>(
                          'note_reminder_delete_button',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.danger,
                          side: BorderSide(color: colors.danger),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                        onPressed: _deleteReminder,
                        child: Text(l10n.eventRemoveReminder),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey<String>('note_reminder_save_button'),
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.brandPrimary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                      onPressed: _save,
                      child: Text(l10n.actionSave),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _rruleLabel(BuildContext context, String? rrule) {
    final l10n = context.l10n;
    return switch (rrule) {
      null => l10n.recurrenceNever,
      'FREQ=DAILY' => l10n.recurrenceDaily,
      'FREQ=WEEKLY' => l10n.recurrenceWeekly,
      'FREQ=MONTHLY' => l10n.recurrenceMonthly,
      'FREQ=YEARLY' => l10n.recurrenceYearly,
      _ => CalendarDateUtils.humanizeRrule(rrule, l10n) ?? rrule,
    };
  }
}

class _ReminderShortcutChip extends StatelessWidget {
  const _ReminderShortcutChip({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key chipKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      key: chipKey,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
