// SPDX-License-Identifier: EUPL-1.2

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_theme.dart';
import 'package:ok_agenda/core/widgets/ok_bottom_nav_bar.dart';
import 'package:ok_agenda/core/widgets/ok_filter_menu.dart';
import 'package:ok_agenda/core/widgets/ok_floating_add_button.dart';
import 'package:ok_agenda/core/widgets/ok_segmented_pill.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

Widget _wrapWidget({
  required Widget child,
  required ThemeData theme,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return MaterialApp(
    theme: theme,
    locale: const Locale('fr'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: inner!,
    ),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('WCAG 2.1 AA Contrast Ratios (Light & Dark palettes)', () {
    test('AppColors.light meets WCAG AA text and UI contrast thresholds', () {
      const c = AppColors.light;

      // Normal text (>= 4.5:1)
      expect(
        _contrastRatio(c.textPrimary, c.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.textPrimary, c.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.textSecondary, c.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.textSecondary, c.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.textSecondary, c.surfaceVariant),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.brandPrimary, c.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.brandPrimary, c.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.brandPrimary, c.brandPrimaryContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.onBrandPrimary, c.brandPrimary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, c.weatherGradientStart),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, c.weatherGradientEnd),
        greaterThanOrEqualTo(4.5),
      );
      expect(_contrastRatio(c.success, c.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.warning, c.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.danger, c.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.onSuccess, c.success), greaterThanOrEqualTo(4.5));

      // UI components & icons (>= 3.0:1)
      expect(
        _contrastRatio(c.textTertiary, c.surface),
        greaterThanOrEqualTo(3.0),
      );
      expect(
        _contrastRatio(c.textTertiary, c.background),
        greaterThanOrEqualTo(3.0),
      );
    });

    test('AppColors.dark meets WCAG AA text and UI contrast thresholds', () {
      const c = AppColors.dark;

      expect(
        _contrastRatio(c.textPrimary, c.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.textPrimary, c.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.textSecondary, c.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.textSecondary, c.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.textTertiary, c.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.brandPrimary, c.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.onBrandPrimary, c.brandPrimary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, c.weatherGradientStart),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, c.weatherGradientEnd),
        greaterThanOrEqualTo(4.5),
      );
      expect(_contrastRatio(c.success, c.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.onSuccess, c.success), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.warning, c.surface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.danger, c.surface), greaterThanOrEqualTo(4.5));
    });
  });

  group('Core Design System Widgets — Semantics, 48dp Tap Targets & Contrast', () {
    for (final entry in <String, ThemeData>{
      'light': AppTheme.light(),
      'dark': AppTheme.dark(),
    }.entries) {
      testWidgets(
        'OkBottomNavBar meets tap-target, label, and contrast guidelines (${entry.key})',
        (tester) async {
          final handle = tester.ensureSemantics();
          try {
            await tester.pumpWidget(
              _wrapWidget(
                theme: entry.value,
                child: OkBottomNavBar(
                  currentIndex: 1,
                  todayDayNumber: 18,
                  onTap: (_) {},
                ),
              ),
            );
            await tester.pumpAndSettle();

            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          } finally {
            handle.dispose();
          }
        },
      );

      testWidgets(
        'OkSegmentedPill meets tap-target, label, and contrast guidelines (${entry.key})',
        (tester) async {
          final handle = tester.ensureSemantics();
          try {
            await tester.pumpWidget(
              _wrapWidget(
                theme: entry.value,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: OkSegmentedPill<int>(
                    selectedValue: 1,
                    onChanged: (_) {},
                    options: const <OkSegmentOption<int>>[
                      OkSegmentOption<int>(value: 0, label: 'Mois'),
                      OkSegmentOption<int>(value: 1, label: 'Semaine'),
                      OkSegmentOption<int>(value: 2, label: 'Jour'),
                    ],
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          } finally {
            handle.dispose();
          }
        },
      );

      testWidgets(
        'OkFloatingAddButton meets 48dp tap-target and label guidelines (${entry.key})',
        (tester) async {
          final handle = tester.ensureSemantics();
          try {
            await tester.pumpWidget(
              _wrapWidget(
                theme: entry.value,
                child: OkFloatingAddButton(onPressed: () {}),
              ),
            );
            await tester.pumpAndSettle();

            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
          } finally {
            handle.dispose();
          }
        },
      );

      testWidgets(
        'OkFilterMenu meets 48dp tap-target, label, and contrast guidelines (${entry.key})',
        (tester) async {
          final handle = tester.ensureSemantics();
          try {
            await tester.pumpWidget(
              _wrapWidget(
                theme: entry.value,
                child: OkFilterMenu(
                  showIgnoredEvents: true,
                  showTasks: true,
                  showNotes: true,
                  calendars: <CalendarAccount>[
                    CalendarAccount(
                      id: 'local-default',
                      name: 'Mon agenda',
                      colorHex: 0xFFC23614,
                      isVisible: true,
                      createdAt: DateTime.utc(2026, 1, 1),
                    ),
                  ],
                  onShowIgnoredEventsChanged: (_) {},
                  onShowTasksChanged: (_) {},
                  onShowNotesChanged: (_) {},
                  onCalendarVisibilityChanged: (_, _) {},
                ),
              ),
            );
            await tester.pumpAndSettle();

            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          } finally {
            handle.dispose();
          }
        },
      );
    }
  });

  group('TextScaler 2.0x Resilience Across Primary Screens (Light & Dark)', () {
    for (final mode in <AppThemeMode>[AppThemeMode.light, AppThemeMode.dark]) {
      testWidgets(
        'renders all 4 primary tabs without RenderFlex overflow at 2.0x textScaler (${mode.name})',
        (tester) async {
          final env = TestAppEnvironment();
          addTearDown(env.dispose);

          await tester.pumpWidget(
            env.createScope(
              closeDatabaseOnDispose: false,
              child: const MediaQuery(
                data: MediaQueryData(
                  size: Size(412, 915),
                  textScaler: TextScaler.linear(2.0),
                ),
                child: OkAgendaApp(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final container = ProviderScope.containerOf(
            tester.element(find.byType(OkAgendaApp)),
          );
          await container
              .read(settingsControllerProvider.notifier)
              .setThemeMode(mode);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Switch across all 4 tabs under 2.0x textScaler.
          for (final key in const <String>[
            'nav_tab_my_day',
            'nav_tab_tasks',
            'nav_tab_notes',
            'nav_tab_calendar',
          ]) {
            await tester.tap(find.byKey(ValueKey<String>(key)));
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'Overflow or error on $key in ${mode.name} at 2.0x scale',
            );
          }
        },
      );
    }
  });
}
