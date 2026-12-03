import 'package:flutter/material.dart';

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
      home: const HomeScreen(
        exercises: sampleExercises,
        showSampleNotice: true,
      ),
    );
  }
}
