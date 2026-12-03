import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/data/checklist_repository.dart';

void main() {
  group('InMemoryChecklistRepository', () {
    test('a day with nothing saved loads as empty', () async {
      final repo = InMemoryChecklistRepository();
      expect(await repo.loadCompleted('2026-03-10'), isEmpty);
    });

    test('loads what was saved for the same day', () async {
      final repo = InMemoryChecklistRepository();
      await repo.saveCompleted('2026-03-10', {'walk', 'squats'});
      expect(await repo.loadCompleted('2026-03-10'), {'walk', 'squats'});
    });

    test('keeps each day separate', () async {
      final repo = InMemoryChecklistRepository();
      await repo.saveCompleted('2026-03-10', {'walk'});
      await repo.saveCompleted('2026-03-11', {'squats'});
      expect(await repo.loadCompleted('2026-03-10'), {'walk'});
      expect(await repo.loadCompleted('2026-03-11'), {'squats'});
    });

    test('saving again replaces that day', () async {
      final repo = InMemoryChecklistRepository();
      await repo.saveCompleted('2026-03-10', {'walk', 'squats'});
      await repo.saveCompleted('2026-03-10', {'squats'});
      expect(await repo.loadCompleted('2026-03-10'), {'squats'});
    });

    test(
      'changing a set after saving it does not change what is stored',
      () async {
        final repo = InMemoryChecklistRepository();
        final ids = {'walk'};
        await repo.saveCompleted('2026-03-10', ids);
        ids.add('squats');
        expect(await repo.loadCompleted('2026-03-10'), {'walk'});
      },
    );

    test('changing a loaded set does not change what is stored', () async {
      final repo = InMemoryChecklistRepository();
      await repo.saveCompleted('2026-03-10', {'walk'});
      final loaded = await repo.loadCompleted('2026-03-10');
      try {
        loaded.add('squats');
      } on UnsupportedError {
        // An unmodifiable result is also fine.
      }
      expect(await repo.loadCompleted('2026-03-10'), {'walk'});
    });
  });
}
