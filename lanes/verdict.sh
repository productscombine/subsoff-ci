#!/usr/bin/env bash
# verdict.sh <e2e-android|e2e-ios>   (cwd = the private code). Prints the verdict lines of the flows runner (flow names,
# run ids, exit codes: the runner prints nothing else) and writes $RUNNER_TEMP/out/verdict.json with the code's own
# scripts/e2e-verdict.mjs when the ref has it. The exit code is the verdict: 0 green, 1 red.
set -uo pipefail
kind="${1:-}"; out="$RUNNER_TEMP/out"; log="$out/runner.log"
[[ "$kind" =~ ^e2e-(android|ios)$ ]] || { echo "verdict: bad kind"; exit 1; }
[ -f "$log" ] || { echo "VERDICT $kind FAIL (the flows did not start: no runner log)"; exit 1; }
grep -E '^(PASS|FAIL) e2e-runner: (F[0-9]+-[A-Za-z0-9-]+ run [A-Za-z0-9-]+ exit -?[0-9]+|[0-9]+ flows passed|[0-9]+ of [0-9]+ flows failed)$|^SKIP e2e-runner: maestro-missing' "$log" | cut -c1-160
sha="$(git rev-parse HEAD)"
if [ -f scripts/e2e-verdict.mjs ]; then
  node scripts/e2e-verdict.mjs write --kind "$kind" --sha "$sha" --log "$log" --out "$out/verdict.json"
  exit $?
fi
# a ref older than F-AUDIT-05 has no verdict script: the runner's own summary line decides
if grep -qE '^PASS e2e-runner: [1-9][0-9]* flows passed$' "$log" && ! grep -qE '^(FAIL|SKIP) e2e-runner' "$log"; then
  echo "VERDICT $kind PASS (no verdict.json: the ref has no scripts/e2e-verdict.mjs)"; exit 0
fi
echo "VERDICT $kind FAIL"; exit 1
