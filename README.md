# Flutter Exercise Tracker

A Flutter app for tracking daily physical therapy exercises, started to support
a family member. The goal is a simple, clear, accessible daily checklist.

## Status

**Early stage — work in progress.** What is in this repository right now is the
Flutter starter app (the default counter screen) and its one widget test. The
tracker features below are **not implemented yet**; they are being built in
small, tested steps on the `build` branch. See [PLAN.md](PLAN.md) for the
current state, the step list, and open questions.

### Planned features (not working yet)

- Home screen with a greeting
- Daily checklist of exercises
- Toggles for marking each exercise complete
- Progress saved per day, so it survives restarting the app

There is currently no backend and no data storage. Firebase is not connected.

## Tech stack

- Flutter 3.32.4 (stable) / Dart 3.8.1
- `flutter_test` for widget tests, `flutter_lints` for static analysis

## Getting started

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(developed with 3.32.4).

```bash
git clone https://github.com/zeyneplu/flutter-exercise-tracker.git
cd flutter-exercise-tracker
flutter pub get
flutter run -d chrome
```

## Checks

```bash
flutter analyze     # static analysis
flutter test        # widget tests
flutter build web   # production web build into build/web
```

These three commands pass on a clean checkout with Flutter 3.32.4 on Linux.
Android, iOS, macOS, Windows and Linux desktop builds have not been verified.

### Test gate for Claude Code sessions

`.claude/settings.json` registers a Stop hook, `.claude/hooks/run-tests.sh`,
which runs `flutter test` whenever a Claude Code session in this repo tries to
end a turn. If tests fail it exits 2, which blocks the stop once and hands the failing
output back to Claude to fix (it does not block a second time, so it cannot loop).
If no Flutter SDK can be found it reports that and does not block. You can run
it by hand: `echo '{}' | .claude/hooks/run-tests.sh; echo $?`.

## Repository notes

- `lib/` — app source (currently the starter counter app)
- `test/` — tests
- `.claude/` — Claude Code settings and the test-gate hook
- `my_app/` — leftover nested copies of the starter project; not used by the
  app (see PLAN.md)
