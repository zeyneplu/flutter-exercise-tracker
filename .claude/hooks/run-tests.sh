#!/usr/bin/env bash
# Claude Code Stop hook: a turn may not end while the test suite is failing.
#
# Exit codes (see https://code.claude.com/docs/en/hooks):
#   0  tests pass, or we are already continuing because of this hook
#   2  tests fail -> the failing output goes to stderr and the stop is blocked
#   1  the gate could not run (no Flutter SDK, or timed out) -> reported, not blocking
set -u

# The hook receives JSON on stdin. When stop_hook_active is true Claude is
# already continuing because of a Stop hook, so let it stop: never loop.
input=""
if [ ! -t 0 ]; then
  input="$(cat)"
fi
if printf '%s' "$input" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

project_dir="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
cd "$project_dir" || { echo "run-tests.sh: cannot cd to $project_dir" >&2; exit 1; }

# Find Flutter: PATH first, then FLUTTER_ROOT, then common install locations.
flutter_bin="$(command -v flutter || true)"
if [ -z "$flutter_bin" ]; then
  for candidate in "${FLUTTER_ROOT:-}" /opt/flutter-sdk/flutter /opt/flutter "$HOME/flutter" "$HOME/development/flutter"; do
    if [ -n "$candidate" ] && [ -x "$candidate/bin/flutter" ]; then
      flutter_bin="$candidate/bin/flutter"
      break
    fi
  done
fi
if [ -z "$flutter_bin" ]; then
  echo "run-tests.sh: Flutter SDK not found, tests were NOT run (gate skipped)." >&2
  exit 1
fi

# Keep the whole hook under two minutes.
output="$(timeout 110 "$flutter_bin" test --reporter expanded 2>&1)"
status=$?

if [ "$status" -eq 0 ]; then
  exit 0
fi
if [ "$status" -eq 124 ]; then
  echo "run-tests.sh: 'flutter test' timed out after 110s; result unknown (gate skipped)." >&2
  exit 1
fi

{
  echo "Tests are failing (flutter test exited $status). Fix them before ending the turn."
  echo
  printf '%s\n' "$output" | tail -n 80
} >&2
exit 2
