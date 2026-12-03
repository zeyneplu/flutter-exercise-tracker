/// One exercise in the daily routine.
class Exercise {
  const Exercise({required this.id, required this.name, this.detail = ''});

  /// Stable identifier used to store progress. Never reuse or rename.
  final String id;
  final String name;

  /// Sets, reps or duration, e.g. `2 x 10`.
  final String detail;
}

/// SAMPLE DATA ONLY: a generic placeholder routine, not medical advice and not
/// the routine this app was built for. Replace with the exercises a physical
/// therapist actually prescribed.
const List<Exercise> sampleExercises = [
  Exercise(id: 'ankle-pumps', name: 'Ankle pumps', detail: '2 sets of 15'),
  Exercise(id: 'heel-slides', name: 'Heel slides', detail: '2 sets of 10'),
  Exercise(id: 'glute-bridges', name: 'Glute bridges', detail: '2 sets of 10'),
  Exercise(id: 'sit-to-stand', name: 'Sit to stand', detail: '2 sets of 8'),
  Exercise(id: 'walk', name: 'Short walk', detail: '10 minutes'),
];
