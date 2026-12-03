import 'dart:async';

import 'package:flutter/material.dart';

import '../data/checklist_repository.dart';
import '../logic/daily_checklist.dart';
import '../logic/date_key.dart';
import '../logic/greeting.dart';
import '../models/exercise.dart';

/// Today's greeting, date, progress and exercise checklist.
///
/// If the app stays open across midnight (or returns from the background on a
/// new day), the screen switches to that day's checklist.
///
/// Progress for today is loaded from and saved to [HomeScreen.repository].
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.exercises,
    required this.repository,
    this.now = DateTime.now,
    this.name,
    this.showSampleNotice = false,
  });

  final List<Exercise> exercises;

  /// Where each day's progress is loaded from and saved to.
  final ChecklistRepository repository;

  /// Clock, injectable so tests can pick the time of day.
  final DateTime Function() now;

  /// Optional name for the greeting.
  final String? name;

  /// Shows a note that [exercises] is placeholder data.
  final bool showSampleNotice;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  /// How often to check whether the day has changed while the app is open.
  static const _dayCheckInterval = Duration(minutes: 1);

  /// Storage key of the day on screen; set by [_load].
  late String _dateKey;

  /// Null while loading or after a failed load.
  DailyChecklist? _checklist;
  Object? _loadError;
  bool _loading = false;
  bool _saving = false;
  Timer? _dayCheckTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _dayCheckTimer = Timer.periodic(_dayCheckInterval, (_) => _checkDay());
    _load();
  }

  @override
  void dispose() {
    _dayCheckTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkDay();
  }

  /// Moves to the new day's checklist once the date changes; otherwise just
  /// rebuilds so the greeting follows the clock. Waits while a load or save is
  /// running, so a late save still lands on the day it was made for; the next
  /// check catches up.
  void _checkDay() {
    if (!mounted || _loading || _saving) return;
    if (dateKey(widget.now()) != _dateKey) {
      _load();
    } else {
      setState(() {});
    }
  }

  /// Loads the progress of the current day (also used by Retry).
  Future<void> _load() async {
    final key = dateKey(widget.now());
    setState(() {
      _dateKey = key;
      _loading = true;
      _checklist = null;
      _loadError = null;
    });
    try {
      final completed = await widget.repository.loadCompleted(key);
      if (!mounted) return;
      setState(() {
        _checklist = DailyChecklist(
          exercises: widget.exercises,
          completed: completed,
        );
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    } finally {
      _loading = false;
    }
  }

  /// Saves first and only then shows the change, so the screen never shows
  /// progress that was not stored. Taps during a save are ignored.
  Future<void> _toggle(String exerciseId) async {
    final current = _checklist;
    if (current == null || _saving) return;
    final next = current.toggle(exerciseId);
    _saving = true;
    try {
      await widget.repository.saveCompleted(_dateKey, next.completedIds);
      if (!mounted) return;
      setState(() => _checklist = next);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text("Couldn't save your progress. Please try again."),
          ),
        );
    } finally {
      _saving = false;
    }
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
                if (_loadError != null) ...[
                  const Text("Couldn't load today's progress."),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: _load, child: const Text('Retry')),
                ] else if (checklist == null)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (checklist.total == 0)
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
                if (checklist != null && checklist.allDone) ...[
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
          if (checklist != null)
            for (final exercise in checklist.exercises)
              CheckboxListTile(
                value: checklist.isDone(exercise.id),
                onChanged: (_) => _toggle(exercise.id),
                title: Text(exercise.name),
                subtitle: exercise.detail.isEmpty
                    ? null
                    : Text(exercise.detail),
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
