import 'package:flutter/material.dart';

import 'data/checklist_repository.dart';
import 'models/exercise.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ExerciseTrackerApp());
}

class ExerciseTrackerApp extends StatelessWidget {
  const ExerciseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exercise Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: HomeScreen(
        exercises: sampleExercises,
        // In memory only for now: progress resets when the app restarts.
        repository: InMemoryChecklistRepository(),
        showSampleNotice: true,
      ),
    );
  }
}
