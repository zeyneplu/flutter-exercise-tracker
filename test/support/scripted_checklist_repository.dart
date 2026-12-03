import 'dart:async';

import 'package:my_app/data/checklist_repository.dart';

/// Real in-memory storage, plus switches to make loads and saves slow or fail.
class ScriptedChecklistRepository extends InMemoryChecklistRepository {
  /// While set, loads wait until it completes.
  Completer<void>? loadGate;

  /// While set, saves wait until it completes.
  Completer<void>? saveGate;

  /// Thrown by the next loads (after the gate) until cleared.
  Object? loadError;

  /// Thrown by the next saves (after the gate) until cleared; nothing is stored.
  Object? saveError;

  @override
  Future<Set<String>> loadCompleted(String dateKey) async {
    await loadGate?.future;
    if (loadError != null) throw loadError!;
    return super.loadCompleted(dateKey);
  }

  @override
  Future<void> saveCompleted(String dateKey, Set<String> exerciseIds) async {
    await saveGate?.future;
    if (saveError != null) throw saveError!;
    return super.saveCompleted(dateKey, exerciseIds);
  }
}
