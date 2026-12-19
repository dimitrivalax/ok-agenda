// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Compact 48dp formatting toolbar anchored above the soft keyboard in `NoteEditorScreen`
/// (`08-SPEC-NOTES.md` section 2.4).
class NoteEditorToolbar extends StatelessWidget {
  const NoteEditorToolbar({
    super.key,
    required this.isBold,
    required this.isItalic,
    required this.isUnderline,
    required this.activeHeadingLevel,
    required this.isChecklistActive,
    required this.isBulletActive,
    required this.isNumberedActive,
    required this.onToggleBold,
    required this.onToggleItalic,
    required this.onToggleUnderline,
    required this.onToggleHeading1,
    required this.onToggleHeading2,
    required this.onInsertChecklist,
    required this.onInsertBulletList,
    required this.onInsertNumberedList,
    required this.onAddImage,
  });

  final bool isBold;
  final bool isItalic;
  final bool isUnderline;
  final int? activeHeadingLevel;
  final bool isChecklistActive;
  final bool isBulletActive;
  final bool isNumberedActive;
  final VoidCallback onToggleBold;
  final VoidCallback onToggleItalic;
  final VoidCallback onToggleUnderline;
  final VoidCallback onToggleHeading1;
  final VoidCallback onToggleHeading2;
  final VoidCallback onInsertChecklist;
  final VoidCallback onInsertBulletList;
  final VoidCallback onInsertNumberedList;
  final VoidCallback onAddImage;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.divider, width: 0.9)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: <Widget>[
            _ToolbarIconButton(
              buttonKey: const ValueKey<String>('note_toolbar_bold'),
              tooltip: l10n.noteToolbarBold,
              active: isBold,
              icon: Icons.format_bold_rounded,
              onPressed: onToggleBold,
            ),
            _ToolbarIconButton(
              buttonKey: const ValueKey<String>('note_toolbar_italic'),
              tooltip: l10n.noteToolbarItalic,
              active: isItalic,
              icon: Icons.format_italic_rounded,
              onPressed: onToggleItalic,
            ),
            _ToolbarIconButton(
              buttonKey: const ValueKey<String>('note_toolbar_underline'),
              tooltip: l10n.noteToolbarUnderline,
              active: isUnderline,
              icon: Icons.format_underlined_rounded,
              onPressed: onToggleUnderline,
            ),
            _ToolbarDivider(color: colors.divider),
            _ToolbarTextButton(
              buttonKey: const ValueKey<String>('note_toolbar_h1'),
              tooltip: l10n.noteToolbarHeading1,
              label: 'H1',
              active: activeHeadingLevel == 1,
              onPressed: onToggleHeading1,
            ),
            _ToolbarTextButton(
              buttonKey: const ValueKey<String>('note_toolbar_h2'),
              tooltip: l10n.noteToolbarHeading2,
              label: 'H2',
              active: activeHeadingLevel == 2,
              onPressed: onToggleHeading2,
            ),
            _ToolbarDivider(color: colors.divider),
            _ToolbarIconButton(
              buttonKey: const ValueKey<String>('note_toolbar_checklist'),
              tooltip: l10n.noteToolbarChecklist,
              active: isChecklistActive,
              icon: Icons.check_box_outlined,
              onPressed: onInsertChecklist,
            ),
            _ToolbarIconButton(
              buttonKey: const ValueKey<String>('note_toolbar_bullet'),
              tooltip: l10n.noteToolbarBulletList,
              active: isBulletActive,
              icon: Icons.format_list_bulleted_rounded,
              onPressed: onInsertBulletList,
            ),
            _ToolbarIconButton(
              buttonKey: const ValueKey<String>('note_toolbar_numbered'),
              tooltip: l10n.noteToolbarNumberedList,
              active: isNumberedActive,
              icon: Icons.format_list_numbered_rounded,
              onPressed: onInsertNumberedList,
            ),
            _ToolbarDivider(color: colors.divider),
            _ToolbarIconButton(
              buttonKey: const ValueKey<String>('note_toolbar_image'),
              tooltip: l10n.noteToolbarAddImage,
              active: false,
              icon: Icons.image_outlined,
              onPressed: onAddImage,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolbarDivider extends StatelessWidget {
  const _ToolbarDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: color,
    );
  }
}

class _ToolbarIconButton extends StatelessWidget {
  const _ToolbarIconButton({
    required this.buttonKey,
    required this.tooltip,
    required this.active,
    required this.icon,
    required this.onPressed,
  });

  final Key buttonKey;
  final String tooltip;
  final bool active;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      toggled: active,
      child: IconButton(
        key: buttonKey,
        tooltip: tooltip,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        onPressed: onPressed,
        icon: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: active ? colors.brandPrimaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 20,
            color: active ? colors.brandPrimary : colors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _ToolbarTextButton extends StatelessWidget {
  const _ToolbarTextButton({
    required this.buttonKey,
    required this.tooltip,
    required this.label,
    required this.active,
    required this.onPressed,
  });

  final Key buttonKey;
  final String tooltip;
  final String label;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      button: true,
      toggled: active,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: InkResponse(
          key: buttonKey,
          onTap: onPressed,
          radius: 22,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: active
                      ? colors.brandPrimaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: active ? colors.brandPrimary : colors.textPrimary,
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
