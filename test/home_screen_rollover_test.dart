import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/models/exercise.dart';
import 'package:my_app/screens/home_screen.dart';

import 'support/scripted_checklist_repository.dart';

const squats = Exercise(id: 'squats', name: 'Squats', detail: '2 x 10');
const walk = Exercise(id: 'walk', name: 'Walk', detail: '10 min');

/// A clock the test can move forward.
class FakeClock {
  FakeClock(this.current);
  DateTime current;
  DateTime now() => current;
}

Future<void> pumpHome(
  WidgetTester tester,
  ScriptedChecklistRepository repo,
  FakeClock clock,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        exercises: const [squats, walk],
        repository: repo,
        now: clock.now,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool isChecked(WidgetTester tester, String name) =>
    tester
        .widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, name))
        .value ??
    false;

void main() {
  testWidgets('switches to a fresh checklist after midnight', (tester) async {
    final repo = ScriptedChecklistRepository();
    final clock = FakeClock(DateTime(2026, 3, 10, 23, 59));
    await pumpHome(tester, repo, clock);
    await tester.tap(find.text('Walk'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 done'), findsOneWidget);

    clock.current = DateTime(2026, 3, 11, 0, 0, 30);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();

    expect(find.text('Wednesday, March 11, 2026'), findsOneWidget);
    expect(find.text('0 of 2 done'), findsOneWidget);
    expect(isChecked(tester, 'Walk'), isFalse);
    // Yesterday's progress is kept, not overwritten.
    expect(await repo.loadCompleted('2026-03-10'), {'walk'});
  });

  testWidgets('after midnight, ticks are saved under the new day', (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository();
    final clock = FakeClock(DateTime(2026, 3, 10, 23, 59));
    await pumpHome(tester, repo, clock);

    clock.current = DateTime(2026, 3, 11, 0, 1);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Squats'));
    await tester.pumpAndSettle();

    expect(await repo.loadCompleted('2026-03-11'), {'squats'});
    expect(await repo.loadCompleted('2026-03-10'), isEmpty);
  });

  testWidgets('coming back to the app on a new day switches at once', (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository();
    await repo.saveCompleted('2026-03-11', {'squats'});
    final clock = FakeClock(DateTime(2026, 3, 10, 21));
    await pumpHome(tester, repo, clock);

    // The app was in the background overnight; no minute timer has fired.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.current = DateTime(2026, 3, 11, 8);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Wednesday, March 11, 2026'), findsOneWidget);
    expect(isChecked(tester, 'Squats'), isTrue);
    expect(find.text('Good morning'), findsOneWidget);
  });

  testWidgets('within the same day it does not reload', (tester) async {
    final repo = ScriptedChecklistRepository();
    final clock = FakeClock(DateTime(2026, 3, 10, 9));
    await pumpHome(tester, repo, clock);
    await tester.tap(find.text('Walk'));
    await tester.pumpAndSettle();

    // Any reload from now on would hang on this gate and show the spinner.
    repo.loadGate = Completer<void>();
    clock.current = DateTime(2026, 3, 10, 9, 5);
    await tester.pump(const Duration(minutes: 5));

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(isChecked(tester, 'Walk'), isTrue);
  });

  testWidgets('the greeting follows the clock while the app is open', (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository();
    final clock = FakeClock(DateTime(2026, 3, 10, 11, 59));
    await pumpHome(tester, repo, clock);
    expect(find.text('Good morning'), findsOneWidget);

    clock.current = DateTime(2026, 3, 10, 12, 0, 30);
    await tester.pump(const Duration(minutes: 1));

    expect(find.text('Good afternoon'), findsOneWidget);
  });

  testWidgets('does not switch day while a save is still running', (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository();
    final clock = FakeClock(DateTime(2026, 3, 10, 23, 59));
    await pumpHome(tester, repo, clock);

    repo.saveGate = Completer<void>();
    await tester.tap(find.text('Walk'));
    await tester.pump();
    clock.current = DateTime(2026, 3, 11, 0, 0, 30);
    await tester.pump(const Duration(minutes: 1));

    // The late save belongs to the old day and must land there.
    repo.saveGate!.complete();
    await tester.pumpAndSettle();
    expect(await repo.loadCompleted('2026-03-10'), {'walk'});
    expect(await repo.loadCompleted('2026-03-11'), isEmpty);

    // The next check moves on to the new day.
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Wednesday, March 11, 2026'), findsOneWidget);
    expect(find.text('0 of 2 done'), findsOneWidget);
  });
}
