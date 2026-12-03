import 'package:shared_preferences/shared_preferences.dart';

import 'checklist_repository.dart';

/// Stores progress on the device (localStorage on the web, platform
/// preferences on mobile and desktop), so it survives restarting the app.
///
/// Format, one entry per day: key `checklist.<YYYY-MM-DD>`, value a string
/// list of completed exercise ids. Changing this format loses existing data.
class SharedPreferencesChecklistRepository implements ChecklistRepository {
  /// [open] is how the storage is reached; it is called on each load and
  /// save, so a failure to open shows up as a load or save error that the
  /// screen can report and retry.
  SharedPreferencesChecklistRepository({
    Future<SharedPreferences> Function() open = SharedPreferences.getInstance,
  }) : _open = open;

  final Future<SharedPreferences> Function() _open;

  static String _key(String dateKey) => 'checklist.$dateKey';

  @override
  Future<Set<String>> loadCompleted(String dateKey) async {
    final prefs = await _open();
    final stored = prefs.get(_key(dateKey));
    // Anything other than a list (e.g. data damaged or written by something
    // else) is treated as nothing done, rather than crashing the app.
    if (stored is! List) return {};
    return stored.whereType<String>().toSet();
  }

  @override
  Future<void> saveCompleted(String dateKey, Set<String> exerciseIds) async {
    final prefs = await _open();
    await prefs.setStringList(_key(dateKey), exerciseIds.toList());
  }
}
