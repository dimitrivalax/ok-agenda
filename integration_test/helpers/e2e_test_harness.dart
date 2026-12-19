// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart';

/// Launches [OkAgendaApp] inside a deterministic [TestAppEnvironment] with zero
/// network, GPS, or OS permission dependencies.
Future<TestAppEnvironment> launchOkAgenda(
  WidgetTester tester, {
  TestAppEnvironment? environment,
}) async {
  final env = environment ?? TestAppEnvironment();
  await tester.pumpWidget(env.createScope(child: const OkAgendaApp()));
  await tester.pumpAndSettle();
  return env;
}

/// Finds a widget by its string [ValueKey].
Finder byKey(String key) => find.byKey(ValueKey<String>(key));

/// Clears any currently visible [SnackBar] so it does not intercept taps on
/// bottom-anchored controls during fast automated E2E sequences.
Future<void> clearSnackBars(WidgetTester tester) async {
  final scaffolds = find.byType(Scaffold);
  if (scaffolds.evaluate().isNotEmpty) {
    final messenger = ScaffoldMessenger.maybeOf(
      tester.element(scaffolds.first),
    );
    messenger?.clearSnackBars();
    await tester.pumpAndSettle();
  }
}

/// Taps a widget identified by [key] and waits for animations to settle.
Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = byKey(key);
  expect(finder, findsOneWidget, reason: 'Expected widget with key "$key"');
  if (finder.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls [scrollable] until the widget with [key] is visible, then taps it.
Future<void> scrollAndTapKey(
  WidgetTester tester,
  String key, {
  Finder? scrollable,
  double delta = 240,
}) async {
  final finder = byKey(key);
  final targetScrollable = (scrollable ?? find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(finder, delta, scrollable: targetScrollable);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls [scrollable] until [finder] is visible (matching the first hit when
/// multiple candidates may appear on screen).
Future<void> scrollUntilVisibleSafe(
  WidgetTester tester,
  Finder finder, {
  Finder? scrollable,
  double delta = 240,
  int maxScrolls = 40,
}) async {
  final targetScrollable = (scrollable ?? find.byType(Scrollable)).first;
  for (var i = 0; i < maxScrolls; i++) {
    if (finder.evaluate().isNotEmpty) {
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      return;
    }
    await tester.drag(targetScrollable, Offset(0, -delta));
    await tester.pumpAndSettle();
  }
  expect(finder, findsWidgets);
}

/// Enters [text] into a text field identified by [key] and settles.
Future<void> enterTextByKey(
  WidgetTester tester,
  String key,
  String text,
) async {
  final finder = byKey(key);
  expect(finder, findsOneWidget, reason: 'Expected text input "$key"');
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await tester.enterText(finder, text);
  await tester.pumpAndSettle();
}

/// Dismisses the one-time portrait rotation tip dialog shown on first visit to Week view.
Future<void> dismissWeekRotationTipIfVisible(WidgetTester tester) async {
  final okButton = byKey('week_rotation_tip_ok');
  if (okButton.evaluate().isNotEmpty) {
    await tester.tap(okButton);
    await tester.pumpAndSettle();
  }
}

/// Closes an open [Scaffold] drawer cleanly.
Future<void> closeDrawer(WidgetTester tester) async {
  final drawers = find.byType(Drawer);
  if (drawers.evaluate().isNotEmpty) {
    final nav = Navigator.of(tester.element(drawers.first));
    if (nav.canPop()) {
      nav.pop();
      await tester.pumpAndSettle();
    }
  }
}

/// Navigates back cleanly regardless of active locale (FR/EN) or custom back icon.
Future<void> navigateBack(WidgetTester tester) async {
  final candidates = <Finder>[
    byKey('search_back_button'),
    find.byType(BackButton),
    find.byIcon(Icons.arrow_back),
    find.byIcon(Icons.arrow_back_rounded),
    find.byIcon(Icons.arrow_back_ios_new),
  ];
  for (final candidate in candidates) {
    if (candidate.evaluate().isNotEmpty) {
      await tester.tap(candidate.last);
      await tester.pumpAndSettle();
      return;
    }
  }
  await tester.pageBack();
  await tester.pumpAndSettle();
}
