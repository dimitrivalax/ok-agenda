// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/features/tasks/domain/task_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/presentation/tasks_controller.dart';
import 'package:ok_agenda/features/tasks/presentation/widgets/task_icon_catalog.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Slide-out drawer showing smart task views (`Tout`, `Aujourd'hui`, `Planifiées`, `Terminées`)
/// and CRUD-manageable custom task lists (`07-SPEC-A-FAIRE.md` section 1.2).
class TaskListsDrawer extends ConsumerWidget {
  const TaskListsDrawer({super.key});

  Future<void> _openCreateOrEditListDialog(
    BuildContext context,
    WidgetRef ref, {
    TaskList? existing,
  }) async {
    final result = await showDialog<_TaskListDialogResult>(
      context: context,
      builder: (dialogContext) => _TaskListEditorDialog(existing: existing),
    );
    if (result == null || !context.mounted) {
      return;
    }
    final lists =
        ref.read(taskListsProvider).asData?.value ?? const <TaskList>[];
    await ref
        .read(tasksControllerProvider.notifier)
        .saveTaskList(
          id: existing?.id,
          name: result.name,
          colorHex: result.colorHex,
          iconName: result.iconName,
          sortOrder: existing?.sortOrder ?? lists.length,
          createdAt: existing?.createdAt,
        );
  }

  Future<void> _showListContextMenu(
    BuildContext context,
    WidgetRef ref,
    TaskList list,
  ) async {
    final colors = context.okColors;
    final l10n = context.l10n;
    final action = await showModalBottomSheet<String>(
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
            ListTile(
              key: ValueKey<String>('task_list_menu_edit_${list.id}'),
              leading: Icon(Icons.edit_outlined, color: colors.textPrimary),
              title: Text(l10n.tasksEditList),
              onTap: () => Navigator.of(sheetContext).pop('edit'),
            ),
            ListTile(
              key: ValueKey<String>('task_list_menu_delete_${list.id}'),
              leading: Icon(Icons.delete_outline_rounded, color: colors.danger),
              title: Text(
                l10n.actionDelete,
                style: TextStyle(color: colors.danger),
              ),
              onTap: () => Navigator.of(sheetContext).pop('delete'),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) {
      return;
    }
    if (action == 'edit') {
      await _openCreateOrEditListDialog(context, ref, existing: list);
      return;
    }
    if (action == 'delete') {
      final choice = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.tasksListDeleteTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ListTile(
                key: const ValueKey<String>('task_list_delete_keep_tasks'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.tasksListDeleteKeepTasks),
                onTap: () => Navigator.of(dialogContext).pop(false),
              ),
              ListTile(
                key: const ValueKey<String>('task_list_delete_with_tasks'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.tasksListDeleteWithTasks,
                  style: TextStyle(color: colors.danger),
                ),
                onTap: () => Navigator.of(dialogContext).pop(true),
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
      if (choice != null && context.mounted) {
        await ref
            .read(tasksControllerProvider.notifier)
            .deleteTaskList(list.id, deleteTasks: choice);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final uiState = ref.watch(tasksControllerProvider);
    final notifier = ref.read(tasksControllerProvider.notifier);
    final lists =
        ref.watch(taskListsProvider).asData?.value ?? const <TaskList>[];
    final counts = ref.watch(taskViewCountsProvider);

    return Drawer(
      key: const ValueKey<String>('tasks_lists_drawer'),
      backgroundColor: colors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
              child: Text(
                l10n.tasksDrawerTitle,
                style: AppTypography.pageTitle(colors),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: <Widget>[
                  _DrawerRowTile(
                    tileKey: const ValueKey<String>('drawer_smart_all'),
                    icon: Icons.inbox_outlined,
                    iconColor: colors.brandPrimary,
                    label: l10n.tasksSmartAll,
                    count: counts.allActive,
                    selected:
                        uiState.selectedListId == null &&
                        uiState.smartView == TaskSmartView.all,
                    onTap: () {
                      notifier.selectSmartView(TaskSmartView.all);
                      Navigator.of(context).pop();
                    },
                  ),
                  _DrawerRowTile(
                    tileKey: const ValueKey<String>('drawer_smart_today'),
                    icon: Icons.today_outlined,
                    iconColor: const Color(0xFF2F7CF6),
                    label: l10n.tasksSmartToday,
                    count: counts.today,
                    selected:
                        uiState.selectedListId == null &&
                        uiState.smartView == TaskSmartView.today,
                    onTap: () {
                      notifier.selectSmartView(TaskSmartView.today);
                      Navigator.of(context).pop();
                    },
                  ),
                  _DrawerRowTile(
                    tileKey: const ValueKey<String>('drawer_smart_scheduled'),
                    icon: Icons.calendar_month_outlined,
                    iconColor: const Color(0xFF7E7DF0),
                    label: l10n.tasksSmartScheduled,
                    count: counts.scheduled,
                    selected:
                        uiState.selectedListId == null &&
                        uiState.smartView == TaskSmartView.scheduled,
                    onTap: () {
                      notifier.selectSmartView(TaskSmartView.scheduled);
                      Navigator.of(context).pop();
                    },
                  ),
                  _DrawerRowTile(
                    tileKey: const ValueKey<String>('drawer_smart_completed'),
                    icon: Icons.check_circle_outline_rounded,
                    iconColor: colors.success,
                    label: l10n.tasksSmartCompleted,
                    count: counts.completed,
                    selected:
                        uiState.selectedListId == null &&
                        uiState.smartView == TaskSmartView.completed,
                    onTap: () {
                      notifier.selectSmartView(TaskSmartView.completed);
                      Navigator.of(context).pop();
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Divider(height: 1, color: colors.divider),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                    child: Text(
                      l10n.tasksCustomListsSection.toUpperCase(),
                      style: AppTypography.sectionHeader(colors),
                    ),
                  ),
                  for (final list in lists)
                    _DrawerRowTile(
                      tileKey: ValueKey<String>('drawer_list_${list.id}'),
                      icon: resolveTaskListIcon(list.iconName),
                      iconColor: Color(list.colorHex),
                      label: list.name,
                      count: counts.byListId[list.id] ?? 0,
                      selected: uiState.selectedListId == list.id,
                      onTap: () {
                        notifier.selectCustomList(list.id);
                        Navigator.of(context).pop();
                      },
                      onLongPress: () =>
                          _showListContextMenu(context, ref, list),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.divider),
            Padding(
              padding: const EdgeInsets.all(12),
              child: InkWell(
                key: const ValueKey<String>('drawer_new_list_button'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => _openCreateOrEditListDialog(context, ref),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.add_rounded, color: colors.brandPrimary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.tasksNewList,
                          style: AppTypography.body(colors).copyWith(
                            color: colors.brandPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerRowTile extends StatelessWidget {
  const _DrawerRowTile({
    required this.tileKey,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  final Key tileKey;
  final IconData icon;
  final Color iconColor;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Material(
      color: selected ? colors.brandPrimaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: tileKey,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 22, color: iconColor),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(colors).copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? colors.brandPrimary : colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$count',
                style: AppTypography.caption(colors).copyWith(
                  color: selected ? colors.brandPrimary : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _TaskListDialogResult {
  const _TaskListDialogResult({
    required this.name,
    required this.colorHex,
    required this.iconName,
  });

  final String name;
  final int colorHex;
  final String iconName;
}

class _TaskListEditorDialog extends StatefulWidget {
  const _TaskListEditorDialog({this.existing});

  final TaskList? existing;

  @override
  State<_TaskListEditorDialog> createState() => _TaskListEditorDialogState();
}

class _TaskListEditorDialogState extends State<_TaskListEditorDialog> {
  late final TextEditingController _nameController;
  late int _selectedColorHex;
  late String _selectedIconName;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedColorHex =
        widget.existing?.colorHex ?? AppColors.categoryPalette.first.toARGB32();
    _selectedIconName = widget.existing?.iconName ?? 'list';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(
      _TaskListDialogResult(
        name: name,
        colorHex: _selectedColorHex,
        iconName: _selectedIconName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final canSave = _nameController.text.trim().isNotEmpty;

    return AlertDialog(
      title: Text(
        widget.existing == null ? l10n.tasksNewList : l10n.tasksEditList,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              key: const ValueKey<String>('task_list_name_input'),
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: l10n.tasksListNameHint,
                filled: true,
                fillColor: colors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.tasksListColorLabel,
              style: AppTypography.caption(colors),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppColors.categoryPalette.map((color) {
                final hex = color.toARGB32();
                final isSelected = hex == _selectedColorHex;
                return InkWell(
                  key: ValueKey<String>('task_list_color_$hex'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _selectedColorHex = hex),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: colors.textPrimary, width: 2.5)
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: Colors.white,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.tasksListIconLabel, style: AppTypography.caption(colors)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kTaskListIconNames.map((iconName) {
                final isSelected = iconName == _selectedIconName;
                return InkWell(
                  key: ValueKey<String>('task_list_icon_$iconName'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _selectedIconName = iconName),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Color(_selectedColorHex).withValues(alpha: 0.16)
                          : colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      resolveTaskListIcon(iconName),
                      size: 20,
                      color: isSelected
                          ? Color(_selectedColorHex)
                          : colors.textSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          key: const ValueKey<String>('task_list_save_button'),
          onPressed: canSave ? _submit : null,
          child: Text(
            l10n.actionSave,
            style: TextStyle(
              color: canSave ? colors.brandPrimary : colors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}
