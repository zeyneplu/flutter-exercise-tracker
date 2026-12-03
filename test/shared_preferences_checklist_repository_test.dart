import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/data/shared_preferences_checklist_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Points SharedPreferences at fresh in-memory storage holding [values], as if
/// an earlier run of the app had written them to the device.
void storageContains(Map<String, Object> values) {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(values);
}

void main() {
  setUp(() => storageContains({}));

  test('a day with nothing saved loads as empty', () async {
    final repo = SharedPreferencesChecklistRepository();
    expect(await repo.loadCompleted('2026-03-10'), isEmpty);
  });

  test('loads what was saved for the same day', () async {
    final repo = SharedPreferencesChecklistRepository();
    await repo.saveCompleted('2026-03-10', {'walk', 'squats'});
    expect(await repo.loadCompleted('2026-03-10'), {'walk', 'squats'});
  });

  test('a new repository (like after a restart) sees what was saved', () async {
    await SharedPreferencesChecklistRepository().saveCompleted('2026-03-10', {
      'walk',
    });
    final afterRestart = SharedPreferencesChecklistRepository();
    expect(await afterRestart.loadCompleted('2026-03-10'), {'walk'});
  });

  test('reads progress stored on the device by an earlier version', () async {
    // The storage format is a contract with data already on users' devices:
    // one string list per day under "checklist.<YYYY-MM-DD>".
    storageContains({
      'checklist.2026-03-10': <String>['walk', 'squats'],
    });
    final repo = SharedPreferencesChecklistRepository();
    expect(await repo.loadCompleted('2026-03-10'), {'walk', 'squats'});
  });

  test('writes in the documented format', () async {
    await SharedPreferencesChecklistRepository().saveCompleted('2026-03-10', {
      'walk',
    });
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('checklist.2026-03-10'), ['walk']);
  });

  test('keeps each day separate', () async {
    final repo = SharedPreferencesChecklistRepository();
    await repo.saveCompleted('2026-03-10', {'walk'});
    await repo.saveCompleted('2026-03-11', {'squats'});
    expect(await repo.loadCompleted('2026-03-10'), {'walk'});
    expect(await repo.loadCompleted('2026-03-11'), {'squats'});
  });

  test('saving again replaces that day, including saving nothing', () async {
    final repo = SharedPreferencesChecklistRepository();
    await repo.saveCompleted('2026-03-10', {'walk', 'squats'});
    await repo.saveCompleted('2026-03-10', {'squats'});
    expect(await repo.loadCompleted('2026-03-10'), {'squats'});
    await repo.saveCompleted('2026-03-10', {});
    expect(await repo.loadCompleted('2026-03-10'), isEmpty);
  });

  test(
    'a stored value of the wrong type loads as empty instead of crashing',
    () async {
      storageContains({'checklist.2026-03-10': 'not a list'});
      final repo = SharedPreferencesChecklistRepository();
      expect(await repo.loadCompleted('2026-03-10'), isEmpty);
    },
  );

  test(
    'if the storage cannot be opened, load and save report the error',
    () async {
      final repo = SharedPreferencesChecklistRepository(
        open: () async => throw Exception('storage blocked'),
      );
      await expectLater(repo.loadCompleted('2026-03-10'), throwsException);
      await expectLater(
        repo.saveCompleted('2026-03-10', {'walk'}),
        throwsException,
      );
    },
  );
}
