# PLAN

Working notes for making this project solid and presentable. All work happens on
the `build` branch, one small verified step at a time.

## What I found (2026-12-03, clean checkout of `build` = `main` @ 28b2257)

### The tracker code is not in this repository

**This is the most important finding.** `lib/main.dart` is the unmodified
Flutter starter template (the "You have pushed the button this many times"
counter app), and `test/widget_test.dart` is the unmodified template counter
test. There is no greeting, no exercise list, no checklist and no completion
toggle anywhere in the repo, on either branch (`main` and `build` are the same
commit; the history is two commits: "Initial commit" and "Update README.md").

The README, however, listed those features as existing. So before this plan the
README described an app the repository does not contain. Most likely the real
code was written locally and never committed/pushed, or `flutter create` output
was pushed by mistake instead of the working copy.

### Toolchain and baseline

- Flutter was not installed in the container. I installed **Flutter 3.32.4
  (stable, Dart 3.8.1)** — the exact release recorded in `.metadata`
  (revision `6fba2447e9`) and matching `sdk: ^3.8.1` in `pubspec.yaml`.
- From a clean checkout:
  - `flutter pub get` — OK
  - `flutter analyze` — "No issues found!"
  - `flutter test` — 1 test, passes (the template counter test)
  - `flutter build web` — OK (`build/web`, ignored by git)
- Android/iOS/macOS/Windows builds were **not** attempted (no Android SDK,
  Xcode or Windows toolchain in the container). Only web + tests are verified.

### The stray `my_app` folder

`my_app/` is a copy of the whole Flutter project nested inside itself **five
levels deep** (`my_app/my_app/my_app/my_app/my_app`), 630 of the repo's 759
tracked files, about 5 MB. Every level is the same untouched starter project:
all six `lib/main.dart` files (root + 5 copies) are byte-identical, as are all
six `test/widget_test.dart` files; apart from `README.md` (the copies have the
stock "A new Flutter project" README) the tracked files of each level are
identical to the root. It looks like the project folder was repeatedly copied
into itself (or `flutter create my_app` was run inside the project) before the
first commit.

It contains nothing unique, is not referenced by the root project, and is not
built or tested by the root `flutter` commands. **I have not deleted it** — see
"Needs from owner".

### Firebase

Firebase is **not wired in at all**:

- no `firebase_core` / `cloud_firestore` / any Firebase package in
  `pubspec.yaml` or `pubspec.lock`;
- no `firebase_options.dart`, `google-services.json`,
  `GoogleService-Info.plist`, `firebase.json` or `.firebaserc`;
- no Google Services Gradle plugin in `android/`;
- the word "firebase" does not occur anywhere in the repository.

There is also no local persistence of any kind (no `shared_preferences` etc.),
so even once a checklist exists, progress would be lost on restart.

### Other small problems

- `README.md`: the code block under "Getting Started" was never closed, so the
  end of the page renders as code. (Fixed in step 1.)
- `pubspec.yaml` description is still "A new Flutter project."; the app title
  is "Flutter Demo"; the Dart package / Android application id is still
  `my_app` / `com.example.my_app`.

## Needs from owner

1. **The real app code.** If the tracker (greeting, checklist, toggles) exists
   on your machine, please push it. It should replace the rebuilt version
   planned below — your own code is what belongs in your portfolio. Until then
   the steps below rebuild the features the README described, in small tested
   pieces, so the repo matches its description. Please read that code and make
   sure you can explain every line before presenting it as your work.
2. **Resume wording.** The resume line says "(Flutter, Firebase)". Nothing in
   this repo uses Firebase today. Until a Firebase project is connected (item
   3), the accurate description is "Flutter" with local on-device storage.
3. **A Firebase project** (only you can do this): create a project in the
   Firebase console, enable Cloud Firestore, run `flutterfire configure` to
   generate `lib/firebase_options.dart`, and decide whether the generated
   config may be committed (web/mobile Firebase API keys are identifiers, not
   secrets, but security rules must then be locked down). Until that exists,
   the Firestore implementation (step 8) cannot be run or verified and will
   not be claimed in the README.
4. **`my_app/` folder.** Confirm it can be deleted (recommended: it is 83% of
   the tracked files and pure duplication). I have left it untouched.
5. **The exercise list.** I do not know the real exercises prescribed. The
   rebuilt app will ship a short placeholder list, clearly marked as sample
   data; please replace it with the real one (or tell me what it is).
6. **Greeting name.** The README says "personalized greeting"; I do not know
   the family member's name and will not invent one. The default is a
   time-of-day greeting ("Good morning") with an optional name.

## Decisions

- **README discloses AI assistance (step 7):** the "Project history" section
  says the repo started as the Flutter starter template and that the features
  were built on `build` with the help of Claude Code. This is accurate and
  matters for a portfolio; the owner may reword it but should keep it true
  (listed under "Decisions for owner" in the step 7 report).
- **Screenshot (step 7):** `docs/screenshot.png` (800x1440, 98 KB) taken from
  the web build in headless Chromium with a fixed clock (Tuesday 10 March
  2026, 09:15) and two exercises ticked, so it does not show a real person's
  data or today's date. Retake it if the UI changes.

- **CI (step 6):** one GitHub Actions job on `ubuntu-latest` (free for this
  public repo): pub get, analyze, test with Flutter 3.32.4, the version the
  app is developed with. Read-only `contents` permission, no secrets,
  `persist-credentials: false`, 15-minute timeout. Third-party actions are
  pinned to commit SHAs (checkout v7.0.1, subosito/flutter-action v2.23.0) so a
  moved tag cannot change what runs. No web build or format check in CI yet,
  to keep it to what the plan asked for.
- **Ignored credentials:** Firebase config files, `.env*`, `*.env` and
  `service-account*.json` are ignored; Android signing files were already
  ignored by `android/.gitignore`. `.firebaserc` / `firebase.json` are not
  ignored: they hold a project id and hosting settings, not keys, and Firebase
  expects them committed.

- **Storage format (step 5):** one `shared_preferences` string list per day,
  key `checklist.<YYYY-MM-DD>` (the package adds its own `flutter.` prefix, so
  localStorage shows `flutter.checklist.2026-12-03`). This is now a contract
  with data on users' devices and is pinned by tests. Old days are kept; a day with
  all five sample exercises ticked is about 100 bytes, under 40 KB a year, so
  no clean-up yet.
- **Storage opens lazily:** the repository opens `shared_preferences` on each
  load/save instead of in `main()`, so a browser that blocks storage shows the
  "Couldn't load" + Retry screen instead of a blank page.
- **Wrong-typed stored data reads as "nothing done"** rather than crashing.
- **No check of `setStringList`'s `false` result:** current implementations
  report failures by throwing, which the screen already handles. Checking the
  boolean would be an untestable branch without a fake platform package.
- **`createApp()`:** `main()` is `runApp(createApp())`. Tests build
  `createApp()` because calling `runApp` inside a widget test runs outside the
  test's fake clock (it failed with an animation-timing assertion when it ran
  after another test).

- **Save first, then show the tick:** a tap saves the new state and only
  then updates the screen. If the save fails, the box stays as it was and a
  message says "Couldn't save your progress. Please try again." This trades a
  few milliseconds of delay (local storage) for never showing progress that
  was not stored. Taps during a save are ignored, so saves cannot land out of
  order.
- **Load errors:** the screen shows "Couldn't load today's progress." with a
  Retry button instead of an empty checklist, so a storage problem never looks
  like "nothing done today".
- **Day rollover (step 5a, replaces "day is fixed when the screen opens"):**
  the screen checks the date once a minute and whenever the app returns to the
  foreground. On a new day it loads that day's checklist; on the same day it
  only rebuilds so the greeting follows the clock (no reload, no spinner). It
  never switches while a load or save is running, so a late save lands on the
  day it was made for; the next check catches up. One minute is a trade-off:
  ticks made in the first minute after midnight can still go to the previous
  day, which is acceptable for a daily checklist. Retry also reloads the
  current day.

- **Analyzer excludes `my_app/**`:** once `lib/main.dart` stopped defining the
  template's `MyApp`, the five nested template tests (which import
  `package:my_app`, i.e. the root app) became 5 analyzer errors. `flutter test`
  never ran them. Excluding the folder keeps `flutter analyze` meaningful
  without deleting the owner's files.
- **Sample-data notice on screen:** the home screen says the routine is a
  sample, so nobody viewing the portfolio app mistakes it for a prescription.
- **Home screen layout:** one scrolling list (greeting, date, progress, then
  one checkbox row per exercise, tap anywhere on the row). It is tested at
  320x568 with 2x text to make sure large-text users can reach every exercise.
- **Browser check build:** the sandbox browser cannot reach Google's CDN, so
  for the Chromium check I build with `--no-web-resources-cdn` (serves the
  CanvasKit renderer from the build itself). The README's normal
  `flutter build web` is unchanged.

- **Greeting hours:** before 12:00 "Good morning", 12:00–16:59 "Good
  afternoon", from 17:00 "Good evening" (also after midnight, until noon it is
  "morning"). Name is trimmed; blank means no name.
- **Checklist rules:** toggling an id that is not in today's list throws
  `ArgumentError` (a programming error, not user input). Saved ids that are no
  longer in the exercise list are silently dropped, so changing the routine
  never crashes or miscounts. An empty routine is never "all done".
- **Day boundary:** `dateKey` uses the device's local date, converting UTC
  input to local first, so "today" matches the clock the user sees.
- **Skills vs. rules:** where a Superpowers skill says "ask your human
  partner", I pick a default and record it here instead, per the coordinator's
  rules.

- **Test gate when Flutter is missing:** the hook reports and exits 1
  (non-blocking) instead of blocking, because a session without the SDK could
  never satisfy it. In that case the gate has not checked anything.

- **Flutter version:** pin work to Flutter 3.32.4 / Dart 3.8.1, the version
  the project was created with, rather than upgrading the SDK.
- **Rebuild rather than wait:** since I am told not to stop and ask, I will
  implement the described features (greeting, daily checklist, toggles) from
  scratch in small steps, and say so plainly here and in the README. Nothing
  of the owner's is deleted; the template counter code is replaced only when
  the real home screen lands (step 3), and remains in git history.
- **README honesty first:** step 1 rewrites the README to describe only what
  exists, before any feature work, so the branch is never overselling.
- **Keep the package name `my_app`** (and `com.example.my_app`) for now.
  Renaming touches Android/iOS/macOS/Linux/Windows project files I cannot
  build here, so it is not worth the risk. Only the human-visible description
  and app title will change.
- **Leave `my_app/` alone** until the owner confirms deletion.
- **Persistence design:** a `ChecklistRepository` interface (load/save the set
  of completed exercise ids for a given calendar day). Implementations:
  in-memory (tests), `shared_preferences` (default, works on web and mobile
  with no account), and later Firestore. The app and all tests run without a
  Firebase project.
- **No Firebase packages are added until the owner supplies a project**, so
  the build stays simple and the README never implies a backend that is not
  there.
- **Verification scope:** `flutter analyze`, `flutter test` and
  `flutter build web` in the container; web UI exercised in headless Chromium
  where a step changes what is on screen. Native mobile/desktop builds are out
  of scope here and stated as unverified.

## Steps

Each step is one commit (or a few) on `build`, ends with analyze + tests green,
and is ticked off here.

- [x] **1. Honest README + this plan.** Rewrite `README.md` to describe what
  the repo actually contains today (starter app; tracker features planned),
  fix the unclosed code block, document the verified commands and Flutter
  version. *Verified:* fresh clone of the branch → `flutter pub get`,
  `flutter analyze`, `flutter test`, `flutter build web` all succeed exactly
  as the README states.
- [x] **1a. Test gate (requested by the coordinating session).**
  `.claude/settings.json` Stop hook → `.claude/hooks/run-tests.sh` runs
  `flutter test` (110 s cap); exit 2 with the failing output on failure, exit 0
  on success or when `stop_hook_active` is true (no loops), exit 1
  (non-blocking) if Flutter is missing or the run times out. *Verified by
  hand:* passing suite → exit 0; with a deliberately failing test → exit 2 and
  the failure printed; same failing test with `stop_hook_active: true` →
  exit 0; Flutter hidden → exit 1. The failing test was removed afterwards.
- [x] **1b. Superpowers skills (requested by the coordinating session).**
  The coordinator pushed `test-driven-development`,
  `verification-before-completion` and `systematic-debugging` from
  obra/superpowers (MIT, licence at `.claude/skills/SUPERPOWERS-LICENSE`) in
  commit f911a76; I pulled it, read the skill files before following them,
  and credited the source in the README. They are not offered through this
  session's Skill tool, so they are read from file at the start of each step.
- [x] **2. Exercise model + checklist logic (pure Dart).** `Exercise`
  (id, name, detail), a sample exercise list marked as placeholder data, a
  `DailyChecklist` value type (toggle, isDone, completed count, all done), a
  `dateKey(DateTime)` helper (`YYYY-MM-DD`, local date), and a
  `greetingFor(DateTime, {name})` function. Unit tests for each, including
  edge cases (midnight/noon boundaries, toggling twice, unknown ids).
- [x] **3. Home screen.** Replace the counter page with the real home screen:
  greeting, today's date, exercise checklist with completion toggles and an
  "x of y done" summary; app title/description updated. State in memory only.
  Replace the template counter test with widget tests (renders list, toggle
  marks done, toggle again un-marks, summary updates). Exercise in Chromium
  and take a screenshot.
- [x] **4. `ChecklistRepository` interface + in-memory implementation.** Home
  screen loads/saves through the repository (injected), with a loading state
  and a visible error state if saving fails. Tests: state survives rebuilding
  the app with the same repository; a different day starts unchecked; a
  failing repository shows the error and does not pretend the save worked.
- [x] **5. Local persistence.** `SharedPreferencesChecklistRepository` as the
  default in `main()`, stored per day, so progress survives a restart on web
  and mobile. Unit tests against the mocked preferences store (round trip,
  per-day isolation, corrupt stored data is ignored rather than crashing).
  Verify in Chromium: tick, reload page, still ticked.
- [x] **5a. Day rollover.** If the app is open across midnight, switch to the
  new day's checklist (on resume and on a timer), with a widget test using an
  injected clock.
- [x] **6. Repo hygiene + CI.** Add Firebase config
  files (`google-services.json`, `GoogleService-Info.plist`,
  `firebase_options.dart`, `.firebaserc`, `.env*`) to `.gitignore` so they
  cannot be committed by accident; add a GitHub Actions workflow running
  `flutter analyze` and `flutter test` on pushes and pull requests.
- [x] **7. README final pass.** Update features to what now works, add a
  screenshot from the web build, a short architecture section (model →
  repository → UI) and a "Known limitations" section (Firebase not connected,
  sample exercise data, native builds unverified).
- [ ] **8. Firestore implementation — BLOCKED on "Needs from owner" item 3.**
  `FirestoreChecklistRepository` implementing the same interface
  (`users/{uid}/days/{YYYY-MM-DD}`), selected at startup only when Firebase is
  configured, local storage otherwise. Will not be started, and Firebase will
  not be mentioned as a feature, until the owner provides the project.

## Log

- **Step 1 (2026-12-03):** installed Flutter 3.32.4; baseline analyze / test /
  web build all green on the untouched checkout; wrote this plan; rewrote the
  README. Re-verified from a fresh clone of the pushed branch.
- **Step 1a (2026-12-03):** added the Stop-hook test gate and proved it by hand
  (pass → 0, deliberate failure → 2, loop guard → 0, no Flutter → 1).
- **Step 1b (2026-12-03):** pulled the coordinator's skills commit (f911a76),
  added the README credit.
- **Step 2 (2026-12-03):** `Exercise` + `sampleExercises`, `DailyChecklist`,
  `dateKey`, `greetingFor`, written test-first (each test file watched failing
  against a stub before implementing). 27 new tests (28 total). Mutation
  checks: 3 greeting, 1 dateKey and 6 checklist mutations each made the suite
  fail. Full suite passes in TZ=UTC and TZ=Pacific/Kiritimati (UTC+14).
- **Step 3 (2026-12-03):** home screen replaces the counter page. 10 widget
  tests written first (9 failed against an empty Scaffold, then 1 more for
  the sample notice failed to compile, as did the rewritten app smoke test).
  One test failed after implementation; root cause was the test (scrolling
  stopped with the tile still below the screen), fixed with `ensureVisible`.
  7 mutations of the screen, each made a test assertion fail (including a
  non-scrolling layout: "RenderFlex overflowed by 1784 pixels"). 38 tests
  pass (UTC and UTC+14); analyze clean after excluding `my_app/**`; web build
  OK; in headless Chromium the page showed greeting, date, "0 of 5 done",
  tapping the first row changed it to "1 of 5 done" with that checkbox
  checked, no page errors.
- **Step 4 (2026-12-03):** `ChecklistRepository` + `InMemoryChecklistRepository`;
  home screen loads today's progress (spinner, error + Retry) and saves on
  each tap (save first, error message on failure, taps ignored mid-save).
  15 new tests written first: 13 failed against stubs, 2 passed against
  stubs by coincidence (then shown useful by mutations). 12 mutations (3
  repository, 9 screen) each made a test assertion fail. 53 tests pass (UTC
  and UTC+14); analyze clean; web build OK; gate exit 0; Chromium: 0 -> 1 of 5
  on tap, no page errors.
- **Step 5 (2026-12-03):** `SharedPreferencesChecklistRepository` is now the
  app's storage (`shared_preferences` 2.5.3, newest that supports Dart 3.8.1).
  12 new tests written first: repository and device-storage widget tests ran
  against a do-nothing stub (8 failed; 2 passed by coincidence, then shown
  useful by mutations); app wiring tests failed to compile until
  `ExerciseTrackerApp` took a repository. One test failed after
  implementing; root cause was calling `main()` (`runApp`) inside a widget
  test; fixed by testing `createApp()`. 6 mutations (5 repository, 1 wiring)
  each made a test fail. 65 tests pass (UTC and UTC+14); analyze clean; web
  build OK; gate exit 0. Chromium: 0 -> tick -> 1 of 5, localStorage
  `flutter.checklist.2026-12-03 = ["heel-slides"]`, reload -> still 1 of 5
  with the same box checked; a fresh browser profile shows 0 of 5; no page
  errors.
- **Step 5a (2026-12-03):** day rollover. 6 widget tests with an injected
  clock written first: 5 failed on assertions against the old screen, 1
  ("does not reload within the same day") passed because there was no timer,
  then shown useful by a mutation. 7 mutations (no timer, ignore app resume,
  reload every minute, switch during a save, timer not cancelled, greeting not
  refreshed, reload keeps old day) each made the suite fail. 71 tests pass
  (UTC and UTC+14); analyze clean; web build OK; gate exit 0. Chromium with
  Playwright's fake clock: 23:59 "Tuesday, March 10" 1 of 5 -> 2 min later
  "Wednesday, March 11", 0 of 5, "Good morning", localStorage still holds
  `flutter.checklist.2026-03-10 = ["ankle-pumps"]`; no page errors. Step 5
  reload check re-run: still passes.
- **Step 6 (2026-12-03):** `.gitignore` now covers Firebase config files,
  `.env*`/`*.env` and `service-account*.json` (checked with `git
  check-ignore` on 8 dummy paths, all ignored; 5 real files not ignored; no
  tracked file matches the new rules; `git add -A --dry-run` with dummy
  `google-services.json`, `firebase_options.dart` and `.env` staged none of
  them). `.github/workflows/ci.yml` added; the push including it was accepted.
  First run on GitHub (run 47219167384, commit 23f5342): success in about
  1.5 minutes with Flutter stable-3.32.4; every step succeeded; analyze "No
  issues found!", 71 tests passed and 0 failed. Same steps run locally on a
  fresh clone: 71 passed, analyze clean, web build OK, gate exit 0.
- **Step 7 (2026-12-03):** README rewritten: screenshot, what it does,
  sample-data and no-Firebase statements, project history (started as the
  starter template; features built afterwards with Claude Code), architecture,
  known limitations. Every file path, setting and behaviour named in the
  README was checked against the code (all 14 paths exist, all 8 `lib/` files
  listed, `lib/logic` has no Flutter imports, storage key, check interval, CI
  triggers, package id, 5 nested copies, no Firebase anywhere in lib or
  pubspec).
