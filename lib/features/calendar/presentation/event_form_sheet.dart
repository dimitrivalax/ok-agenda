// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/permissions/notification_permission_helper.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_grouped_card.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_state.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/event_form_pickers.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Full-screen Honor MagicOS bottom-sheet form for adding or editing a [CalendarEvent]
/// (`/event/new` and `/event/:id/edit`, `05-SPEC-CALENDRIER.md` section 3).
class EventFormSheet extends ConsumerStatefulWidget {
  const EventFormSheet({super.key, this.args = const EventFormArgs()});

  final EventFormArgs args;

  @override
  ConsumerState<EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends ConsumerState<EventFormSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _hydratedTextControllers = false;
  bool _didSave = false;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(eventFormControllerProvider(widget.args));
    if (!initial.isLoading) {
      _syncControllersFromState(initial);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _syncControllersFromState(EventFormState formState) {
    _titleController.text = formState.title;
    _locationController.text = formState.location;
    _descriptionController.text = formState.description;
    _hydratedTextControllers = true;
  }

  Future<void> _handleCancel() async {
    if (!_didSave) {
      await ref
          .read(eventFormControllerProvider(widget.args).notifier)
          .discardChanges();
    }
    if (mounted) {
      context.pop();
    }
  }

  Future<void> _handleSave() async {
    final notifier = ref.read(
      eventFormControllerProvider(widget.args).notifier,
    );
    final formState = ref.read(eventFormControllerProvider(widget.args));
    if (!formState.canSave) {
      return;
    }

    RecurrenceEditScope? scope;
    if (formState.requiresRecurrenceScopeOnSave) {
      scope = await showRecurrenceScopeDialog(context, isDelete: false);
      if (scope == null || !mounted) {
        return;
      }
    }

    if (formState.reminderMinutes.isNotEmpty) {
      await ensureNotificationPermissionForReminder(context, ref);
      if (!mounted) {
        return;
      }
    }

    final outcome = await notifier.save(recurrenceScope: scope);
    if (!mounted) {
      return;
    }

    switch (outcome) {
      case EventSavedOutcome():
        _didSave = true;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.eventSavedMessage)));
        context.pop(true);
      case TaskShortcutSavedOutcome():
        _didSave = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.eventTaskSavedMessage)),
        );
        context.pop(true);
      case EventSaveFailedOutcome(:final message):
        final display = message == 'title_required'
            ? context.l10n.eventTitleRequired
            : message;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(display)));
    }
  }

  Future<void> _pickEmoji(String? currentEmoji) async {
    final picked = await showEmojiPickerSheet(
      context,
      currentEmoji: currentEmoji,
    );
    if (!mounted || picked == null) {
      return;
    }
    final notifier = ref.read(
      eventFormControllerProvider(widget.args).notifier,
    );
    if (picked == kClearEmojiSentinel) {
      notifier.setEmoji(null);
    } else {
      notifier.setEmoji(picked);
    }
  }

  Future<void> _pickStartDate(DateTime currentStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: currentStart,
      firstDate: DateTime(1900, 1, 1),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null && mounted) {
      ref
          .read(eventFormControllerProvider(widget.args).notifier)
          .setStartDate(picked);
    }
  }

  Future<void> _pickStartTime(DateTime currentStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: currentStart.hour,
        minute: currentStart.minute,
      ),
    );
    if (picked != null && mounted) {
      ref
          .read(eventFormControllerProvider(widget.args).notifier)
          .setStartTime(picked.hour, picked.minute);
    }
  }

  Future<void> _pickEndDate(DateTime currentStart, DateTime currentEnd) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: currentEnd.isBefore(currentStart)
          ? currentStart
          : currentEnd,
      firstDate: DateTime(1900, 1, 1),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null && mounted) {
      ref
          .read(eventFormControllerProvider(widget.args).notifier)
          .setEndDate(picked);
    }
  }

  Future<void> _pickEndTime(DateTime currentEnd) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentEnd.hour, minute: currentEnd.minute),
    );
    if (picked != null && mounted) {
      ref
          .read(eventFormControllerProvider(widget.args).notifier)
          .setEndTime(picked.hour, picked.minute);
    }
  }

  Future<void> _pickRecurrence(EventFormState formState) async {
    final settings =
        ref.read(appSettingsProvider).asData?.value ?? const AppSettings();
    final picked = await showRecurrencePickerSheet(
      context,
      currentRrule: formState.rrule,
      anchorDate: formState.startLocal,
      firstDayOfWeek: settings.firstDayOfWeek,
    );
    if (!mounted || picked == null) {
      return;
    }
    final notifier = ref.read(
      eventFormControllerProvider(widget.args).notifier,
    );
    if (picked == kClearRruleSentinel) {
      notifier.setRrule(null);
    } else {
      notifier.setRrule(picked);
    }
  }

  Future<void> _pickTimezone(EventFormState formState) async {
    final tzService = ref.read(timezoneServiceProvider);
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final picked = await showTimezonePickerSheet(
      context,
      currentTimezoneId: formState.timezoneId,
      timezoneService: tzService,
      referenceUtc: nowUtc,
    );
    if (picked != null && mounted) {
      ref
          .read(eventFormControllerProvider(widget.args).notifier)
          .setTimezoneId(picked);
    }
  }

  Future<void> _pickReminder(EventFormState formState) async {
    final picked = await showReminderPickerSheet(
      context,
      existingMinutes: formState.reminderMinutes.toSet(),
    );
    if (picked != null && mounted) {
      ref
          .read(eventFormControllerProvider(widget.args).notifier)
          .addReminder(picked);
    }
  }

  Future<void> _pickCalendar(
    List<CalendarAccount> calendars,
    String currentCalendarId,
  ) async {
    final picked = await showCalendarPickerSheet(
      context,
      calendars: calendars,
      selectedCalendarId: currentCalendarId,
    );
    if (picked != null && mounted) {
      ref
          .read(eventFormControllerProvider(widget.args).notifier)
          .setCalendarId(picked);
    }
  }

  Future<void> _pickAttendee(EventFormState formState) async {
    final contactsGateway = ref.read(contactsGatewayProvider);
    final attendee = await showAttendeePickerSheet(
      context,
      contactsGateway: contactsGateway,
      existingAttendees: formState.attendees,
    );
    if (attendee != null && mounted) {
      ref
          .read(eventFormControllerProvider(widget.args).notifier)
          .addAttendee(attendee);
    }
  }

  Future<void> _pickImage() async {
    final source = await showImageSourceSheet(context);
    if (source == null || !mounted) {
      return;
    }
    await ref
        .read(eventFormControllerProvider(widget.args).notifier)
        .attachImageFromSource(source);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final formState = ref.watch(eventFormControllerProvider(widget.args));
    final notifier = ref.read(
      eventFormControllerProvider(widget.args).notifier,
    );
    final calendars =
        ref.watch(calendarAccountsProvider).asData?.value ??
        const <CalendarAccount>[];
    final tzService = ref.watch(timezoneServiceProvider);
    final now = ref.watch(clockProvider).now();

    ref.listen<EventFormState>(eventFormControllerProvider(widget.args), (
      previous,
      next,
    ) {
      if ((previous?.isLoading ?? false) &&
          !next.isLoading &&
          !_hydratedTextControllers) {
        _syncControllersFromState(next);
      }
    });

    final headerTitle = formState.isEditing
        ? l10n.eventFormTitleEdit
        : (formState.isTaskMode
              ? l10n.eventFormTitleTask
              : l10n.eventFormTitleNew);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        unawaited(_handleCancel());
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          bottom: false,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.sheet),
            ),
            child: ColoredBox(
              color: colors.background,
              child: Column(
                children: <Widget>[
                  const OkSheetHandle(verticalPadding: 8),
                  _EventFormHeaderBar(
                    title: headerTitle,
                    canSave: formState.canSave,
                    isSaving: formState.isSaving,
                    onCancel: _handleCancel,
                    onSave: _handleSave,
                  ),
                  Expanded(
                    child: formState.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : formState.errorMessage == 'event_not_found'
                        ? Center(
                            child: Text(
                              l10n.eventNotFound,
                              style: AppTypography.body(colors),
                            ),
                          )
                        : ListView(
                            key: const ValueKey<String>('event_form_scroll'),
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.screenHorizontal,
                              AppSpacing.sm,
                              AppSpacing.screenHorizontal,
                              AppSpacing.xl * 2,
                            ),
                            children: <Widget>[
                              _HonorEventTypeSelector(
                                selectedMode: formState.mode,
                                isEditing: formState.isEditing,
                                onSelected: notifier.setMode,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _TitleEmojiCard(
                                controller: _titleController,
                                emoji: formState.emoji,
                                showEmojiPicker: !formState.isTaskMode,
                                onTitleChanged: notifier.setTitle,
                                onEmojiTap: () => _pickEmoji(formState.emoji),
                              ),
                              const SizedBox(height: AppSpacing.cardGap),
                              _TimeAndRecurrenceCard(
                                formState: formState,
                                currentYear: now.year,
                                locale: locale,
                                timezoneLabel: formatTimezoneLabel(
                                  formState.timezoneId,
                                  tzService,
                                  now.toUtc(),
                                ),
                                onAllDayChanged: notifier.setAllDay,
                                onStartDateTap: () =>
                                    _pickStartDate(formState.startLocal),
                                onStartTimeTap: () =>
                                    _pickStartTime(formState.startLocal),
                                onEndDateTap: () => _pickEndDate(
                                  formState.startLocal,
                                  formState.endLocal,
                                ),
                                onEndTimeTap: () =>
                                    _pickEndTime(formState.endLocal),
                                onRecurrenceTap: () =>
                                    _pickRecurrence(formState),
                                onTimezoneTap: () => _pickTimezone(formState),
                              ),
                              const SizedBox(height: AppSpacing.cardGap),
                              _RemindersCard(
                                reminderMinutes: formState.reminderMinutes,
                                canAddReminder: formState.canAddReminder,
                                onRemove: notifier.removeReminder,
                                onAddTap: () => _pickReminder(formState),
                              ),
                              if (!formState.isTaskMode) ...<Widget>[
                                const SizedBox(height: AppSpacing.cardGap),
                                _LocationCard(
                                  controller: _locationController,
                                  onChanged: notifier.setLocation,
                                ),
                                const SizedBox(height: AppSpacing.cardGap),
                                _CalendarAccountCard(
                                  calendars: calendars,
                                  selectedCalendarId: formState.calendarId,
                                  onTap: () => _pickCalendar(
                                    calendars,
                                    formState.calendarId,
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.cardGap),
                              _PriorityCard(
                                selected: formState.priority,
                                onChanged: notifier.setPriority,
                              ),
                              if (!formState.isTaskMode) ...<Widget>[
                                const SizedBox(height: AppSpacing.cardGap),
                                _AttendeesCard(
                                  attendees: formState.attendees,
                                  onRemove: notifier.removeAttendee,
                                  onAddTap: () => _pickAttendee(formState),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.cardGap),
                              _DescriptionAndImageCard(
                                controller: _descriptionController,
                                imagePath: formState.isTaskMode
                                    ? null
                                    : formState.imagePath,
                                showImageAction: !formState.isTaskMode,
                                onDescriptionChanged: notifier.setDescription,
                                onAddImageTap: _pickImage,
                                onRemoveImage: notifier.removeImage,
                              ),
                            ],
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

class _EventFormHeaderBar extends StatelessWidget {
  const _EventFormHeaderBar({
    required this.title,
    required this.canSave,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
  });

  final String title;
  final bool canSave;
  final bool isSaving;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          IconButton(
            key: const ValueKey<String>('event_cancel_button'),
            tooltip: l10n.actionCancel,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onCancel,
            icon: Icon(Icons.close_rounded, color: colors.textPrimary),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.cardTitle(colors)
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            key: const ValueKey<String>('event_save_button'),
            tooltip: l10n.actionSave,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: canSave ? onSave : null,
            icon: isSaving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.brandPrimary,
                    ),
                  )
                : Icon(
                    Icons.check_rounded,
                    color: canSave ? colors.brandPrimary : colors.textTertiary,
                  ),
          ),
        ],
      ),
    );
  }
}

class _HonorEventTypeSelector extends StatelessWidget {
  const _HonorEventTypeSelector({
    required this.selectedMode,
    required this.isEditing,
    required this.onSelected,
  });

  final EventFormMode selectedMode;
  final bool isEditing;
  final ValueChanged<EventFormMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: _HonorTypeButton(
            buttonKey: const ValueKey<String>('event_type_default'),
            icon: Icons.event_outlined,
            label: l10n.eventTypeDefault,
            selected: selectedMode == EventFormMode.defaultEvent,
            onTap: () => onSelected(EventFormMode.defaultEvent),
          ),
        ),
        Expanded(
          child: _HonorTypeButton(
            buttonKey: const ValueKey<String>('event_type_birthday'),
            icon: Icons.cake_outlined,
            label: l10n.eventTypeBirthday,
            selected: selectedMode == EventFormMode.birthday,
            onTap: () => onSelected(EventFormMode.birthday),
          ),
        ),
        Expanded(
          child: _HonorTypeButton(
            buttonKey: const ValueKey<String>('event_type_important'),
            icon: Icons.star_outline_rounded,
            label: l10n.eventTypeImportant,
            selected: selectedMode == EventFormMode.importantDay,
            onTap: () => onSelected(EventFormMode.importantDay),
          ),
        ),
        Expanded(
          child: _HonorTypeButton(
            buttonKey: const ValueKey<String>('event_type_task'),
            icon: Icons.check_circle_outline_rounded,
            label: l10n.eventTypeTask,
            selected: selectedMode == EventFormMode.taskShortcut,
            enabled: !isEditing,
            onTap: isEditing
                ? null
                : () => onSelected(EventFormMode.taskShortcut),
          ),
        ),
      ],
    );
  }
}

class _HonorTypeButton extends StatelessWidget {
  const _HonorTypeButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final Key buttonKey;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final circleBg = selected
        ? colors.brandPrimary
        : (enabled ? colors.surface : colors.surfaceVariant);
    final iconColor = selected
        ? Colors.white
        : (enabled ? colors.textSecondary : colors.textTertiary);
    final labelColor = selected
        ? colors.brandPrimary
        : (enabled ? colors.textSecondary : colors.textTertiary);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: InkWell(
        key: buttonKey,
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: circleBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: labelColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TitleEmojiCard extends StatelessWidget {
  const _TitleEmojiCard({
    required this.controller,
    required this.emoji,
    required this.showEmojiPicker,
    required this.onTitleChanged,
    required this.onEmojiTap,
  });

  final TextEditingController controller;
  final String? emoji;
  final bool showEmojiPicker;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onEmojiTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return OkGroupedCard(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: <Widget>[
              if (showEmojiPicker)
                Semantics(
                  button: true,
                  label: l10n.eventSelectEmoji,
                  child: IconButton(
                    key: const ValueKey<String>('event_emoji_button'),
                    tooltip: l10n.eventSelectEmoji,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: onEmojiTap,
                    icon: emoji != null && emoji!.isNotEmpty
                        ? Text(emoji!, style: const TextStyle(fontSize: 22))
                        : Icon(
                            Icons.sentiment_satisfied_outlined,
                            color: colors.textSecondary,
                          ),
                  ),
                ),
              Expanded(
                child: TextField(
                  key: const ValueKey<String>('event_title_input'),
                  controller: controller,
                  onChanged: onTitleChanged,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTypography.cardTitle(colors),
                  decoration: InputDecoration(
                    hintText: l10n.eventTitleHint,
                    hintStyle: AppTypography.cardTitle(colors)
                        .copyWith(color: colors.textTertiary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimeAndRecurrenceCard extends StatelessWidget {
  const _TimeAndRecurrenceCard({
    required this.formState,
    required this.currentYear,
    required this.locale,
    required this.timezoneLabel,
    required this.onAllDayChanged,
    required this.onStartDateTap,
    required this.onStartTimeTap,
    required this.onEndDateTap,
    required this.onEndTimeTap,
    required this.onRecurrenceTap,
    required this.onTimezoneTap,
  });

  final EventFormState formState;
  final int currentYear;
  final Locale locale;
  final String timezoneLabel;
  final ValueChanged<bool> onAllDayChanged;
  final VoidCallback onStartDateTap;
  final VoidCallback onStartTimeTap;
  final VoidCallback onEndDateTap;
  final VoidCallback onEndTimeTap;
  final VoidCallback onRecurrenceTap;
  final VoidCallback onTimezoneTap;

  String _formatDatePill(DateTime date) {
    final tag = locale.toLanguageTag();
    final pattern = date.year == currentYear ? 'dd/MM' : 'dd/MM/yyyy';
    return DateFormat(pattern, tag).format(date);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final recurrenceLabel = humanizeDetailedRrule(
      formState.rrule,
      locale,
      l10n,
    );

    return OkGroupedCard(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: 6,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.access_time_rounded,
                size: 20,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(l10n.allDay, style: AppTypography.body(colors)),
              ),
              Switch.adaptive(
                key: const ValueKey<String>('event_all_day_switch'),
                value: formState.isAllDay,
                activeTrackColor: colors.brandPrimary,
                onChanged: onAllDayChanged,
              ),
            ],
          ),
        ),
        _DateTimeRow(
          label: formState.isTaskMode
              ? l10n.eventDueDateLabel
              : l10n.eventStartLabel,
          dateLabel: _formatDatePill(formState.startLocal),
          timeLabel: formState.isAllDay
              ? null
              : CalendarDateUtils.formatTime(formState.startLocal),
          dateChipKey: const ValueKey<String>('event_start_date_chip'),
          timeChipKey: const ValueKey<String>('event_start_time_chip'),
          onDateTap: onStartDateTap,
          onTimeTap: onStartTimeTap,
        ),
        if (!formState.isTaskMode)
          _DateTimeRow(
            label: l10n.eventEndLabel,
            dateLabel: _formatDatePill(formState.endLocal),
            timeLabel: formState.isAllDay
                ? null
                : CalendarDateUtils.formatTime(formState.endLocal),
            dateChipKey: const ValueKey<String>('event_end_date_chip'),
            timeChipKey: const ValueKey<String>('event_end_time_chip'),
            onDateTap: onEndDateTap,
            onTimeTap: onEndTimeTap,
          ),
        _FormNavigationRow(
          rowKey: const ValueKey<String>('event_recurrence_tile'),
          icon: Icons.repeat_rounded,
          label: l10n.eventRecurrenceLabel,
          value: recurrenceLabel,
          onTap: onRecurrenceTap,
        ),
        if (!formState.isTaskMode && !formState.isAllDay)
          _FormNavigationRow(
            rowKey: const ValueKey<String>('event_timezone_tile'),
            icon: Icons.public_rounded,
            label: l10n.eventTimezoneLabel,
            value: timezoneLabel,
            onTap: onTimezoneTap,
          ),
      ],
    );
  }
}

class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({
    required this.label,
    required this.dateLabel,
    required this.timeLabel,
    required this.dateChipKey,
    required this.timeChipKey,
    required this.onDateTap,
    required this.onTimeTap,
  });

  final String label;
  final String dateLabel;
  final String? timeLabel;
  final Key dateChipKey;
  final Key timeChipKey;
  final VoidCallback onDateTap;
  final VoidCallback onTimeTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPaddingHorizontal,
        vertical: 10,
      ),
      child: Row(
        children: <Widget>[
          const SizedBox(width: 32),
          Expanded(child: Text(label, style: AppTypography.body(colors))),
          _DateTimePillChip(
            chipKey: dateChipKey,
            label: dateLabel,
            onTap: onDateTap,
          ),
          if (timeLabel != null) ...<Widget>[
            const SizedBox(width: 8),
            _DateTimePillChip(
              chipKey: timeChipKey,
              label: timeLabel!,
              onTap: onTimeTap,
            ),
          ],
        ],
      ),
    );
  }
}

class _DateTimePillChip extends StatelessWidget {
  const _DateTimePillChip({
    required this.chipKey,
    required this.label,
    required this.onTap,
  });

  final Key chipKey;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Material(
      color: colors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: chipKey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: AppTypography.body(colors)
                .copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

class _FormNavigationRow extends StatelessWidget {
  const _FormNavigationRow({
    required this.rowKey,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.leadingWidget,
  });

  final Key rowKey;
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? leadingWidget;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return InkWell(
      key: rowKey,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPaddingHorizontal,
          vertical: AppSpacing.cardPaddingVertical,
        ),
        child: Row(
          children: <Widget>[
            leadingWidget ?? Icon(icon, size: 20, color: colors.textSecondary),
            const SizedBox(width: 12),
            Text(label, style: AppTypography.body(colors)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(colors)
                    .copyWith(color: colors.textSecondary),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _RemindersCard extends StatelessWidget {
  const _RemindersCard({
    required this.reminderMinutes,
    required this.canAddReminder,
    required this.onRemove,
    required this.onAddTap,
  });

  final List<int> reminderMinutes;
  final bool canAddReminder;
  final ValueChanged<int> onRemove;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    final rows = <Widget>[
      for (final minutes in reminderMinutes)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.cardPaddingHorizontal,
            4,
            AppSpacing.xs,
            4,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.notifications_none_rounded,
                size: 20,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  formatReminderOffset(minutes, l10n),
                  style: AppTypography.body(colors),
                ),
              ),
              IconButton(
                key: ValueKey<String>('event_reminder_remove_$minutes'),
                tooltip: l10n.eventRemoveReminder,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () => onRemove(minutes),
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      if (canAddReminder)
        InkWell(
          key: const ValueKey<String>('event_add_reminder_button'),
          onTap: onAddTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPaddingHorizontal,
              vertical: AppSpacing.cardPaddingVertical,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.add_alert_outlined,
                  size: 20,
                  color: colors.brandPrimary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.eventAddReminder,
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

    return OkGroupedCard(children: rows);
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return OkGroupedCard(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: 2,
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
                child: TextField(
                  key: const ValueKey<String>('event_location_input'),
                  controller: controller,
                  onChanged: onChanged,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTypography.body(colors),
                  decoration: InputDecoration(
                    hintText: l10n.eventLocationHint,
                    hintStyle: AppTypography.body(colors)
                        .copyWith(color: colors.textTertiary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CalendarAccountCard extends StatelessWidget {
  const _CalendarAccountCard({
    required this.calendars,
    required this.selectedCalendarId,
    required this.onTap,
  });

  final List<CalendarAccount> calendars;
  final String selectedCalendarId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    CalendarAccount? selected;
    for (final cal in calendars) {
      if (cal.id == selectedCalendarId) {
        selected = cal;
        break;
      }
    }
    selected ??= calendars.isNotEmpty ? calendars.first : null;

    final dotColor = selected != null
        ? Color(selected.colorHex)
        : colors.brandPrimary;
    final calName = selected?.name ?? 'Mon agenda';

    return OkGroupedCard(
      children: <Widget>[
        _FormNavigationRow(
          rowKey: const ValueKey<String>('event_calendar_tile'),
          icon: Icons.calendar_today_outlined,
          label: l10n.eventCalendarLabel,
          value: calName,
          leadingWidget: Container(
            width: 14,
            height: 14,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          onTap: onTap,
        ),
      ],
    );
  }
}

class _PriorityCard extends StatelessWidget {
  const _PriorityCard({required this.selected, required this.onChanged});

  final EventPriority selected;
  final ValueChanged<EventPriority> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return OkGroupedCard(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.flag_outlined,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.eventPriorityLabel,
                    style: AppTypography.body(colors),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _PriorityOptionChip(
                      chipKey: const ValueKey<String>('event_priority_low'),
                      label: l10n.priorityLow,
                      accentColor: colors.textSecondary,
                      selected: selected == EventPriority.low,
                      onTap: () => onChanged(EventPriority.low),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _PriorityOptionChip(
                      chipKey: const ValueKey<String>('event_priority_medium'),
                      label: l10n.priorityMedium,
                      accentColor: colors.warning,
                      selected: selected == EventPriority.medium,
                      onTap: () => onChanged(EventPriority.medium),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _PriorityOptionChip(
                      chipKey: const ValueKey<String>('event_priority_high'),
                      label: l10n.priorityHigh,
                      accentColor: colors.danger,
                      selected: selected == EventPriority.high,
                      onTap: () => onChanged(EventPriority.high),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriorityOptionChip extends StatelessWidget {
  const _PriorityOptionChip({
    required this.chipKey,
    required this.label,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  final Key chipKey;
  final String label;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Material(
      color: selected
          ? accentColor.withValues(alpha: 0.16)
          : colors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: chipKey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? accentColor : colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttendeesCard extends StatelessWidget {
  const _AttendeesCard({
    required this.attendees,
    required this.onRemove,
    required this.onAddTap,
  });

  final List<EventAttendee> attendees;
  final ValueChanged<EventAttendee> onRemove;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return OkGroupedCard(
      children: <Widget>[
        if (attendees.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.cardPaddingHorizontal,
              AppSpacing.md,
              AppSpacing.cardPaddingHorizontal,
              AppSpacing.sm,
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: attendees.map((attendee) {
                final display =
                    (attendee.name != null && attendee.name!.trim().isNotEmpty)
                    ? attendee.name!
                    : (attendee.email ?? '');
                return InputChip(
                  label: Text(display, style: AppTypography.body(colors)),
                  backgroundColor: colors.surfaceVariant,
                  deleteIconColor: colors.textSecondary,
                  onDeleted: () => onRemove(attendee),
                );
              }).toList(),
            ),
          ),
        InkWell(
          key: const ValueKey<String>('event_add_attendee_button'),
          onTap: onAddTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPaddingHorizontal,
              vertical: AppSpacing.cardPaddingVertical,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.people_outline_rounded,
                  size: 20,
                  color: colors.brandPrimary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.eventAddAttendee,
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
      ],
    );
  }
}

class _DescriptionAndImageCard extends StatelessWidget {
  const _DescriptionAndImageCard({
    required this.controller,
    required this.imagePath,
    required this.showImageAction,
    required this.onDescriptionChanged,
    required this.onAddImageTap,
    required this.onRemoveImage,
  });

  final TextEditingController controller;
  final String? imagePath;
  final bool showImageAction;
  final ValueChanged<String> onDescriptionChanged;
  final VoidCallback onAddImageTap;
  final VoidCallback onRemoveImage;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final hasImage = imagePath != null && imagePath!.trim().isNotEmpty;

    return OkGroupedCard(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Icon(
                  Icons.notes_rounded,
                  size: 20,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  key: const ValueKey<String>('event_description_input'),
                  controller: controller,
                  onChanged: onDescriptionChanged,
                  maxLines: 5,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTypography.body(colors),
                  decoration: InputDecoration(
                    hintText: l10n.eventDescriptionHint,
                    hintStyle: AppTypography.body(colors)
                        .copyWith(color: colors.textTertiary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasImage)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.cardPaddingHorizontal,
              AppSpacing.sm,
              AppSpacing.cardPaddingHorizontal,
              AppSpacing.sm,
            ),
            child: Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(
                    File(imagePath!),
                    key: const ValueKey<String>('event_form_image_preview'),
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 100,
                      width: double.infinity,
                      color: colors.surfaceVariant,
                      alignment: Alignment.center,
                      child: Text(
                        l10n.eventImageLoadError,
                        style: AppTypography.caption(colors),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: const CircleBorder(),
                    child: IconButton(
                      key: const ValueKey<String>('event_remove_image_button'),
                      tooltip: l10n.eventRemoveImage,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      onPressed: onRemoveImage,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (showImageAction)
          InkWell(
            key: const ValueKey<String>('event_add_image_button'),
            onTap: onAddImageTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.cardPaddingHorizontal,
                vertical: AppSpacing.cardPaddingVertical,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 20,
                    color: colors.brandPrimary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      hasImage ? l10n.eventChangeImage : l10n.eventAddImage,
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
      ],
    );
  }
}
