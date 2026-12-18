// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/permissions/permission_dialogs.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/permissions/permission_providers.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_grouped_card.dart';
import 'package:ok_agenda/core/widgets/ok_segmented_pill.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/my_day/presentation/my_day_controller.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/settings/presentation/widgets/settings_tiles.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Weather settings sub-screen (`/settings/weather`,
/// `09-SPEC-TRANSVERSAL.md` section 2.5).
class WeatherSettingsScreen extends ConsumerStatefulWidget {
  const WeatherSettingsScreen({super.key});

  @override
  ConsumerState<WeatherSettingsScreen> createState() =>
      _WeatherSettingsScreenState();
}

class _WeatherSettingsScreenState extends ConsumerState<WeatherSettingsScreen> {
  final TextEditingController _cityController = TextEditingController();
  final FocusNode _cityFocusNode = FocusNode();

  Timer? _debounce;
  List<GeocodingCity> _results = const <GeocodingCity>[];
  bool _isSearching = false;
  bool _hasSearchError = false;
  bool _hasSearched = false;
  bool _gpsDeniedHintVisible = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _cityController.dispose();
    _cityFocusNode.dispose();
    super.dispose();
  }

  Future<void> _selectGpsMode() async {
    final permissionService = ref.read(permissionServiceProvider);
    final result = await permissionService.requestJustInTime(
      AppPermissionType.location,
      onRationale: (perm) => showPermissionRationaleDialog(context, perm),
    );
    if (!mounted) {
      return;
    }

    if (result.isGranted) {
      setState(() => _gpsDeniedHintVisible = false);
      await ref.read(weatherControllerProvider.notifier).enableGpsAndRefresh();
      return;
    }

    // Graceful degradation (`09-SPEC-TRANSVERSAL.md` section 3):
    // smoothly redirect user to manual city selection.
    await ref.read(settingsControllerProvider.notifier).setWeatherUseGps(false);
    if (!mounted) {
      return;
    }
    setState(() => _gpsDeniedHintVisible = true);
    _cityFocusNode.requestFocus();

    if (result.shouldOpenSettings && !result.rationaleCancelled) {
      await showPermissionDeniedDialog(
        context,
        permission: AppPermissionType.location,
        onOpenSettings: permissionService.openSystemSettings,
        fallbackActionLabel: context.l10n.settingsWeatherManualMode,
        onFallbackAction: _cityFocusNode.requestFocus,
      );
    }
  }

  Future<void> _selectManualMode() async {
    await ref.read(settingsControllerProvider.notifier).setWeatherUseGps(false);
    if (mounted) {
      _cityFocusNode.requestFocus();
    }
  }

  void _onCityQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() {
        _results = const <GeocodingCity>[];
        _isSearching = false;
        _hasSearchError = false;
        _hasSearched = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      unawaited(_runCitySearch(trimmed));
    });
  }

  Future<void> _runCitySearch(String query) async {
    final language = Localizations.localeOf(context).languageCode;
    setState(() {
      _isSearching = true;
      _hasSearchError = false;
    });
    try {
      final cities = await ref
          .read(weatherControllerProvider.notifier)
          .searchCities(query, language: language);
      if (!mounted) {
        return;
      }
      setState(() {
        _results = cities;
        _isSearching = false;
        _hasSearched = true;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _results = const <GeocodingCity>[];
        _isSearching = false;
        _hasSearchError = true;
        _hasSearched = true;
      });
    }
  }

  Future<void> _pickCity(GeocodingCity city) async {
    await ref.read(weatherControllerProvider.notifier).selectManualCity(city);
    if (!mounted) {
      return;
    }
    _cityController.clear();
    setState(() {
      _results = const <GeocodingCity>[];
      _hasSearched = false;
      _hasSearchError = false;
      _gpsDeniedHintVisible = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.weatherRefreshedMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final manualCityLabel =
        settings.weatherManualCity?.trim().isNotEmpty == true
        ? settings.weatherManualCity!
        : l10n.settingsWeatherManualUnset;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          l10n.settingsWeatherTitle,
          style: AppTypography.pageTitle(colors),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          32,
        ),
        children: <Widget>[
          SettingsSectionHeader(title: l10n.settingsWeatherModeSection),
          OkGroupedCard(
            children: <Widget>[
              ListTile(
                key: const ValueKey<String>('settings_weather_gps_tile'),
                title: Text(
                  l10n.settingsWeatherGpsMode,
                  style: AppTypography.cardTitle(colors),
                ),
                subtitle: Text(
                  l10n.settingsWeatherGpsSubtitle,
                  style: AppTypography.body(colors)
                      .copyWith(fontSize: 13, color: colors.textSecondary),
                ),
                trailing: settings.weatherUseGps
                    ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                    : null,
                onTap: () => unawaited(_selectGpsMode()),
              ),
              ListTile(
                key: const ValueKey<String>('settings_weather_manual_tile'),
                title: Text(
                  l10n.settingsWeatherManualMode,
                  style: AppTypography.cardTitle(colors),
                ),
                subtitle: Text(
                  manualCityLabel,
                  style: AppTypography.body(colors)
                      .copyWith(fontSize: 13, color: colors.textSecondary),
                ),
                trailing: !settings.weatherUseGps
                    ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                    : null,
                onTap: () => unawaited(_selectManualMode()),
              ),
              if (_gpsDeniedHintVisible)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Container(
                    key: const ValueKey<String>(
                      'settings_weather_gps_denied_hint',
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.brandPrimaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      l10n.settingsWeatherGpsDeniedHint,
                      style: AppTypography.body(colors).copyWith(fontSize: 13),
                    ),
                  ),
                ),
              if (!settings.weatherUseGps)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextField(
                        key: const ValueKey<String>(
                          'settings_weather_city_input',
                        ),
                        controller: _cityController,
                        focusNode: _cityFocusNode,
                        textInputAction: TextInputAction.search,
                        onChanged: _onCityQueryChanged,
                        onSubmitted: (value) {
                          if (value.trim().length >= 2) {
                            unawaited(_runCitySearch(value.trim()));
                          }
                        },
                        decoration: InputDecoration(
                          hintText: l10n.weatherCitySearchHint,
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: colors.textSecondary,
                          ),
                          filled: true,
                          fillColor: colors.surfaceVariant,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      if (_isSearching)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_hasSearchError)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            l10n.weatherCitySearchError,
                            style: AppTypography.body(colors)
                                .copyWith(color: colors.textSecondary),
                          ),
                        )
                      else if (_hasSearched && _results.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            l10n.weatherCityNoResults,
                            style: AppTypography.body(colors)
                                .copyWith(color: colors.textSecondary),
                          ),
                        )
                      else if (_results.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            children: <Widget>[
                              for (var i = 0; i < _results.length; i++)
                                ListTile(
                                  key: ValueKey<String>(
                                    'settings_weather_city_result_$i',
                                  ),
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    Icons.location_on_outlined,
                                    color: colors.brandPrimary,
                                  ),
                                  title: Text(
                                    _results[i].name,
                                    style: AppTypography.cardTitle(colors),
                                  ),
                                  subtitle: _results[i].regionLabel.isNotEmpty
                                      ? Text(
                                          _results[i].regionLabel,
                                          style: AppTypography.caption(colors),
                                        )
                                      : null,
                                  onTap: () =>
                                      unawaited(_pickCity(_results[i])),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),

          SettingsSectionHeader(title: l10n.settingsWeatherUnitSection),
          OkGroupedCard(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.weatherUnitLabel,
                      style: AppTypography.cardTitle(colors),
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    child: OkSegmentedPill<WeatherUnit>(
                      selectedValue: settings.weatherUnit,
                      onChanged: (unit) {
                        unawaited(
                          ref
                              .read(settingsControllerProvider.notifier)
                              .setWeatherUnit(unit),
                        );
                      },
                      options: const <OkSegmentOption<WeatherUnit>>[
                        OkSegmentOption<WeatherUnit>(
                          key: ValueKey<String>(
                            'settings_weather_unit_celsius',
                          ),
                          value: WeatherUnit.celsius,
                          label: '°C',
                        ),
                        OkSegmentOption<WeatherUnit>(
                          key: ValueKey<String>(
                            'settings_weather_unit_fahrenheit',
                          ),
                          value: WeatherUnit.fahrenheit,
                          label: '°F',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.settingsAboutOpenMeteoSubtitle,
              style: AppTypography.caption(colors),
            ),
          ),
        ],
      ),
    );
  }
}
