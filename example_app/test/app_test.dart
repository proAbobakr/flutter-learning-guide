import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_flow/app.dart';
import 'package:task_flow/core/providers.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        retry: (_, _) => null,
        child: const TaskFlowApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
  }

  testWidgets('adds a task from the bottom sheet', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Ship it');
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    expect(find.text('Ship it'), findsOneWidget);
  });

  testWidgets('every State Lab counter increments', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('State Lab'));
    await tester.pumpAndSettle();

    for (final name in ['setState', 'Provider', 'Riverpod', 'BLoC']) {
      await tester.tap(find.byTooltip('Increment $name'));
      await tester.pumpAndSettle();
    }

    expect(find.text('1'), findsNWidgets(4));
  });
}
