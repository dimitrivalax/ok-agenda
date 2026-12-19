// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';

/// Current-time indicator for Day view (time pill + line) and Week view
/// (leading dot + line), matching `03-DESIGN-SYSTEM.md` section 3.5.
class CurrentTimeLine extends StatelessWidget {
  const CurrentTimeLine.day({
    super.key,
    required this.timeLabel,
    this.gutterWidth = 56,
  }) : _isWeek = false;

  const CurrentTimeLine.week({super.key})
    : _isWeek = true,
      timeLabel = null,
      gutterWidth = 0;

  final bool _isWeek;
  final String? timeLabel;
  final double gutterWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;

    if (_isWeek) {
      return ExcludeSemantics(
        child: IgnorePointer(
          child: Row(
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: colors.brandPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Container(height: 1.5, color: colors.brandPrimary),
              ),
            ],
          ),
        ),
      );
    }

    return IgnorePointer(
      child: Row(
        children: <Widget>[
          SizedBox(
            width: gutterWidth,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.brandPrimary,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  timeLabel ?? '',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.onBrandPrimary,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: Container(height: 1.5, color: colors.brandPrimary)),
        ],
      ),
    );
  }
}
