import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/logic/daily_checklist.dart';
import 'package:my_app/models/exercise.dart';

const squats = Exercise(id: 'squats', name: 'Squats', detail: '2 x 10');
const bridges = Exercise(id: 'bridges', name: 'Bridges', detail: '2 x 12');
const walk = Exercise(id: 'walk', name: 'Walk', detail: '10 min');
const three = [squats, bridges, walk];

void main() {
  group('a new DailyChecklist', () {
    final checklist = DailyChecklist(exercises: three);

    test('has nothing done', () {
      expect(checklist.isDone('squats'), isFalse);
      expect(checklist.completedCount, 0);
      expect(checklist.allDone, isFalse);
    });

    test('counts every exercise in total', () {
      expect(checklist.total, 3);
    });
  });

  group('toggle', () {
    test('marks an exercise done', () {
      final after = DailyChecklist(exercises: three).toggle('bridges');
      expect(after.isDone('bridges'), isTrue);
      expect(after.isDone('squats'), isFalse);
      expect(after.completedCount, 1);
    });

    test('toggling again marks it not done', () {
      final after = DailyChecklist(
        exercises: three,
      ).toggle('walk').toggle('walk');
      expect(after.isDone('walk'), isFalse);
      expect(after.completedCount, 0);
    });

    test('returns a new checklist and leaves the original unchanged', () {
      final before = DailyChecklist(exercises: three);
      before.toggle('squats');
      expect(before.isDone('squats'), isFalse);
      expect(before.completedCount, 0);
    });

    test('an unknown exercise id is rejected', () {
      expect(
        () => DailyChecklist(exercises: three).toggle('jumping-jacks'),
        throwsArgumentError,
      );
    });
  });

  group('allDone', () {
    test('is false while any exercise is left', () {
      final c = DailyChecklist(
        exercises: three,
      ).toggle('squats').toggle('walk');
      expect(c.allDone, isFalse);
    });

    test('is true once every exercise is done', () {
      final c = DailyChecklist(
        exercises: three,
      ).toggle('squats').toggle('bridges').toggle('walk');
      expect(c.completedCount, 3);
      expect(c.allDone, isTrue);
    });

    test('is false for an empty exercise list', () {
      expect(DailyChecklist(exercises: const []).allDone, isFalse);
    });
  });

  group('restoring saved progress', () {
    test('keeps completed ids that are in the exercise list', () {
      final c = DailyChecklist(exercises: three, completed: {'walk'});
      expect(c.isDone('walk'), isTrue);
      expect(c.completedIds, {'walk'});
    });

    test('drops completed ids that are no longer in the exercise list', () {
      final c = DailyChecklist(
        exercises: three,
        completed: {'walk', 'old-stretch'},
      );
      expect(c.completedIds, {'walk'});
      expect(c.completedCount, 1);
      expect(c.isDone('old-stretch'), isFalse);
    });

    test('completedIds cannot be modified from outside', () {
      final c = DailyChecklist(exercises: three, completed: {'walk'});
      expect(() => c.completedIds.add('squats'), throwsUnsupportedError);
    });
  });
}
