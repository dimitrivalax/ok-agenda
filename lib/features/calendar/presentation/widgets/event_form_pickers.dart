// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/storage/image_picker_gateway.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_controller.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';
import 'package:timezone/timezone.dart' as tz;

/// Curated contextual emoji palette for calendar events.
const List<String> kEventEmojiPalette = <String>[
  '🎉',
  '🎂',
  '⭐',
  '📅',
  '💼',
  '📞',
  '🍽️',
  '☕',
  '✈️',
  '🚗',
  '🏥',
  '🏋️',
  '🎵',
  '🎬',
  '📚',
  '💡',
  '🏠',
  '❤️',
  '🎁',
  '🌿',
  '⚽',
  '🎓',
  '🛒',
  '🔔',
];

/// Standard reminder offsets in minutes (`05-SPEC-CALENDRIER.md` section 3.2).
const List<int> kReminderPresetMinutes = <int>[0, 5, 10, 15, 30, 60, 1440];

/// Formats a reminder offset in minutes into a localized human-readable label.
String formatReminderOffset(int minutesBefore, AppLocalizations l10n) {
  if (minutesBefore <= 0) {
    return l10n.reminderAtTime;
  }
  if (minutesBefore % 1440 == 0) {
    return l10n.reminderDaysBefore(minutesBefore ~/ 1440);
  }
  if (minutesBefore % 60 == 0) {
    return l10n.reminderHoursBefore(minutesBefore ~/ 60);
  }
  return l10n.reminderMinutesBefore(minutesBefore);
}

/// Formats an IANA timezone identifier with its current GMT offset (e.g. `GMT+1:00 Europe/Paris`).
String formatTimezoneLabel(
  String timezoneId,
  TimezoneService timezoneService,
  DateTime referenceUtc,
) {
  final location = timezoneService.resolveLocation(timezoneId);
  final tzTime = tz.TZDateTime.from(referenceUtc.toUtc(), location);
  final offset = tzTime.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final absMinutes = offset.inMinutes.abs();
  final hours = absMinutes ~/ 60;
  final minutes = (absMinutes % 60).toString().padLeft(2, '0');
  return 'GMT$sign$hours:$minutes $timezoneId';
}

/// Produces a complete localized summary of an RFC 5545 RRULE (including weekdays, count, until).
String humanizeDetailedRrule(
  String? rrule,
  Locale locale,
  AppLocalizations l10n,
) {
  final spec = RruleSpec.tryParse(rrule);
  if (spec == null) {
    return l10n.recurrenceNever;
  }
  final base = CalendarDateUtils.humanizeRrule(rrule, l10n) ?? '';
  final details = <String>[base];

  if (spec.frequency == RruleFrequency.weekly && spec.byDay.isNotEmpty) {
    final dayLabels = spec.byDay
        .map((d) => CalendarDateUtils.formatWeekdayShort(d.weekday, locale))
        .join(', ');
    details.add('($dayLabels)');
  }
  if (spec.count != null) {
    details.add('· ${l10n.recurrenceOccurrencesCount(spec.count!)}');
  } else if (spec.until != null) {
    final formatted = CalendarDateUtils.formatLongDate(
      spec.until!.toLocal(),
      locale,
    );
    details.add('· ${l10n.recurrenceUntilDate(formatted)}');
  }
  return details.join(' ');
}

/// Localized label for an [EventPriority].
String formatEventPriority(EventPriority priority, AppLocalizations l10n) {
  return switch (priority) {
    EventPriority.low => l10n.priorityLow,
    EventPriority.medium => l10n.priorityMedium,
    EventPriority.high => l10n.priorityHigh,
  };
}

/// Semantic accent color for an [EventPriority].
Color priorityAccentColor(EventPriority priority, AppColors colors) {
  return switch (priority) {
    EventPriority.low => colors.textSecondary,
    EventPriority.medium => colors.warning,
    EventPriority.high => colors.danger,
  };
}

/// Sentinel returned by [showEmojiPickerSheet] when clearing the selected emoji.
const String kClearEmojiSentinel = '__clear__';

/// Opens a compact bottom sheet to choose or clear an event emoji.
Future<String?> showEmojiPickerSheet(
  BuildContext context, {
  String? currentEmoji,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => _EmojiPickerSheet(currentEmoji: currentEmoji),
  );
}

class _EmojiPickerSheet extends StatelessWidget {
  const _EmojiPickerSheet({this.currentEmoji});

  final String? currentEmoji;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const OkSheetHandle(),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.eventSelectEmoji,
                    style: AppTypography.cardTitle(colors),
                  ),
                ),
                if (currentEmoji != null && currentEmoji!.isNotEmpty)
                  TextButton(
                    key: const ValueKey<String>('emoji_clear_button'),
                    onPressed: () =>
                        Navigator.of(context).pop(kClearEmojiSentinel),
                    child: Text(
                      l10n.eventClearEmoji,
                      style: TextStyle(color: colors.brandPrimary),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: kEventEmojiPalette.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                final emoji = kEventEmojiPalette[index];
                final isSelected = emoji == currentEmoji;
                return Material(
                  color: isSelected
                      ? colors.brandPrimaryContainer
                      : colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: ValueKey<String>('emoji_option_$index'),
                    onTap: () => Navigator.of(context).pop(emoji),
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 24)),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Sentinel returned by [showRecurrencePickerSheet] when selecting `Jamais`.
const String kClearRruleSentinel = '__none__';

/// Opens the recurrence selector sheet (`Jamais`, presets, or `Personnalisée…`).
Future<String?> showRecurrencePickerSheet(
  BuildContext context, {
  String? currentRrule,
  required DateTime anchorDate,
  required int firstDayOfWeek,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => _RecurrencePickerSheet(
      currentRrule: currentRrule,
      anchorDate: anchorDate,
      firstDayOfWeek: firstDayOfWeek,
    ),
  );
}

class _RecurrencePickerSheet extends StatelessWidget {
  const _RecurrencePickerSheet({
    required this.currentRrule,
    required this.anchorDate,
    required this.firstDayOfWeek,
  });

  final String? currentRrule;
  final DateTime anchorDate;
  final int firstDayOfWeek;

  Future<void> _openCustomBuilder(BuildContext context) async {
    final customRrule = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.okColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (customContext) => _CustomRruleSheet(
        initialRrule: currentRrule,
        anchorDate: anchorDate,
        firstDayOfWeek: firstDayOfWeek,
      ),
    );
    if (!context.mounted) {
      return;
    }
    if (customRrule != null) {
      Navigator.of(context).pop(customRrule);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final normalized = currentRrule?.trim().toUpperCase();

    final presets = <({String key, String label, String value})>[
      (
        key: 'recurrence_option_none',
        label: l10n.recurrenceNever,
        value: kClearRruleSentinel,
      ),
      (
        key: 'recurrence_option_daily',
        label: l10n.recurrenceDaily,
        value: 'FREQ=DAILY',
      ),
      (
        key: 'recurrence_option_weekly',
        label: l10n.recurrenceWeekly,
        value: 'FREQ=WEEKLY',
      ),
      (
        key: 'recurrence_option_monthly',
        label: l10n.recurrenceMonthly,
        value: 'FREQ=MONTHLY',
      ),
      (
        key: 'recurrence_option_yearly',
        label: l10n.recurrenceYearly,
        value: 'FREQ=YEARLY',
      ),
    ];

    final isCustom =
        normalized != null &&
        normalized.isNotEmpty &&
        !presets.any((p) => p.value == normalized);

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const OkSheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: AppSpacing.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.eventRecurrenceLabel,
                style: AppTypography.cardTitle(colors),
              ),
            ),
          ),
          for (final preset in presets)
            ListTile(
              key: ValueKey<String>(preset.key),
              title: Text(preset.label, style: AppTypography.body(colors)),
              trailing:
                  (preset.value == kClearRruleSentinel &&
                          (normalized == null || normalized.isEmpty)) ||
                      preset.value == normalized
                  ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                  : null,
              onTap: () => Navigator.of(context).pop(preset.value),
            ),
          ListTile(
            key: const ValueKey<String>('recurrence_option_custom'),
            title: Text(
              l10n.recurrenceCustom,
              style: AppTypography.body(colors).copyWith(
                color: colors.brandPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: isCustom
                ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                : Icon(Icons.chevron_right_rounded, color: colors.textTertiary),
            onTap: () => _openCustomBuilder(context),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

enum _CustomRecurrenceEndType { never, onDate, afterCount }

class _CustomRruleSheet extends StatefulWidget {
  const _CustomRruleSheet({
    required this.initialRrule,
    required this.anchorDate,
    required this.firstDayOfWeek,
  });

  final String? initialRrule;
  final DateTime anchorDate;
  final int firstDayOfWeek;

  @override
  State<_CustomRruleSheet> createState() => _CustomRruleSheetState();
}

class _CustomRruleSheetState extends State<_CustomRruleSheet> {
  late RruleFrequency _frequency;
  late int _interval;
  late Set<int> _selectedWeekdays;
  late _CustomRecurrenceEndType _endType;
  late DateTime _untilDate;
  late int _count;

  @override
  void initState() {
    super.initState();
    final parsed = RruleSpec.tryParse(widget.initialRrule);
    _frequency = parsed?.frequency ?? RruleFrequency.weekly;
    _interval = parsed?.interval ?? 1;
    _selectedWeekdays = parsed != null && parsed.byDay.isNotEmpty
        ? parsed.byDay.map((d) => d.weekday).toSet()
        : <int>{widget.anchorDate.weekday};
    if (parsed?.count != null) {
      _endType = _CustomRecurrenceEndType.afterCount;
      _count = parsed!.count!;
      _untilDate = widget.anchorDate.add(const Duration(days: 30));
    } else if (parsed?.until != null) {
      _endType = _CustomRecurrenceEndType.onDate;
      _untilDate = parsed!.until!.toLocal();
      _count = 10;
    } else {
      _endType = _CustomRecurrenceEndType.never;
      _untilDate = widget.anchorDate.add(const Duration(days: 30));
      _count = 10;
    }
  }

  Future<void> _pickUntilDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _untilDate.isBefore(widget.anchorDate)
          ? widget.anchorDate
          : _untilDate,
      firstDate: widget.anchorDate,
      lastDate: DateTime(widget.anchorDate.year + 30, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _untilDate = picked;
        _endType = _CustomRecurrenceEndType.onDate;
      });
    }
  }

  void _confirm() {
    final sortedWeekdays = _selectedWeekdays.toList()..sort();
    final byDay =
        _frequency == RruleFrequency.weekly && sortedWeekdays.isNotEmpty
        ? sortedWeekdays.map(RruleByDay.new).toList()
        : const <RruleByDay>[];

    final spec = RruleSpec(
      frequency: _frequency,
      interval: _interval.clamp(1, 99),
      byDay: byDay,
      count: _endType == _CustomRecurrenceEndType.afterCount
          ? _count.clamp(1, 999)
          : null,
      until: _endType == _CustomRecurrenceEndType.onDate
          ? DateTime.utc(
              _untilDate.year,
              _untilDate.month,
              _untilDate.day,
              23,
              59,
              59,
            )
          : null,
    );
    Navigator.of(context).pop(spec.toRruleString());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final orderedWeekdays = CalendarDateUtils.orderedWeekdays(
      widget.firstDayOfWeek,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OkSheetHandle(),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.recurrenceCustomTitle,
                      style: AppTypography.cardTitle(colors),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey<String>('custom_rrule_confirm_button'),
                    onPressed: _confirm,
                    child: Text(
                      l10n.actionDone,
                      style: TextStyle(
                        color: colors.brandPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Text(l10n.recurrenceEvery, style: AppTypography.body(colors)),
                  const SizedBox(width: 12),
                  _CompactStepper(
                    value: _interval,
                    min: 1,
                    max: 99,
                    decrementKey: const ValueKey<String>(
                      'custom_rrule_interval_minus',
                    ),
                    incrementKey: const ValueKey<String>(
                      'custom_rrule_interval_plus',
                    ),
                    onChanged: (value) => setState(() => _interval = value),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<RruleFrequency>(
                      key: const ValueKey<String>('custom_rrule_frequency'),
                      initialValue: _frequency,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colors.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      items: <DropdownMenuItem<RruleFrequency>>[
                        DropdownMenuItem<RruleFrequency>(
                          value: RruleFrequency.daily,
                          child: Text(l10n.recurrenceUnitDay(_interval)),
                        ),
                        DropdownMenuItem<RruleFrequency>(
                          value: RruleFrequency.weekly,
                          child: Text(l10n.recurrenceUnitWeek(_interval)),
                        ),
                        DropdownMenuItem<RruleFrequency>(
                          value: RruleFrequency.monthly,
                          child: Text(l10n.recurrenceUnitMonth(_interval)),
                        ),
                        DropdownMenuItem<RruleFrequency>(
                          value: RruleFrequency.yearly,
                          child: Text(l10n.recurrenceUnitYear(_interval)),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _frequency = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              if (_frequency == RruleFrequency.weekly) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.recurrenceOnWeekdays,
                  style: AppTypography.caption(colors),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: orderedWeekdays.map((weekday) {
                    final selected = _selectedWeekdays.contains(weekday);
                    final letter = CalendarDateUtils.formatWeekdaySingleLetter(
                      weekday,
                      locale,
                    );
                    return Semantics(
                      button: true,
                      selected: selected,
                      label: CalendarDateUtils.formatWeekdayShort(
                        weekday,
                        locale,
                      ),
                      child: InkWell(
                        key: ValueKey<String>('custom_rrule_weekday_$weekday'),
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          setState(() {
                            if (selected && _selectedWeekdays.length > 1) {
                              _selectedWeekdays.remove(weekday);
                            } else {
                              _selectedWeekdays.add(weekday);
                            }
                          });
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected
                                ? colors.brandPrimary
                                : colors.surfaceVariant,
                          ),
                          child: Text(
                            letter,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.recurrenceEndsLabel,
                style: AppTypography.caption(colors),
              ),
              const SizedBox(height: AppSpacing.xs),
              _RecurrenceEndOptionTile(
                tileKey: const ValueKey<String>('custom_rrule_end_never'),
                label: l10n.recurrenceEndsNever,
                selected: _endType == _CustomRecurrenceEndType.never,
                onTap: () =>
                    setState(() => _endType = _CustomRecurrenceEndType.never),
              ),
              _RecurrenceEndOptionTile(
                tileKey: const ValueKey<String>('custom_rrule_end_date'),
                label: l10n.recurrenceEndsOnDate,
                selected: _endType == _CustomRecurrenceEndType.onDate,
                onTap: () =>
                    setState(() => _endType = _CustomRecurrenceEndType.onDate),
                trailing: TextButton(
                  onPressed: _pickUntilDate,
                  child: Text(
                    CalendarDateUtils.formatLongDate(_untilDate, locale),
                    style: TextStyle(color: colors.brandPrimary),
                  ),
                ),
              ),
              _RecurrenceEndOptionTile(
                tileKey: const ValueKey<String>('custom_rrule_end_count'),
                label: l10n.recurrenceEndsAfterCount,
                selected: _endType == _CustomRecurrenceEndType.afterCount,
                onTap: () => setState(
                  () => _endType = _CustomRecurrenceEndType.afterCount,
                ),
                trailing: _CompactStepper(
                  value: _count,
                  min: 1,
                  max: 999,
                  decrementKey: const ValueKey<String>(
                    'custom_rrule_count_minus',
                  ),
                  incrementKey: const ValueKey<String>(
                    'custom_rrule_count_plus',
                  ),
                  onChanged: (value) => setState(() {
                    _count = value;
                    _endType = _CustomRecurrenceEndType.afterCount;
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecurrenceEndOptionTile extends StatelessWidget {
  const _RecurrenceEndOptionTile({
    required this.tileKey,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final Key tileKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return InkWell(
      key: tileKey,
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: <Widget>[
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? colors.brandPrimary : colors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: AppTypography.body(colors))),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _CompactStepper extends StatelessWidget {
  const _CompactStepper({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.decrementKey,
    this.incrementKey,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final Key? decrementKey;
  final Key? incrementKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            key: decrementKey,
            visualDensity: VisualDensity.compact,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded, size: 18),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 26),
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTypography.body(colors)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            key: incrementKey,
            visualDensity: VisualDensity.compact,
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}

/// Opens a searchable bottom sheet listing all IANA timezones.
Future<String?> showTimezonePickerSheet(
  BuildContext context, {
  required String currentTimezoneId,
  required TimezoneService timezoneService,
  required DateTime referenceUtc,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => _TimezonePickerSheet(
      currentTimezoneId: currentTimezoneId,
      timezoneService: timezoneService,
      referenceUtc: referenceUtc,
    ),
  );
}

class _TimezonePickerSheet extends StatefulWidget {
  const _TimezonePickerSheet({
    required this.currentTimezoneId,
    required this.timezoneService,
    required this.referenceUtc,
  });

  final String currentTimezoneId;
  final TimezoneService timezoneService;
  final DateTime referenceUtc;

  @override
  State<_TimezonePickerSheet> createState() => _TimezonePickerSheetState();
}

class _TimezonePickerSheetState extends State<_TimezonePickerSheet> {
  late final List<String> _allZones;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _allZones = <String>['UTC', ...widget.timezoneService.availableTimezones()];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = normalizedQuery.isEmpty
        ? _allZones
        : _allZones
              .where((z) => z.toLowerCase().contains(normalizedQuery))
              .toList();

    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          children: <Widget>[
            const OkSheetHandle(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              child: TextField(
                key: const ValueKey<String>('timezone_search_input'),
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: l10n.eventTimezoneSearchHint,
                  filled: true,
                  fillColor: colors.surfaceVariant,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final zone = filtered[index];
                  final selected = zone == widget.currentTimezoneId;
                  return ListTile(
                    key: ValueKey<String>('timezone_option_$zone'),
                    title: Text(
                      formatTimezoneLabel(
                        zone,
                        widget.timezoneService,
                        widget.referenceUtc,
                      ),
                      style: AppTypography.body(colors),
                    ),
                    trailing: selected
                        ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                        : null,
                    onTap: () => Navigator.of(context).pop(zone),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the reminder selector bottom sheet (presets + custom offset).
Future<int?> showReminderPickerSheet(
  BuildContext context, {
  required Set<int> existingMinutes,
}) {
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) =>
        _ReminderPickerSheet(existingMinutes: existingMinutes),
  );
}

class _ReminderPickerSheet extends StatelessWidget {
  const _ReminderPickerSheet({required this.existingMinutes});

  final Set<int> existingMinutes;

  Future<void> _openCustomReminder(BuildContext context) async {
    final minutes = await showDialog<int>(
      context: context,
      builder: (dialogContext) => const _CustomReminderDialog(),
    );
    if (!context.mounted) {
      return;
    }
    if (minutes != null) {
      Navigator.of(context).pop(minutes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const OkSheetHandle(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.xs,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.eventAddReminder,
                  style: AppTypography.cardTitle(colors),
                ),
              ),
            ),
            for (final minutes in kReminderPresetMinutes)
              ListTile(
                key: ValueKey<String>('reminder_preset_$minutes'),
                enabled: !existingMinutes.contains(minutes),
                title: Text(
                  formatReminderOffset(minutes, l10n),
                  style: AppTypography.body(colors).copyWith(
                    color: existingMinutes.contains(minutes)
                        ? colors.textTertiary
                        : colors.textPrimary,
                  ),
                ),
                trailing: existingMinutes.contains(minutes)
                    ? Icon(Icons.check_rounded, color: colors.textTertiary)
                    : null,
                onTap: () => Navigator.of(context).pop(minutes),
              ),
            ListTile(
              key: const ValueKey<String>('reminder_preset_custom'),
              title: Text(
                l10n.reminderCustom,
                style: AppTypography.body(colors).copyWith(
                  color: colors.brandPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colors.textTertiary,
              ),
              onTap: () => _openCustomReminder(context),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

enum _ReminderUnit { minutes, hours, days }

class _CustomReminderDialog extends StatefulWidget {
  const _CustomReminderDialog();

  @override
  State<_CustomReminderDialog> createState() => _CustomReminderDialogState();
}

class _CustomReminderDialogState extends State<_CustomReminderDialog> {
  int _amount = 20;
  _ReminderUnit _unit = _ReminderUnit.minutes;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.reminderCustomTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _CompactStepper(
            value: _amount,
            min: 1,
            max: 120,
            onChanged: (v) => setState(() => _amount = v),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<_ReminderUnit>(
            initialValue: _unit,
            decoration: InputDecoration(
              filled: true,
              fillColor: colors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: <DropdownMenuItem<_ReminderUnit>>[
              DropdownMenuItem<_ReminderUnit>(
                value: _ReminderUnit.minutes,
                child: Text(l10n.reminderUnitMinutes),
              ),
              DropdownMenuItem<_ReminderUnit>(
                value: _ReminderUnit.hours,
                child: Text(l10n.reminderUnitHours),
              ),
              DropdownMenuItem<_ReminderUnit>(
                value: _ReminderUnit.days,
                child: Text(l10n.reminderUnitDays),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _unit = value);
              }
            },
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: () {
            final multiplier = switch (_unit) {
              _ReminderUnit.minutes => 1,
              _ReminderUnit.hours => 60,
              _ReminderUnit.days => 1440,
            };
            Navigator.of(context).pop(_amount * multiplier);
          },
          child: Text(
            l10n.actionOk,
            style: TextStyle(color: colors.brandPrimary),
          ),
        ),
      ],
    );
  }
}

/// Opens a bottom sheet listing all local & native calendars with color dots.
Future<String?> showCalendarPickerSheet(
  BuildContext context, {
  required List<CalendarAccount> calendars,
  required String selectedCalendarId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => _CalendarPickerSheet(
      calendars: calendars,
      selectedCalendarId: selectedCalendarId,
    ),
  );
}

class _CalendarPickerSheet extends StatelessWidget {
  const _CalendarPickerSheet({
    required this.calendars,
    required this.selectedCalendarId,
  });

  final List<CalendarAccount> calendars;
  final String selectedCalendarId;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const OkSheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: AppSpacing.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.eventCalendarLabel,
                style: AppTypography.cardTitle(colors),
              ),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: calendars.length,
              itemBuilder: (context, index) {
                final cal = calendars[index];
                final isSelected = cal.id == selectedCalendarId;
                return ListTile(
                  key: ValueKey<String>('calendar_picker_option_${cal.id}'),
                  enabled: !cal.isReadOnly,
                  leading: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Color(cal.colorHex),
                      shape: BoxShape.circle,
                    ),
                  ),
                  title: Text(
                    cal.name,
                    style: AppTypography.body(colors).copyWith(
                      color: cal.isReadOnly
                          ? colors.textTertiary
                          : colors.textPrimary,
                    ),
                  ),
                  subtitle:
                      cal.accountName != null && cal.accountName!.isNotEmpty
                      ? Text(
                          cal.isReadOnly
                              ? '${cal.accountName} · ${l10n.eventCalendarReadOnly}'
                              : cal.accountName!,
                          style: AppTypography.caption(colors),
                        )
                      : cal.isReadOnly
                      ? Text(
                          l10n.eventCalendarReadOnly,
                          style: AppTypography.caption(colors),
                        )
                      : null,
                  trailing: isSelected
                      ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                      : null,
                  onTap: cal.isReadOnly
                      ? null
                      : () => Navigator.of(context).pop(cal.id),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

/// Opens a bottom sheet to add a participant either via Contacts search or free email.
Future<EventAttendee?> showAttendeePickerSheet(
  BuildContext context, {
  required ContactsGateway contactsGateway,
  required List<EventAttendee> existingAttendees,
}) {
  return showModalBottomSheet<EventAttendee>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => _AttendeePickerSheet(
      contactsGateway: contactsGateway,
      existingAttendees: existingAttendees,
    ),
  );
}

class _AttendeePickerSheet extends StatefulWidget {
  const _AttendeePickerSheet({
    required this.contactsGateway,
    required this.existingAttendees,
  });

  final ContactsGateway contactsGateway;
  final List<EventAttendee> existingAttendees;

  @override
  State<_AttendeePickerSheet> createState() => _AttendeePickerSheetState();
}

class _AttendeePickerSheetState extends State<_AttendeePickerSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _hasContactsPermission = false;
  List<ContactParticipant> _results = const <ContactParticipant>[];
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _initContacts();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initContacts() async {
    try {
      final permitted = await widget.contactsGateway.hasPermission();
      if (!mounted) {
        return;
      }
      setState(() => _hasContactsPermission = permitted);
      if (permitted) {
        await _search('');
      }
    } catch (_) {
      // Gracefully fall back to free-email input.
    }
  }

  Future<void> _requestPermission() async {
    try {
      final granted = await widget.contactsGateway.requestPermission();
      if (!mounted) {
        return;
      }
      setState(() => _hasContactsPermission = granted);
      if (granted) {
        await _search(_controller.text);
      }
    } catch (_) {
      // Ignore permission exceptions gracefully.
    }
  }

  Future<void> _search(String query) async {
    if (!_hasContactsPermission) {
      return;
    }
    try {
      final matches = await widget.contactsGateway.searchContacts(query);
      if (!mounted) {
        return;
      }
      setState(() => _results = matches);
    } catch (_) {
      // Ignore contacts search errors gracefully.
    }
  }

  void _submitFreeEmail() {
    final email = _controller.text.trim();
    if (!EventFormController.emailRegExp.hasMatch(email)) {
      setState(() => _errorText = context.l10n.eventAttendeeInvalidEmail);
      return;
    }
    Navigator.of(context).pop(EventAttendee(email: email));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final typed = _controller.text.trim();
    final isTypedValidEmail = EventFormController.emailRegExp.hasMatch(typed);
    final existingEmails = widget.existingAttendees
        .map((a) => a.email?.trim().toLowerCase())
        .whereType<String>()
        .toSet();

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.65,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OkSheetHandle(),
              Text(
                l10n.eventAddAttendee,
                style: AppTypography.cardTitle(colors),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const ValueKey<String>('attendee_email_input'),
                controller: _controller,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                onChanged: (value) {
                  setState(() => _errorText = null);
                  _search(value);
                },
                onSubmitted: (_) => _submitFreeEmail(),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person_add_outlined),
                  hintText: l10n.eventAttendeeEmailHint,
                  errorText: _errorText,
                  filled: true,
                  fillColor: colors.surfaceVariant,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (isTypedValidEmail) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                ListTile(
                  key: const ValueKey<String>('attendee_add_free_email_button'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.mail_outline, color: colors.brandPrimary),
                  title: Text(
                    l10n.eventAttendeeAddEmail(typed),
                    style: AppTypography.body(colors).copyWith(
                      color: colors.brandPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: _submitFreeEmail,
                ),
              ],
              if (!_hasContactsPermission) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        l10n.eventContactsPermissionPrompt,
                        style: AppTypography.caption(colors),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _requestPermission,
                          child: Text(
                            l10n.eventContactsPermissionButton,
                            style: TextStyle(color: colors.brandPrimary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (_results.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final contact = _results[index];
                      final alreadyAdded = existingEmails.contains(
                        contact.email.trim().toLowerCase(),
                      );
                      return ListTile(
                        key: ValueKey<String>(
                          'attendee_contact_${contact.contactId}',
                        ),
                        enabled: !alreadyAdded,
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: colors.brandPrimaryContainer,
                          child: Text(
                            contact.displayName.isNotEmpty
                                ? contact.displayName[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              color: colors.brandPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        title: Text(
                          contact.displayName,
                          style: AppTypography.body(colors),
                        ),
                        subtitle: Text(
                          contact.email,
                          style: AppTypography.caption(colors),
                        ),
                        trailing: alreadyAdded
                            ? Icon(
                                Icons.check_rounded,
                                color: colors.textTertiary,
                              )
                            : null,
                        onTap: () => Navigator.of(context).pop(
                          EventAttendee(
                            name: contact.displayName,
                            email: contact.email,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a bottom sheet letting the user choose between Gallery and Camera.
Future<MediaPickSource?> showImageSourceSheet(BuildContext context) {
  final colors = context.okColors;
  final l10n = context.l10n;
  return showModalBottomSheet<MediaPickSource>(
    context: context,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const OkSheetHandle(),
          ListTile(
            key: const ValueKey<String>('media_source_gallery'),
            leading: Icon(
              Icons.photo_library_outlined,
              color: colors.brandPrimary,
            ),
            title: Text(
              l10n.mediaSourceGallery,
              style: AppTypography.body(colors),
            ),
            onTap: () =>
                Navigator.of(sheetContext).pop(MediaPickSource.gallery),
          ),
          ListTile(
            key: const ValueKey<String>('media_source_camera'),
            leading: Icon(
              Icons.photo_camera_outlined,
              color: colors.brandPrimary,
            ),
            title: Text(
              l10n.mediaSourceCamera,
              style: AppTypography.body(colors),
            ),
            onTap: () => Navigator.of(sheetContext).pop(MediaPickSource.camera),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    ),
  );
}

/// Displays the 3-choice recurrence scope dialog (*this occurrence only* /
/// *this event and following* / *all events*) for editing or deleting recurring events.
Future<RecurrenceEditScope?> showRecurrenceScopeDialog(
  BuildContext context, {
  required bool isDelete,
}) {
  final colors = context.okColors;
  final l10n = context.l10n;
  final keyPrefix = isDelete ? 'delete_scope' : 'edit_scope';

  return showDialog<RecurrenceEditScope>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        isDelete
            ? l10n.recurrenceDeleteDialogTitle
            : l10n.recurrenceEditDialogTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ListTile(
            key: ValueKey<String>('${keyPrefix}_this_only'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.recurrenceScopeThisOnly),
            onTap: () =>
                Navigator.of(dialogContext).pop(RecurrenceEditScope.thisOnly),
          ),
          ListTile(
            key: ValueKey<String>('${keyPrefix}_this_and_following'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.recurrenceScopeThisAndFollowing),
            onTap: () =>
                Navigator.of(dialogContext)
                    .pop(RecurrenceEditScope.thisAndFollowing),
          ),
          ListTile(
            key: ValueKey<String>('${keyPrefix}_all'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.recurrenceScopeAll,
              style: isDelete ? TextStyle(color: colors.danger) : null,
            ),
            onTap: () =>
                Navigator.of(dialogContext).pop(RecurrenceEditScope.allEvents),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.actionCancel),
        ),
      ],
    ),
  );
}
