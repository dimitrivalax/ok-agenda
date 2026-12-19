// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// 4-tab bottom navigation bar (`03-DESIGN-SYSTEM.md` section 3.1).
class OkBottomNavBar extends StatelessWidget {
  const OkBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.todayDayNumber,
    required this.onTap,
  });

  final int currentIndex;
  final int todayDayNumber;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.divider, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _NavBarTabItem(
                  key: const ValueKey<String>('nav_tab_calendar'),
                  label: l10n.navEvents,
                  isActive: currentIndex == 0,
                  onTap: () => onTap(0),
                  icon: _CalendarTabIcon(isActive: currentIndex == 0),
                ),
              ),
              Expanded(
                child: _NavBarTabItem(
                  key: const ValueKey<String>('nav_tab_my_day'),
                  label: l10n.navMyDay,
                  isActive: currentIndex == 1,
                  onTap: () => onTap(1),
                  icon: _MyDayTabIcon(
                    dayNumber: todayDayNumber,
                    isActive: currentIndex == 1,
                  ),
                ),
              ),
              Expanded(
                child: _NavBarTabItem(
                  key: const ValueKey<String>('nav_tab_tasks'),
                  label: l10n.navTasks,
                  isActive: currentIndex == 2,
                  onTap: () => onTap(2),
                  icon: Icon(
                    currentIndex == 2
                        ? Icons.check_circle_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 24,
                    color: currentIndex == 2
                        ? colors.brandPrimary
                        : colors.textTertiary,
                  ),
                ),
              ),
              Expanded(
                child: _NavBarTabItem(
                  key: const ValueKey<String>('nav_tab_notes'),
                  label: l10n.navNotes,
                  isActive: currentIndex == 3,
                  onTap: () => onTap(3),
                  icon: Icon(
                    currentIndex == 3
                        ? Icons.sticky_note_2_rounded
                        : Icons.sticky_note_2_outlined,
                    size: 24,
                    color: currentIndex == 3
                        ? colors.brandPrimary
                        : colors.textTertiary,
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

class _NavBarTabItem extends StatelessWidget {
  const _NavBarTabItem({
    super.key,
    required this.label,
    required this.isActive,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              icon,
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    color: isActive
                        ? colors.brandPrimary
                        : colors.textSecondary,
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

class _CalendarTabIcon extends StatelessWidget {
  const _CalendarTabIcon({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Icon(
      isActive ? Icons.calendar_today_rounded : Icons.calendar_today_outlined,
      size: 23,
      color: isActive ? colors.brandPrimary : colors.textTertiary,
    );
  }
}

class _MyDayTabIcon extends StatelessWidget {
  const _MyDayTabIcon({required this.dayNumber, required this.isActive});

  final int dayNumber;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final accent = isActive ? colors.brandPrimary : colors.textTertiary;

    return Container(
      width: 23,
      height: 23,
      decoration: BoxDecoration(
        color: isActive ? accent : Colors.transparent,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: accent, width: 1.8),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$dayNumber',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: isActive ? colors.onBrandPrimary : accent,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
