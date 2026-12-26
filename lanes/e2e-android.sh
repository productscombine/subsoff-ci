#!/usr/bin/env bash
# e2e-android.sh - runs INSIDE the emulator step (cwd = the private code). Installs the e2e APK, lets the device reach
# the fixture backend on the runner's port 8790, and runs the Maestro flows with the code's own runner, which starts
# that backend (tools/e2e-backend/runner.mjs). Every output goes to files; this log gets exit codes only.
# It always exits 0: the verdict step reads the runner's log, so the logs are pushed whatever happened here.
set -uo pipefail
out="$RUNNER_TEMP/out"
adb install -r "$RUNNER_TEMP/app.apk" > "$out/adb-install.log" 2>&1; echo "apk install rc $?"
adb reverse tcp:8790 tcp:8790 > "$out/adb-reverse.log" 2>&1; echo "adb reverse tcp:8790 rc $?"
# shots-2612i (26.12): a launcher «isn't responding» dialog covered the app. Hide error dialogs, let the launcher
# settle on the home screen, close any dialog already shown.
adb shell settings put global hide_error_dialogs 1 > /dev/null 2>&1 || true
adb shell input keyevent KEYCODE_HOME > /dev/null 2>&1 || true
sleep 20
adb shell am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS > /dev/null 2>&1 || true
if [ "${WHAT:-e2e-android}" = "store-shots" ]; then
  # what=store-shots: the store screenshots of tools/store-shots/render.mjs (F-REL-08) from the same e2e build and
  # fixture backend; the PNGs go to the result branch under shots/ (our own screens, no secret).
  STORE_SHOTS_PARTIAL=1 node tools/store-shots/render.mjs --out "$out/shots" --maestro-output "$out/maestro-shots.log" > "$out/render.log" 2>&1
  echo "store-shots rc $?"
else
  node tools/e2e-backend/runner.mjs --maestro-output "$out/maestro.log" > "$out/runner.log" 2>&1; echo "flows runner rc $?"
fi
adb logcat -d -t 20000 > "$out/logcat.log" 2>&1 || true
# Maestro's own debug output (a screenshot at each failed step, the command log): the only view of the screen a
# failed flow saw. Our own app screens and logs, no secret.
if [ -d "$HOME/.maestro/tests" ]; then cp -r "$HOME/.maestro/tests" "$out/maestro-debug" 2> /dev/null || true; fi
adb exec-out screencap -p > "$out/last-screen.png" 2> /dev/null || true
exit 0
