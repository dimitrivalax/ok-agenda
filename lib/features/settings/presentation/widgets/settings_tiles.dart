// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';

/// Uppercase section heading above an `OkGroupedCard` (`09-SPEC-TRANSVERSAL.md`).
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Semantics(
        header: true,
        child: Text(title, style: AppTypography.sectionHeader(colors)),
      ),
    );
  }
}

/// Interactive settings row with a trailing value label and chevron.
class SettingsValueTile extends StatelessWidget {
  const SettingsValueTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailingValue,
    this.leading,
    this.showChevron = true,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? trailingValue;
  final Widget? leading;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPaddingHorizontal,
            vertical: 12,
          ),
          child: Row(
            children: <Widget>[
              if (leading != null) ...<Widget>[
                leading!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(title, style: AppTypography.cardTitle(colors)),
                    if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: AppTypography.body(
                          colors,
                        ).copyWith(fontSize: 13, color: colors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailingValue != null &&
                  trailingValue!.isNotEmpty) ...<Widget>[
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    trailingValue!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppTypography.body(colors)
                        .copyWith(color: colors.textSecondary),
                  ),
                ),
              ],
              if (showChevron) ...<Widget>[
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: colors.textTertiary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive settings row containing a labeled Material 3 [Switch].
class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.switchKey,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Key? switchKey;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged != null ? () => onChanged!(!value) : null,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPaddingHorizontal,
              vertical: 10,
            ),
            child: Row(
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  leading!,
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(title, style: AppTypography.cardTitle(colors)),
                      if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          style: AppTypography.body(
                            colors,
                          ).copyWith(fontSize: 13, color: colors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  key: switchKey,
                  value: value,
                  onChanged: onChanged,
                  activeThumbColor: colors.onBrandPrimary,
                  activeTrackColor: colors.brandPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
