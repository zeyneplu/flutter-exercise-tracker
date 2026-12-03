/// Stores which exercises were completed on each day.
///
/// Days are identified by `dateKey` (see `lib/logic/date_key.dart`). Either
/// method may throw if the underlying storage fails; callers handle that.
abstract class ChecklistRepository {
  /// The ids completed on [dateKey]; empty if nothing was saved for that day.
  Future<Set<String>> loadCompleted(String dateKey);

  /// Replaces what is stored for [dateKey] with [exerciseIds].
  Future<void> saveCompleted(String dateKey, Set<String> exerciseIds);
}

/// Keeps progress in memory only: it is lost when the app restarts.
class InMemoryChecklistRepository implements ChecklistRepository {
  final Map<String, Set<String>> _days = {};

  @override
  Future<Set<String>> loadCompleted(String dateKey) async => {
    ...?_days[dateKey],
  };

  @override
  Future<void> saveCompleted(String dateKey, Set<String> exerciseIds) async {
    _days[dateKey] = {...exerciseIds};
  }
}
