// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/my_day/domain/my_day_greeting.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/my_day/presentation/weather_l10n.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Blue-gradient Weather & Greeting banner card (`06-SPEC-MA-JOURNEE.md` section 2.2).
class WeatherBannerCard extends StatelessWidget {
  const WeatherBannerCard({
    super.key,
    required this.weatherAsync,
    required this.unit,
    required this.now,
    required this.displayedDate,
    required this.showingTomorrow,
    required this.onTap,
  });

  final AsyncValue<WeatherState> weatherAsync;
  final WeatherUnit unit;
  final DateTime now;
  final DateTime displayedDate;
  final bool showingTomorrow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final localeTag = Localizations.localeOf(context).toLanguageTag();

    final greeting = showingTomorrow
        ? l10n.myDayTomorrowSubtitle
        : MyDayPresentationMapper.greetingText(
            l10n,
            MyDayGreeting.resolvePeriod(now),
          );
    final fullDate = DateFormat('EEEE d MMMM', localeTag).format(displayedDate);

    return MergeSemantics(
      child: Semantics(
        button: true,
        hint: l10n.weatherDetailTitle,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.card),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  colors.weatherGradientStart,
                  colors.weatherGradientEnd,
                ],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: colors.weatherGradientStart.withValues(alpha: 0.24),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: InkWell(
              onTap: onTap,
              splashColor: Colors.white.withValues(alpha: 0.15),
              highlightColor: Colors.white.withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _WeatherTopRow(
                      weatherAsync: weatherAsync,
                      unit: unit,
                      showingTomorrow: showingTomorrow,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      greeting,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.25,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      fullDate,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherTopRow extends StatelessWidget {
  const _WeatherTopRow({
    required this.weatherAsync,
    required this.unit,
    required this.showingTomorrow,
  });

  final AsyncValue<WeatherState> weatherAsync;
  final WeatherUnit unit;
  final bool showingTomorrow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = weatherAsync.asData?.value;

    if (weatherAsync.isLoading && state == null) {
      return Row(
        children: <Widget>[
          const Text(
            '–°',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.0,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      );
    }

    if (state == null || state is WeatherUnconfigured) {
      return _WeatherPromptRow(
        leading: '–°',
        message: '${l10n.weatherTapToSetup} ☀️',
      );
    }

    if (state is WeatherOfflineUnavailable) {
      return _WeatherPromptRow(
        leading: '–°',
        message: l10n.weatherOfflineUnavailable,
      );
    }

    if (state is WeatherPermissionDenied) {
      if (state.cachedSnapshot != null) {
        return _WeatherLoadedRow(
          snapshot: state.cachedSnapshot!,
          unit: unit,
          showingTomorrow: showingTomorrow,
          showUpdatedTime: true,
        );
      }
      return _WeatherPromptRow(
        leading: '–°',
        message: l10n.weatherPermissionDeniedShort,
      );
    }

    final loaded = state as WeatherLoaded;
    return _WeatherLoadedRow(
      snapshot: loaded.snapshot,
      unit: unit,
      showingTomorrow: showingTomorrow,
      showUpdatedTime: loaded.offlineFallback || loaded.snapshot.isStale,
    );
  }
}

class _WeatherPromptRow extends StatelessWidget {
  const _WeatherPromptRow({required this.leading, required this.message});

  final String leading;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Text(
          leading,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            height: 1.0,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.95),
            ),
          ),
        ),
      ],
    );
  }
}

class _WeatherLoadedRow extends StatelessWidget {
  const _WeatherLoadedRow({
    required this.snapshot,
    required this.unit,
    required this.showingTomorrow,
    required this.showUpdatedTime,
  });

  final WeatherSnapshot snapshot;
  final WeatherUnit unit;
  final bool showingTomorrow;
  final bool showUpdatedTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tomorrow = showingTomorrow ? snapshot.tomorrowForecast : null;

    final tempC = tomorrow != null
        ? tomorrow.representativeTempC
        : snapshot.temperatureC;
    final code = tomorrow != null ? tomorrow.weatherCode : snapshot.weatherCode;
    final minC = tomorrow != null ? tomorrow.tempMinC : snapshot.tempMinC;
    final maxC = tomorrow != null ? tomorrow.tempMaxC : snapshot.tempMaxC;

    final descriptor = WmoWeatherMapper.fromCode(code);
    final condition = MyDayPresentationMapper.conditionLabel(l10n, code);
    final city = snapshot.cityName.trim().isNotEmpty
        ? snapshot.cityName.trim()
        : l10n.weatherMyLocation;
    final tempText = WeatherUnitConverter.formatDegrees(tempC, unit);
    final minMaxText = WeatherUnitConverter.formatMinMax(minC, maxC, unit);
    final updatedTime = CalendarDateUtils.formatTime(
      snapshot.fetchedAt.toLocal(),
    );

    final isLargeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    final tempWidget = Text(
      tempText,
      style: const TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        height: 1.0,
        letterSpacing: -0.5,
      ),
    );
    final conditionWidget = Text(
      '$city · $condition ${descriptor.emoji}',
      maxLines: isLargeText ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
    );
    final minMaxWidget = Text(
      minMaxText,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (isLargeText)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: <Widget>[tempWidget, conditionWidget, minMaxWidget],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              tempWidget,
              const SizedBox(width: 10),
              Expanded(child: conditionWidget),
              const SizedBox(width: 8),
              minMaxWidget,
            ],
          ),
        if (showUpdatedTime) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            l10n.weatherUpdatedAt(updatedTime),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ],
      ],
    );
  }
}
