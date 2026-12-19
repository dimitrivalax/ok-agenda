// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_segmented_pill.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/my_day/presentation/my_day_controller.dart';
import 'package:ok_agenda/features/my_day/presentation/weather_l10n.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Opens the weather detail bottom sheet for today or tomorrow.
Future<void> showWeatherDetailSheet(
  BuildContext context, {
  required bool showingTomorrow,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => WeatherDetailSheet(showingTomorrow: showingTomorrow),
  );
}

/// Opens the Open-Meteo manual city search bottom sheet.
Future<void> showWeatherCitySearchSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const WeatherCitySearchSheet(),
  );
}

/// Bottom sheet displaying current & feels-like temperatures, min/max, WMO icon,
/// tomorrow preview, manual refresh, city picker, and weather settings link
/// (`06-SPEC-MA-JOURNEE.md` section 2.2).
class WeatherDetailSheet extends ConsumerStatefulWidget {
  const WeatherDetailSheet({super.key, required this.showingTomorrow});

  final bool showingTomorrow;

  @override
  ConsumerState<WeatherDetailSheet> createState() => _WeatherDetailSheetState();
}

class _WeatherDetailSheetState extends ConsumerState<WeatherDetailSheet> {
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    if (_isRefreshing) {
      return;
    }
    setState(() => _isRefreshing = true);
    try {
      await ref.read(weatherControllerProvider.notifier).refresh();
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  Future<void> _handleChangeCity() async {
    final navigator = Navigator.of(context);
    navigator.pop();
    await showWeatherCitySearchSheet(navigator.context);
  }

  Future<void> _handleUseGps() async {
    setState(() => _isRefreshing = true);
    try {
      await ref.read(weatherControllerProvider.notifier).enableGpsAndRefresh();
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  void _openSettings() {
    Navigator.of(context).pop();
    context.push('/settings/weather');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final weatherAsync = ref.watch(weatherControllerProvider);
    final weatherState = weatherAsync.asData?.value;

    final WeatherSnapshot? snapshot = switch (weatherState) {
      WeatherLoaded(:final snapshot) => snapshot,
      WeatherPermissionDenied(:final cachedSnapshot) => cachedSnapshot,
      _ => null,
    };

    return Material(
      key: const ValueKey<String>('weather_detail_sheet'),
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: OkSheetHandle()),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      widget.showingTomorrow
                          ? l10n.weatherDetailTomorrowTitle
                          : l10n.weatherDetailTitle,
                      style: AppTypography.pageTitle(colors),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('weather_detail_refresh'),
                    tooltip: l10n.myDayRefreshWeather,
                    onPressed: _isRefreshing ? null : _handleRefresh,
                    icon: _isRefreshing
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.brandPrimary,
                            ),
                          )
                        : Icon(
                            Icons.refresh_rounded,
                            color: colors.brandPrimary,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (snapshot != null)
                _WeatherSnapshotDetailBody(
                  snapshot: snapshot,
                  unit: settings.weatherUnit,
                  showingTomorrow: widget.showingTomorrow,
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    weatherState is WeatherPermissionDenied
                        ? l10n.weatherPermissionDeniedShort
                        : l10n.weatherOfflineUnavailable,
                    style: AppTypography.body(colors)
                        .copyWith(color: colors.textSecondary),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.weatherUnitLabel,
                      style: AppTypography.body(colors),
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
                          key: ValueKey<String>('weather_unit_celsius'),
                          value: WeatherUnit.celsius,
                          label: '°C',
                        ),
                        OkSegmentOption<WeatherUnit>(
                          key: ValueKey<String>('weather_unit_fahrenheit'),
                          value: WeatherUnit.fahrenheit,
                          label: '°F',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey<String>('weather_change_city_button'),
                      onPressed: _handleChangeCity,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        foregroundColor: colors.textPrimary,
                        side: BorderSide(color: colors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                      icon: const Icon(Icons.location_city_rounded, size: 18),
                      label: Text(l10n.weatherChangeCity),
                    ),
                  ),
                  if (!settings.weatherUseGps) ...<Widget>[
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const ValueKey<String>('weather_use_gps_button'),
                        onPressed: _isRefreshing ? null : _handleUseGps,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          foregroundColor: colors.brandPrimary,
                          side: BorderSide(color: colors.brandPrimary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        label: Text(
                          l10n.weatherUseGps,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                key: const ValueKey<String>('weather_settings_link'),
                onPressed: _openSettings,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  foregroundColor: colors.brandPrimary,
                ),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: Text(l10n.weatherSettingsLink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherSnapshotDetailBody extends StatelessWidget {
  const _WeatherSnapshotDetailBody({
    required this.snapshot,
    required this.unit,
    required this.showingTomorrow,
  });

  final WeatherSnapshot snapshot;
  final WeatherUnit unit;
  final bool showingTomorrow;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final tomorrow = snapshot.tomorrowForecast;
    final useTomorrow = showingTomorrow && tomorrow != null;

    final displayTempC = useTomorrow
        ? tomorrow.representativeTempC
        : snapshot.temperatureC;
    final displayCode = useTomorrow
        ? tomorrow.weatherCode
        : snapshot.weatherCode;
    final minC = useTomorrow ? tomorrow.tempMinC : snapshot.tempMinC;
    final maxC = useTomorrow ? tomorrow.tempMaxC : snapshot.tempMaxC;
    final descriptor = WmoWeatherMapper.fromCode(displayCode);
    final condition = MyDayPresentationMapper.conditionLabel(l10n, displayCode);
    final city = snapshot.cityName.trim().isNotEmpty
        ? snapshot.cityName.trim()
        : l10n.weatherMyLocation;
    final updatedTime = CalendarDateUtils.formatTime(
      snapshot.fetchedAt.toLocal(),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      colors.weatherGradientStart,
                      colors.weatherGradientEnd,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  MyDayPresentationMapper.conditionIcon(displayCode),
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(city, style: AppTypography.cardTitle(colors)),
                    const SizedBox(height: 2),
                    Text(
                      '$condition ${descriptor.emoji}',
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                WeatherUnitConverter.formatWithUnit(displayTempC, unit),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: colors.divider),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              if (!useTomorrow) ...<Widget>[
                Expanded(
                  child: _WeatherMetricTile(
                    label: l10n.weatherFeelsLike(
                      WeatherUnitConverter.formatWithUnit(
                        snapshot.effectiveApparentTemperatureC,
                        unit,
                      ),
                    ),
                    icon: Icons.thermostat_rounded,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: _WeatherMetricTile(
                  label:
                      '${l10n.weatherMinMaxLabel} · ${WeatherUnitConverter.formatMinMax(minC, maxC, unit)}',
                  icon: Icons.swap_vert_rounded,
                ),
              ),
            ],
          ),
          if (!showingTomorrow && tomorrow != null) ...<Widget>[
            const SizedBox(height: 12),
            Divider(height: 1, color: colors.divider),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Text(
                  l10n.weatherTomorrowForecastLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${MyDayPresentationMapper.conditionLabel(l10n, tomorrow.weatherCode)} ${WmoWeatherMapper.fromCode(tomorrow.weatherCode).emoji}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  WeatherUnitConverter.formatMinMax(
                    tomorrow.tempMinC,
                    tomorrow.tempMaxC,
                    unit,
                  ),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(
            l10n.weatherUpdatedAt(updatedTime),
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _WeatherMetricTile extends StatelessWidget {
  const _WeatherMetricTile({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: colors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: colors.textPrimary),
          ),
        ),
      ],
    );
  }
}

/// Manual city search bottom sheet backed by Open-Meteo Geocoding API
/// (`06-SPEC-MA-JOURNEE.md` section 3.1).
class WeatherCitySearchSheet extends ConsumerStatefulWidget {
  const WeatherCitySearchSheet({super.key});

  @override
  ConsumerState<WeatherCitySearchSheet> createState() =>
      _WeatherCitySearchSheetState();
}

class _WeatherCitySearchSheetState
    extends ConsumerState<WeatherCitySearchSheet> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<GeocodingCity> _results = const <GeocodingCity>[];
  bool _isLoading = false;
  bool _hasError = false;
  bool _hasSearched = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() {
        _results = const <GeocodingCity>[];
        _isLoading = false;
        _hasError = false;
        _hasSearched = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      unawaited(_runSearch(trimmed));
    });
  }

  Future<void> _runSearch(String query) async {
    final language = Localizations.localeOf(context).languageCode;
    setState(() {
      _isLoading = true;
      _hasError = false;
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
        _isLoading = false;
        _hasSearched = true;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _results = const <GeocodingCity>[];
        _isLoading = false;
        _hasError = true;
        _hasSearched = true;
      });
    }
  }

  Future<void> _selectCity(GeocodingCity city) async {
    await ref.read(weatherControllerProvider.notifier).selectManualCity(city);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Material(
      key: const ValueKey<String>('weather_city_search_sheet'),
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset + 20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: OkSheetHandle()),
              const SizedBox(height: 12),
              Text(
                l10n.weatherCitySearchTitle,
                style: AppTypography.pageTitle(colors),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey<String>('weather_city_search_input'),
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: _onQueryChanged,
                onSubmitted: (value) {
                  if (value.trim().length >= 2) {
                    unawaited(_runSearch(value.trim()));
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
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_hasError)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l10n.weatherCitySearchError,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.textSecondary),
                  ),
                )
              else if (_hasSearched && _results.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l10n.weatherCityNoResults,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.textSecondary),
                  ),
                )
              else if (_results.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _results.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colors.divider,
                    ),
                    itemBuilder: (context, index) {
                      final city = _results[index];
                      return ListTile(
                        key: ValueKey<String>('weather_city_result_$index'),
                        leading: Icon(
                          Icons.location_on_outlined,
                          color: colors.brandPrimary,
                        ),
                        title: Text(
                          city.name,
                          style: AppTypography.cardTitle(colors),
                        ),
                        subtitle: city.regionLabel.isNotEmpty
                            ? Text(
                                city.regionLabel,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colors.textSecondary,
                                ),
                              )
                            : null,
                        onTap: () => unawaited(_selectCity(city)),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
