import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/data/checklist_repository.dart';
import 'package:my_app/models/exercise.dart';
import 'package:my_app/screens/home_screen.dart';

const squats = Exercise(id: 'squats', name: 'Squats', detail: '2 x 10');
const bridges = Exercise(id: 'bridges', name: 'Bridges', detail: '2 x 12');
const walk = Exercise(id: 'walk', name: 'Walk', detail: '10 min');
const three = [squats, bridges, walk];

/// Tuesday 10 March 2026, 09:15.
DateTime tuesdayMorning() => DateTime(2026, 3, 10, 9, 15);

Future<void> pumpHome(
  WidgetTester tester, {
  List<Exercise> exercises = three,
  DateTime Function() now = tuesdayMorning,
  String? name,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        exercises: exercises,
        repository: InMemoryChecklistRepository(),
        now: now,
        name: name,
      ),
    ),
  );
  // Let today's (empty) progress load.
  await tester.pumpAndSettle();
}

bool isChecked(WidgetTester tester, String exerciseName) {
  final tile = tester.widget<CheckboxListTile>(
    find.widgetWithText(CheckboxListTile, exerciseName),
  );
  return tile.value ?? false;
}

void main() {
  testWidgets('greets by time of day and name', (tester) async {
    await pumpHome(tester, name: 'Ayse');
    expect(find.text('Good morning, Ayse'), findsOneWidget);
  });

  testWidgets('greeting follows the injected clock', (tester) async {
    await pumpHome(tester, now: () => DateTime(2026, 3, 10, 18));
    expect(find.text('Good evening'), findsOneWidget);
  });

  testWidgets("shows today's date", (tester) async {
    await pumpHome(tester);
    expect(find.text('Tuesday, March 10, 2026'), findsOneWidget);
  });

  testWidgets('lists every exercise with its detail, none done', (
    tester,
  ) async {
    await pumpHome(tester);
    for (final e in three) {
      expect(find.text(e.name), findsOneWidget);
      expect(find.text(e.detail), findsOneWidget);
      expect(isChecked(tester, e.name), isFalse);
    }
    expect(find.text('0 of 3 done'), findsOneWidget);
  });

  testWidgets('tapping an exercise marks it done and updates the count', (
    tester,
  ) async {
    await pumpHome(tester);
    await tester.tap(find.text('Bridges'));
    await tester.pump();
    expect(isChecked(tester, 'Bridges'), isTrue);
    expect(isChecked(tester, 'Squats'), isFalse);
    expect(find.text('1 of 3 done'), findsOneWidget);
  });

  testWidgets('tapping a done exercise marks it not done', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('Walk'));
    await tester.pump();
    await tester.tap(find.text('Walk'));
    await tester.pump();
    expect(isChecked(tester, 'Walk'), isFalse);
    expect(find.text('0 of 3 done'), findsOneWidget);
  });

  testWidgets('celebrates only when every exercise is done', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('Squats'));
    await tester.tap(find.text('Bridges'));
    await tester.pump();
    expect(find.text('All done for today!'), findsNothing);

    await tester.tap(find.text('Walk'));
    await tester.pump();
    expect(find.text('3 of 3 done'), findsOneWidget);
    expect(find.text('All done for today!'), findsOneWidget);
  });

  testWidgets('an empty routine says so instead of an empty list', (
    tester,
  ) async {
    await pumpHome(tester, exercises: const []);
    expect(find.text('No exercises set up yet.'), findsOneWidget);
    expect(find.text('All done for today!'), findsNothing);
  });

  testWidgets('shows the sample-routine notice only when asked', (
    tester,
  ) async {
    const notice =
        'Sample routine: replace it with the exercises your '
        'physical therapist prescribed.';
    await pumpHome(tester);
    expect(find.text(notice), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          exercises: three,
          repository: InMemoryChecklistRepository(),
          showSampleNotice: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(notice), findsOneWidget);
  });

  testWidgets('a long routine at large text size scrolls without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final many = [
      for (var i = 1; i <= 12; i++)
        Exercise(id: 'e$i', name: 'Exercise $i', detail: '$i sets'),
    ];
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: MaterialApp(
          home: HomeScreen(
            exercises: many,
            repository: InMemoryChecklistRepository(),
            now: tuesdayMorning,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // scrollUntilVisible stops once the tile is built in the list's cache
    // area, which can still be below the screen; ensureVisible brings it on.
    await tester.scrollUntilVisible(find.text('Exercise 12'), 200);
    await tester.ensureVisible(find.text('Exercise 12'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exercise 12'));
    await tester.pump();
    expect(isChecked(tester, 'Exercise 12'), isTrue);

    await tester.scrollUntilVisible(find.text('1 of 12 done'), -200);
    expect(find.text('1 of 12 done'), findsOneWidget);
  });
}
