#!/usr/bin/env bash
# push-result.sh <kind> <name> <dir>   (cwd = the checkout of the private code; its pushes go to subsoff-results, results-remote.sh)
# Pushes the files of <dir> as ONE parentless commit to the branch <kind>-result/<name> of the private repository.
# A plain push, never forced: a name is new for each run, an existing branch is refused. Prints one line, no file text.
set -uo pipefail
kind="${1:-}"; name="${2:-}"; dir="${3:-}"
[[ "$kind" =~ ^(e2e|build|nightly)$ ]] || { echo "push-result: bad kind"; exit 1; }
[[ "$name" =~ ^[a-z0-9][a-z0-9-]{1,40}$ ]] || { echo "push-result: bad name"; exit 1; }
[ -d "$dir" ] || { echo "push-result: no result folder"; exit 1; }
code="$(git rev-parse --absolute-git-dir)" || { echo "push-result: not in the code checkout"; exit 1; }
index="$(mktemp -u)"
tree="$(cd "$dir" && GIT_DIR="$code" GIT_WORK_TREE="$dir" GIT_INDEX_FILE="$index" git add -A -f . > /dev/null 2>&1 \
  && GIT_DIR="$code" GIT_INDEX_FILE="$index" git write-tree 2> /dev/null)"
rm -f "$index"
[ -n "$tree" ] || { echo "push-result: could not store the files"; exit 1; }
commit="$(git -c user.name=subsoff-ci -c user.email=subsoff-ci@users.noreply.github.com \
  commit-tree "$tree" -m "$kind result $name (runner run ${GITHUB_RUN_ID:-local})")" || { echo "push-result: no commit"; exit 1; }
for try in 1 2 3; do
  if git push -q origin "$commit:refs/heads/$kind-result/$name" > /dev/null 2>&1; then
    echo "result pushed: branch $kind-result/$name of the private results repository"
    exit 0
  fi
  sleep $((try * 10))
done
echo "result push FAILED: branch $kind-result/$name (does it exist already? give a new name)"
exit 1
