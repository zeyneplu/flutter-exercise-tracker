import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/models/exercise.dart';

void main() {
  // Progress is stored by exercise id, so duplicate ids would make two
  // exercises tick together.
  test('sample exercises have unique, non-empty ids and names', () {
    final ids = sampleExercises.map((e) => e.id).toList();
    expect(sampleExercises, isNotEmpty);
    expect(ids.toSet().length, ids.length);
    for (final e in sampleExercises) {
      expect(e.id.trim(), isNotEmpty);
      expect(e.name.trim(), isNotEmpty);
    }
  });
}
