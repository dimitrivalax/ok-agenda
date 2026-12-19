// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';

/// Single segment descriptor for [OkSegmentedPill].
@immutable
final class OkSegmentOption<T> {
  const OkSegmentOption({required this.value, required this.label, this.key});

  final T value;
  final String label;
  final Key? key;
}

/// Pill-shaped segmented control with animated selection indicator
/// (`03-DESIGN-SYSTEM.md` section 3.2).
class OkSegmentedPill<T> extends StatelessWidget {
  const OkSegmentedPill({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
  }) : assert(options.length >= 2);

  final List<OkSegmentOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final selectedIndex = options.indexWhere((o) => o.value == selectedValue);
    final effectiveIndex = selectedIndex < 0 ? 0 : selectedIndex;
    final count = options.length;
    final alignmentX = count > 1
        ? -1.0 + (2.0 * effectiveIndex) / (count - 1)
        : 0.0;

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / count;
          return IntrinsicHeight(
            child: Stack(
              children: <Widget>[
                AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment(alignmentX, 0),
                  child: Container(
                    width: segmentWidth,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: colors.surfaceSelectedPill,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: <Widget>[
                    for (final option in options)
                      Expanded(
                        child: _SegmentItem<T>(
                          key: option.key,
                          label: option.label,
                          isSelected: option.value == selectedValue,
                          onTap: () => onChanged(option.value),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SegmentItem<T> extends StatelessWidget {
  const _SegmentItem({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? colors.textPrimary
                        : colors.textSecondary,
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
