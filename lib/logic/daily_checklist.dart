import '../models/exercise.dart';

/// Which of today's exercises are done. Immutable: [toggle] returns a new
/// checklist.
class DailyChecklist {
  /// [completed] is usually progress loaded from storage. Ids that are not in
  /// [exercises] (for example an exercise that was removed from the routine)
  /// are dropped.
  DailyChecklist({
    required List<Exercise> exercises,
    Set<String> completed = const {},
  }) : exercises = List.unmodifiable(exercises),
       completedIds = Set.unmodifiable(
         completed.where((id) => exercises.any((e) => e.id == id)),
       );

  final List<Exercise> exercises;
  final Set<String> completedIds;

  int get total => exercises.length;
  int get completedCount => completedIds.length;

  /// True when there is at least one exercise and every one is done.
  bool get allDone => total > 0 && completedCount == total;

  bool isDone(String exerciseId) => completedIds.contains(exerciseId);

  /// Flips one exercise between done and not done.
  ///
  /// Throws [ArgumentError] if [exerciseId] is not in this checklist.
  DailyChecklist toggle(String exerciseId) {
    if (!exercises.any((e) => e.id == exerciseId)) {
      throw ArgumentError.value(exerciseId, 'exerciseId', 'Unknown exercise');
    }
    final next = {...completedIds};
    if (!next.remove(exerciseId)) next.add(exerciseId);
    return DailyChecklist(exercises: exercises, completed: next);
  }
}
