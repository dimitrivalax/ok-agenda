// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';

/// Rounded `surface` card grouping rows separated by thin indented dividers
/// (`03-DESIGN-SYSTEM.md` section 3.4).
class OkGroupedCard extends StatelessWidget {
  const OkGroupedCard({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
    this.dividerIndent = AppSpacing.lg,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final separated = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      separated.add(children[i]);
      if (i < children.length - 1) {
        separated.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: dividerIndent,
            endIndent: dividerIndent,
            color: colors.divider,
          ),
        );
      }
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: separated,
        ),
      ),
    );
  }
}
