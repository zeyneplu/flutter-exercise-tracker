import 'package:flutter/material.dart';

import '../logic/daily_checklist.dart';
import '../logic/greeting.dart';
import '../models/exercise.dart';

/// Today's greeting, date, progress and exercise checklist.
///
/// Progress is held in memory only for now; it resets when the app restarts.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.exercises,
    this.now = DateTime.now,
    this.name,
    this.showSampleNotice = false,
  });

  final List<Exercise> exercises;

  /// Clock, injectable so tests can pick the time of day.
  final DateTime Function() now;

  /// Optional name for the greeting.
  final String? name;

  /// Shows a note that [exercises] is placeholder data.
  final bool showSampleNotice;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DailyChecklist _checklist = DailyChecklist(exercises: widget.exercises);

  void _toggle(String exerciseId) {
    setState(() => _checklist = _checklist.toggle(exerciseId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = widget.now();
    final checklist = _checklist;

    return Scaffold(
      appBar: AppBar(title: const Text('Exercise Tracker')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greetingFor(today, name: widget.name),
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  MaterialLocalizations.of(context).formatFullDate(today),
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                if (checklist.total == 0)
                  const Text('No exercises set up yet.')
                else ...[
                  Text(
                    '${checklist.completedCount} of ${checklist.total} done',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: checklist.completedCount / checklist.total,
                  ),
                ],
                if (checklist.allDone) ...[
                  const SizedBox(height: 12),
                  Text(
                    'All done for today!',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final exercise in checklist.exercises)
            CheckboxListTile(
              value: checklist.isDone(exercise.id),
              onChanged: (_) => _toggle(exercise.id),
              title: Text(exercise.name),
              subtitle: exercise.detail.isEmpty ? null : Text(exercise.detail),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          if (widget.showSampleNotice)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Sample routine: replace it with the exercises your '
                'physical therapist prescribed.',
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
