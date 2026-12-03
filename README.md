# Flutter Exercise Tracker

A small Flutter app for ticking off daily physical therapy exercises. The idea
came from supporting a family member: one clear screen, today's exercises, a
tap to mark each one done.

<img src="docs/screenshot.png" alt="Home screen: 'Good morning', Tuesday, March 10, 2026, '2 of 5 done' with a progress bar, five exercises with two ticked, and a note that the routine is sample data" width="320">

*Web build in Chrome; the clock was fixed for the screenshot.*

## What it does

- Greets you by time of day ("Good morning" / "Good afternoon" /
  "Good evening") and shows today's date
- Lists today's exercises with sets/reps or duration
- Tap an exercise to mark it done, tap again to undo
- Shows "x of y done" with a progress bar, and "All done for today!" when
  every exercise is ticked
- Saves progress on the device for each day, so it survives closing the app or
  reloading the page; each new day starts unticked, also when the app is left
  open past midnight

**The exercise list is sample data**: a generic placeholder routine, not
medical advice and not anyone's real prescription. The app says so on screen.

**Firebase is not used.** There is no backend, account or sync; progress is
stored only on the device.

## Project history

This repository started as the unmodified Flutter starter template (the
"counter" demo app) with an earlier README that described features which were
not in the code. The features above were then built on top of it on the
`build` branch in small steps, each with tests, with the help of Claude Code
(an AI coding assistant). [PLAN.md](PLAN.md) records every step, how it was
verified, and the decisions made along the way.

## Architecture

```
lib/
  main.dart                      createApp(): wires the app to on-device storage
  screens/home_screen.dart       the only screen (UI and its state)
  logic/                         pure Dart, no Flutter imports
    daily_checklist.dart           which exercises are done; toggle; counts
    greeting.dart                  "Good morning" etc. from a DateTime
    date_key.dart                  local date -> "YYYY-MM-DD" storage key
  models/exercise.dart           Exercise + the sample routine
  data/
    checklist_repository.dart      ChecklistRepository interface + in-memory version (tests)
    shared_preferences_checklist_repository.dart   on-device storage used by the app
```

- **UI → logic → storage.** `HomeScreen` holds a `DailyChecklist` for today
  and talks to storage only through the `ChecklistRepository` interface, so
  tests swap in an in-memory or deliberately failing repository, and another
  backend could be added later without touching the screen.
- **Save first, then show.** A tap saves the new state and only then updates
  the screen. If saving fails, the box stays as it was and a message says so;
  taps during a save are ignored. If loading fails, the screen shows an error
  with a Retry button instead of an empty list.
- **One entry per day.** Progress is stored under `checklist.<YYYY-MM-DD>`
  (local date) as a list of completed exercise ids. The screen checks the date
  every minute and when the app returns to the foreground, and switches to the
  new day's checklist after midnight.
- **Injectable clock.** The screen takes a `now` function, so tests can set
  any date and time, including crossing midnight.

## Known limitations

- **No Firebase or backend:** no accounts, no sync between devices, no
  backup. Clearing the browser's site data or uninstalling the app erases the
  history.
- **Sample exercises only:** the routine is hard-coded in
  `lib/models/exercise.dart`; there is no way to add, edit or reorder
  exercises in the app.
- **Today only:** past days are stored but there is no history view.
- **Midnight edge:** the day is checked once a minute, so a tick made in the
  first minute after midnight can still count for the previous day.
- **Platforms:** only the web build was run (in Chrome). Android, iOS, macOS,
  Windows and Linux desktop builds have not been built or tested.
- **Leftovers:** the Dart package and Android application id are still the
  template's `my_app` / `com.example.my_app`, and `my_app/` holds five nested
  copies of the starter template (unused, excluded from analysis; see
  PLAN.md).

## Getting started

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(developed with 3.32.4, Dart 3.8.1).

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

These pass on a clean checkout with Flutter 3.32.4 on Linux.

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
end a turn. If tests fail it exits 2, which blocks the stop once and hands the
failing output back to Claude to fix (it does not block a second time, so it
cannot loop). If no Flutter SDK can be found it reports that and does not
block. You can run it by hand: `echo '{}' | .claude/hooks/run-tests.sh; echo $?`.

## Tech stack

- Flutter 3.32.4 (stable) / Dart 3.8.1
- `shared_preferences` for on-device storage
- `flutter_test` for unit and widget tests, `flutter_lints` for static analysis
- GitHub Actions for CI

## Credits

The development-method skills in `.claude/skills/` (test-driven-development,
verification-before-completion, systematic-debugging) are copied unchanged
from [obra/superpowers](https://github.com/obra/superpowers) by Jesse Vincent,
MIT licensed; see `.claude/skills/SUPERPOWERS-LICENSE`.
