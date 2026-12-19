// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Circular floating `+` action button styled after Honor MagicOS
/// (`03-DESIGN-SYSTEM.md` section 3.3).
class OkFloatingAddButton extends StatelessWidget {
  const OkFloatingAddButton({
    super.key = const ValueKey<String>('fab_add'),
    required this.onPressed,
    this.tooltip,
  });

  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = tooltip ?? context.l10n.actionAdd;

    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Material(
          color: isDark ? colors.surfaceVariant : colors.surface,
          elevation: 6,
          shadowColor: Colors.black.withValues(alpha: 0.14),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Tooltip(
              message: label,
              excludeFromSemantics: true,
              child: Center(
                child: Icon(
                  Icons.add_rounded,
                  size: 30,
                  color: colors.brandPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
