import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/main.dart';
import 'package:my_app/models/exercise.dart';
import 'package:my_app/screens/home_screen.dart';

void main() {
  testWidgets('the app opens on the home screen with the sample routine', (
    tester,
  ) async {
    await tester.pumpWidget(const ExerciseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Exercise Tracker'), findsOneWidget);
    expect(find.text('0 of ${sampleExercises.length} done'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
    expect(find.textContaining('Sample routine'), findsOneWidget);
    // The starter counter app is gone.
    expect(find.byIcon(Icons.add), findsNothing);
  });
}
