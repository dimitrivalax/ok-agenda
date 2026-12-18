// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Rounded `20 dp` note preview card displaying optional image thumbnail, title,
/// pin icon, text/checklist snippet, reminder/calendar badges, tags, and updated date
/// (`08-SPEC-NOTES.md` section 1.4).
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.now,
    required this.onTap,
    required this.onLongPress,
  });

  final NoteItem note;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final accent = note.colorHex != null ? Color(note.colorHex!) : null;
    final cardColor = accent != null
        ? Color.alphaBlend(accent.withValues(alpha: 0.08), colors.surface)
        : colors.surface;
    final checklist = note.checklistItems;
    final textPreview = checklist.isNotEmpty
        ? NoteDocumentCodec.extractNonChecklistPlainText(note.blocks)
        : note.plainText;
    final firstAttachment = note.firstAttachment;
    final hasThumbnail =
        firstAttachment != null && File(firstAttachment.filePath).existsSync();
    final displayTitle = note.title.trim().isNotEmpty
        ? note.title.trim()
        : l10n.notesUntitled;

    final updatedLocal = note.updatedAt.toLocal();
    final updatedLabel = DateFormat(
      updatedLocal.year == now.year ? 'd MMM' : 'd MMM y',
      locale.toLanguageTag(),
    ).format(updatedLocal);

    return Material(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: accent != null
            ? BorderSide(color: accent.withValues(alpha: 0.35), width: 1.2)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey<String>('note_card_${note.id}'),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (hasThumbnail)
              SizedBox(
                height: 112,
                child: Image.file(
                  File(firstAttachment.filePath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          displayTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle(colors)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (note.isPinned) ...<Widget>[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.push_pin_rounded,
                          size: 16,
                          color: colors.brandPrimary,
                        ),
                      ],
                    ],
                  ),
                  if (textPreview.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      textPreview.trim(),
                      maxLines: checklist.isNotEmpty ? 2 : 4,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(colors).copyWith(
                        fontSize: 13.5,
                        color: colors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                  if (checklist.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    _NoteChecklistPreview(items: checklist),
                  ],
                  if (note.hasReminder || note.isLinkedToCalendar) ...<Widget>[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        if (note.reminderAt != null)
                          _NoteBadgePill(
                            icon: Icons.notifications_active_outlined,
                            label: _formatReminderBadge(
                              note.reminderAt!.toLocal(),
                              locale,
                            ),
                            background: colors.brandPrimaryContainer,
                            foreground: colors.brandPrimary,
                          ),
                        if (note.isLinkedToCalendar)
                          _NoteBadgePill(
                            icon: Icons.calendar_today_outlined,
                            label: note.linkedDate != null
                                ? DateFormat(
                                    'd MMM',
                                    locale.toLanguageTag(),
                                  ).format(note.linkedDate!.toLocal())
                                : l10n.noteLinkedCalendarBadge,
                            background: colors.surfaceVariant,
                            foreground: colors.textSecondary,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      if (note.tags.isNotEmpty)
                        Expanded(
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: <Widget>[
                              for (final tag in note.tags.take(2))
                                _NoteMiniTagChip(tag: tag),
                              if (note.tags.length > 2)
                                Text(
                                  l10n.moreItemsCount(note.tags.length - 2),
                                  style: AppTypography.caption(colors),
                                ),
                            ],
                          ),
                        )
                      else
                        const Spacer(),
                      Text(
                        updatedLabel,
                        style: AppTypography.caption(colors)
                            .copyWith(fontSize: 11.5),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatReminderBadge(DateTime local, Locale locale) {
    final day = DateFormat('d MMM', locale.toLanguageTag()).format(local);
    return '$day ${CalendarDateUtils.formatTime(local)}';
  }
}

class _NoteChecklistPreview extends StatelessWidget {
  const _NoteChecklistPreview({required this.items});

  final List<ChecklistItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final visible = items.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final item in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Row(
              children: <Widget>[
                Icon(
                  item.isChecked
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 15,
                  color: item.isChecked ? colors.success : colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: item.isChecked
                          ? colors.textTertiary
                          : colors.textSecondary,
                      decoration: item.isChecked
                          ? TextDecoration.lineThrough
                          : null,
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

class _NoteBadgePill extends StatelessWidget {
  const _NoteBadgePill({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12.5, color: foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteMiniTagChip extends StatelessWidget {
  const _NoteMiniTagChip({required this.tag});

  final NoteTag tag;

  @override
  Widget build(BuildContext context) {
    final tagColor = Color(tag.colorHex);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: tagColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        tag.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: tagColor,
        ),
      ),
    );
  }
}
