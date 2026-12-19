// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';

/// Centered pill drag handle used on bottom sheets and the Month view drawer
/// (`03-DESIGN-SYSTEM.md` section 3.7).
class OkSheetHandle extends StatelessWidget {
  const OkSheetHandle({
    super.key,
    this.semanticLabel,
    this.verticalPadding = 10,
  });

  final String? semanticLabel;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final bar = Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: colors.textTertiary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: bar);
    }
    return Semantics(label: semanticLabel, child: bar);
  }
}
