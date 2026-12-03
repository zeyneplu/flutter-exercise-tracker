import 'package:flutter/material.dart';

import 'data/checklist_repository.dart';
import 'data/shared_preferences_checklist_repository.dart';
import 'models/exercise.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(createApp());
}

/// The app as it ships. Progress is stored on the device, so it survives
/// restarting the app.
ExerciseTrackerApp createApp() =>
    ExerciseTrackerApp(repository: SharedPreferencesChecklistRepository());

class ExerciseTrackerApp extends StatelessWidget {
  const ExerciseTrackerApp({super.key, required this.repository});

  /// Where daily progress is loaded from and saved to.
  final ChecklistRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exercise Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: HomeScreen(
        exercises: sampleExercises,
        repository: repository,
        showSampleNotice: true,
      ),
    );
  }
}
