import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/data/checklist_repository.dart';
import 'package:my_app/logic/date_key.dart';
import 'package:my_app/main.dart';
import 'package:my_app/models/exercise.dart';
import 'package:my_app/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the app opens on the home screen with the sample routine', (
    tester,
  ) async {
    await tester.pumpWidget(
      ExerciseTrackerApp(repository: InMemoryChecklistRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Exercise Tracker'), findsOneWidget);
    expect(find.text('0 of ${sampleExercises.length} done'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
    expect(find.textContaining('Sample routine'), findsOneWidget);
    // The starter counter app is gone.
    expect(find.byIcon(Icons.add), findsNothing);
  });

  testWidgets('the app shows progress from the storage it is given', (
    tester,
  ) async {
    final repo = InMemoryChecklistRepository();
    await repo.saveCompleted(dateKey(DateTime.now()), {
      sampleExercises.first.id,
    });
    await tester.pumpWidget(ExerciseTrackerApp(repository: repo));
    await tester.pumpAndSettle();

    expect(find.text('1 of ${sampleExercises.length} done'), findsOneWidget);
  });

  testWidgets('the app built by main() saves progress on the device', (
    tester,
  ) async {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});

    // main() is runApp(createApp()); runApp itself is not called here because
    // it would run outside the test's fake clock.
    await tester.pumpWidget(createApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text(sampleExercises.first.name));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('checklist.${dateKey(DateTime.now())}'), [
      sampleExercises.first.id,
    ]);
  });
}
