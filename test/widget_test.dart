// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';

void main() {
  testWidgets('OkAgendaApp renders bootstrap smoke screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: OkAgendaApp()));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('bootstrap_title')), findsOneWidget);
    expect(find.text('Ok-Agenda'), findsOneWidget);
  });
}
