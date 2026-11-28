import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitly/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shows sample habits and toggles one for today', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MaterialApp(home: HabitsPage(now: DateTime(2026, 11, 28))));
    await tester.pumpAndSettle();
    expect(find.text('Read 20 pages'), findsOneWidget);
    expect(find.text('2 of 4 done'), findsOneWidget);
    await tester.tap(find.byKey(const Key('toggle-b')));
    await tester.pump();
    expect(find.text('3 of 4 done'), findsOneWidget);
  });
}
