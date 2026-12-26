#!/usr/bin/env bash
# e2e-android.sh - runs INSIDE the emulator step (cwd = the private code). Installs the e2e APK, lets the device reach
# the fixture backend on the runner's port 8790, and runs the Maestro flows with the code's own runner, which starts
# that backend (tools/e2e-backend/runner.mjs). Every output goes to files; this log gets exit codes only.
# It always exits 0: the verdict step reads the runner's log, so the logs are pushed whatever happened here.
set -uo pipefail
out="$RUNNER_TEMP/out"
adb install -r "$RUNNER_TEMP/app.apk" > "$out/adb-install.log" 2>&1; echo "apk install rc $?"
adb reverse tcp:8790 tcp:8790 > "$out/adb-reverse.log" 2>&1; echo "adb reverse tcp:8790 rc $?"
node tools/e2e-backend/runner.mjs --maestro-output "$out/maestro.log" > "$out/runner.log" 2>&1; echo "flows runner rc $?"
adb logcat -d -t 20000 > "$out/logcat.log" 2>&1 || true
exit 0
