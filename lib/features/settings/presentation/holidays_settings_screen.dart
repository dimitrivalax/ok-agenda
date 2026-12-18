// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_grouped_card.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/holiday_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/settings/presentation/widgets/settings_tiles.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Public holidays settings sub-screen (`/settings/holidays`,
/// `09-SPEC-TRANSVERSAL.md` section 2.1).
class HolidaysSettingsScreen extends ConsumerWidget {
  const HolidaysSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final holidayService = ref.watch(holidayServiceProvider);
    final currentYear = ref.watch(clockProvider).now().year;

    final parsed = HolidayService.parseCountryAndRegion(
      settings.holidayCountryCode,
    );
    final isAlsaceEnabled =
        parsed.regionCode == FranceHolidayCalculator.alsaceMoselleRegionCode;
    final supportedCountries = holidayService.supportedCountries;
    final previewHolidays = settings.holidaysEnabled
        ? holidayService.getHolidaysForYear(
            currentYear,
            countryCode: settings.holidayCountryCode,
          )
        : const <HolidayEntry>[];

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          l10n.settingsHolidaysTitle,
          style: AppTypography.pageTitle(colors),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          12,
          AppSpacing.screenHorizontal,
          32,
        ),
        children: <Widget>[
          OkGroupedCard(
            children: <Widget>[
              SettingsSwitchTile(
                title: l10n.settingsHolidaysEnableSwitch,
                switchKey: const ValueKey<String>(
                  'settings_holidays_enabled_switch',
                ),
                value: settings.holidaysEnabled,
                onChanged: (value) {
                  unawaited(
                    ref
                        .read(settingsControllerProvider.notifier)
                        .setHolidaysEnabled(value),
                  );
                },
              ),
            ],
          ),
          if (settings.holidaysEnabled) ...<Widget>[
            SettingsSectionHeader(
              title: l10n.settingsHolidaysCountryTitle.toUpperCase(),
            ),
            OkGroupedCard(
              children: <Widget>[
                for (final countryCode in supportedCountries)
                  ListTile(
                    key: ValueKey<String>(
                      'settings_holiday_country_$countryCode',
                    ),
                    title: Text(
                      countryCode == FranceHolidayCalculator.frCountryCode
                          ? l10n.settingsHolidaysFrance
                          : countryCode,
                      style: AppTypography.cardTitle(colors),
                    ),
                    trailing: parsed.countryCode == countryCode
                        ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                        : null,
                    onTap: () {
                      unawaited(
                        ref
                            .read(settingsControllerProvider.notifier)
                            .setHolidayCountryCode(countryCode),
                      );
                    },
                  ),
                if (parsed.countryCode == FranceHolidayCalculator.frCountryCode)
                  SettingsSwitchTile(
                    title: l10n.settingsHolidaysAlsaceTitle,
                    subtitle: l10n.settingsHolidaysAlsaceSubtitle,
                    switchKey: const ValueKey<String>(
                      'settings_holidays_alsace_switch',
                    ),
                    value: isAlsaceEnabled,
                    onChanged: (enableAlsace) {
                      final nextCode = enableAlsace
                          ? FranceHolidayCalculator.alsaceMoselleRegionCode
                          : FranceHolidayCalculator.frCountryCode;
                      unawaited(
                        ref
                            .read(settingsControllerProvider.notifier)
                            .setHolidayCountryCode(nextCode),
                      );
                    },
                  ),
              ],
            ),
            if (previewHolidays.isNotEmpty) ...<Widget>[
              SettingsSectionHeader(
                title: l10n.settingsHolidaysPreviewSection(currentYear),
              ),
              OkGroupedCard(
                children: <Widget>[
                  for (final holiday in previewHolidays)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.cardPaddingHorizontal,
                        vertical: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              holiday.name,
                              style: AppTypography.body(colors),
                            ),
                          ),
                          Text(
                            CalendarDateUtils.formatLongDate(
                              DateTime(
                                holiday.date.year,
                                holiday.date.month,
                                holiday.date.day,
                              ),
                              locale,
                            ),
                            style: AppTypography.caption(colors),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
