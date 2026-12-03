import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/data/shared_preferences_checklist_repository.dart';
import 'package:my_app/models/exercise.dart';
import 'package:my_app/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const exercises = [
  Exercise(id: 'squats', name: 'Squats', detail: '2 x 10'),
  Exercise(id: 'walk', name: 'Walk', detail: '10 min'),
];

Widget freshApp(Key key) => MaterialApp(
  key: key,
  home: HomeScreen(
    exercises: exercises,
    // A new repository each time, as main() creates after a restart.
    repository: SharedPreferencesChecklistRepository(),
    now: () => DateTime(2026, 3, 10, 9),
  ),
);

void main() {
  testWidgets('a tick survives restarting the app', (tester) async {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(freshApp(const ValueKey('run 1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Walk'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(freshApp(const ValueKey('run 2')));
    await tester.pumpAndSettle();

    final walk = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Walk'),
    );
    expect(walk.value, isTrue);
    expect(find.text('1 of 2 done'), findsOneWidget);
  });
}
