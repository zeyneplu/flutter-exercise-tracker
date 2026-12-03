# Flutter Exercise Tracker

A Flutter app for tracking daily physical therapy exercises, started to support
a family member. The goal is a simple, clear, accessible daily checklist.

## Status

**Work in progress.** What works today:

- Home screen with a time-of-day greeting ("Good morning" / "Good afternoon" /
  "Good evening") and today's date
- Daily checklist of exercises with sets/reps or duration
- Tap an exercise to mark it done, tap again to undo
- "x of y done" count with a progress bar, and "All done for today!" when
  every exercise is ticked
- Progress is saved on the device for each day, so it survives closing the
  app or reloading the page; each new day starts unticked, including when the
  app is left open past midnight

Limitations right now:

- **Progress stays on one device.** It is stored locally with
  `shared_preferences` (browser localStorage on the web). There is no account
  or sync, and clearing the browser's site data erases it. Saving was checked
  in Chrome (tick, reload, still ticked); Android and iOS were not tested.
- **The exercise list is sample data** (a generic placeholder routine, not
  medical advice). The app says so on screen. There is no way to edit the list
  in the app yet; it is defined in `lib/models/exercise.dart`.
- There is no backend. Firebase is not connected.

See [PLAN.md](PLAN.md) for the step list, decisions and open questions.

### Code layout

- `lib/main.dart` — app entry point
- `lib/screens/home_screen.dart` — the home screen
- `lib/models/exercise.dart` — `Exercise` and the sample routine
- `lib/logic/daily_checklist.dart` — which exercises are done, toggling,
  progress count
- `lib/logic/greeting.dart` — greeting text
- `lib/logic/date_key.dart` — per-day key (`YYYY-MM-DD`, local date)
- `lib/data/checklist_repository.dart` — `ChecklistRepository` (load/save a
  day's completed exercises) and an in-memory implementation used in tests
- `lib/data/shared_preferences_checklist_repository.dart` — the on-device
  storage the app uses (one entry per day, key `checklist.<YYYY-MM-DD>`)

## Tech stack

- Flutter 3.32.4 (stable) / Dart 3.8.1
- `shared_preferences` for on-device storage
- `flutter_test` for unit and widget tests, `flutter_lints` for static analysis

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
flutter test        # unit and widget tests
flutter build web   # production web build into build/web
```

These three commands pass on a clean checkout with Flutter 3.32.4 on Linux.
Android, iOS, macOS, Windows and Linux desktop builds have not been verified.

### Continuous integration

`.github/workflows/ci.yml` runs `flutter pub get`, `flutter analyze` and
`flutter test` with Flutter 3.32.4 on every push to `main` or `build` and on
pull requests. It uses a read-only token and no secrets.

### Credentials

Firebase config files (`google-services.json`, `GoogleService-Info.plist`,
`firebase_options.dart`), `.env` files and service-account keys are listed in
`.gitignore` so they cannot be committed by accident.

### Test gate for Claude Code sessions

`.claude/settings.json` registers a Stop hook, `.claude/hooks/run-tests.sh`,
which runs `flutter test` whenever a Claude Code session in this repo tries to
end a turn. If tests fail it exits 2, which blocks the stop once and hands the failing
output back to Claude to fix (it does not block a second time, so it cannot loop).
If no Flutter SDK can be found it reports that and does not block. You can run
it by hand: `echo '{}' | .claude/hooks/run-tests.sh; echo $?`.

## Repository notes

- `lib/` — app source
- `test/` — unit and widget tests
- `.claude/` — Claude Code settings and the test-gate hook
- `my_app/` — leftover nested copies of the starter project; not used by the
  app and excluded from `flutter analyze` (see PLAN.md)

## Credits

The development-method skills in `.claude/skills/` (test-driven-development,
verification-before-completion, systematic-debugging) are copied unchanged
from [obra/superpowers](https://github.com/obra/superpowers) by Jesse Vincent,
MIT licensed; see `.claude/skills/SUPERPOWERS-LICENSE`.
