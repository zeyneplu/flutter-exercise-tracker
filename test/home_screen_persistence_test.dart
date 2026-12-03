import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/models/exercise.dart';
import 'package:my_app/screens/home_screen.dart';

import 'support/scripted_checklist_repository.dart';

const squats = Exercise(id: 'squats', name: 'Squats', detail: '2 x 10');
const bridges = Exercise(id: 'bridges', name: 'Bridges', detail: '2 x 12');
const walk = Exercise(id: 'walk', name: 'Walk', detail: '10 min');
const three = [squats, bridges, walk];

/// Tuesday 10 March 2026, 09:15; its storage key is '2026-03-10'.
DateTime tuesdayMorning() => DateTime(2026, 3, 10, 9, 15);
const today = '2026-03-10';

Widget app(ScriptedChecklistRepository repo, {Key? key}) => MaterialApp(
  key: key,
  home: HomeScreen(exercises: three, repository: repo, now: tuesdayMorning),
);

bool isChecked(WidgetTester tester, String exerciseName) {
  final tile = tester.widget<CheckboxListTile>(
    find.widgetWithText(CheckboxListTile, exerciseName),
  );
  return tile.value ?? false;
}

void main() {
  testWidgets('shows a loading indicator until progress has loaded', (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository()..loadGate = Completer<void>();
    await tester.pumpWidget(app(repo));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);

    repo.loadGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
  });

  testWidgets("restores today's saved progress", (tester) async {
    final repo = ScriptedChecklistRepository();
    await repo.saveCompleted(today, {'walk'});
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();

    expect(isChecked(tester, 'Walk'), isTrue);
    expect(isChecked(tester, 'Squats'), isFalse);
    expect(find.text('1 of 3 done'), findsOneWidget);
  });

  testWidgets("yesterday's progress does not carry over to today", (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository();
    await repo.saveCompleted('2026-03-09', {'walk', 'squats'});
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();

    expect(isChecked(tester, 'Walk'), isFalse);
    expect(find.text('0 of 3 done'), findsOneWidget);
  });

  testWidgets("ticking an exercise saves it under today's date", (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository();
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bridges'));
    await tester.pumpAndSettle();

    expect(await repo.loadCompleted(today), {'bridges'});
    expect(await repo.loadCompleted('2026-03-09'), isEmpty);
  });

  testWidgets('progress survives restarting the app with the same storage', (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository();
    await tester.pumpWidget(app(repo, key: const ValueKey('first run')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bridges'));
    await tester.pumpAndSettle();

    // A new key throws away all widget state, like a restart.
    await tester.pumpWidget(app(repo, key: const ValueKey('second run')));
    await tester.pumpAndSettle();

    expect(isChecked(tester, 'Bridges'), isTrue);
    expect(find.text('1 of 3 done'), findsOneWidget);
  });

  testWidgets('a tick only shows once the save has finished', (tester) async {
    final repo = ScriptedChecklistRepository();
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();

    repo.saveGate = Completer<void>();
    await tester.tap(find.text('Squats'));
    await tester.pump();
    expect(isChecked(tester, 'Squats'), isFalse);
    expect(find.text('0 of 3 done'), findsOneWidget);

    repo.saveGate!.complete();
    await tester.pumpAndSettle();
    expect(isChecked(tester, 'Squats'), isTrue);
    expect(find.text('1 of 3 done'), findsOneWidget);
  });

  testWidgets('taps are ignored while a save is in progress', (tester) async {
    final repo = ScriptedChecklistRepository();
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();

    repo.saveGate = Completer<void>();
    await tester.tap(find.text('Squats'));
    await tester.pump();
    await tester.tap(find.text('Walk'));
    await tester.pump();

    repo.saveGate!.complete();
    await tester.pumpAndSettle();
    expect(isChecked(tester, 'Squats'), isTrue);
    expect(isChecked(tester, 'Walk'), isFalse);
    expect(await repo.loadCompleted(today), {'squats'});
  });

  testWidgets('a failed save says so and leaves the exercise unticked', (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository();
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();

    repo.saveError = Exception('disk full');
    await tester.tap(find.text('Walk'));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't save your progress. Please try again."),
      findsOneWidget,
    );
    expect(isChecked(tester, 'Walk'), isFalse);
    expect(find.text('0 of 3 done'), findsOneWidget);
    expect(await repo.loadCompleted(today), isEmpty);

    // Once storage works again, the same tap goes through.
    repo.saveError = null;
    await tester.tap(find.text('Walk'));
    await tester.pumpAndSettle();
    expect(isChecked(tester, 'Walk'), isTrue);
  });

  testWidgets('a failed load shows an error with a working Retry button', (
    tester,
  ) async {
    final repo = ScriptedChecklistRepository();
    await repo.saveCompleted(today, {'walk'});
    repo.loadError = Exception('storage unavailable');
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load today's progress."), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);

    repo.loadError = null;
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load today's progress."), findsNothing);
    expect(isChecked(tester, 'Walk'), isTrue);
  });
}
