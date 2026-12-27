#!/usr/bin/env bash
# results-remote.sh   (cwd = the checkout of the private code; env SUBSOFF_RESULTS_KEY)
# Kirill 27.12.2026 «1. А»: the code key of this runner is READ-ONLY. Every push of a run (result branches, a train's merges,
# deploy logs) goes to the private repository productscombine/subsoff-results, with its own key that can write there only.
# Fetches keep the code key that actions/checkout set; pushes of «origin» go to the results repository by the host alias
# github-results. Prints one line, never a key.
set -uo pipefail
[ -n "${SUBSOFF_RESULTS_KEY:-}" ] || { echo "results-remote: no SUBSOFF_RESULTS_KEY"; exit 1; }
cmd="$(git config --get core.sshCommand)" || { echo "results-remote: no ssh command of the checkout"; exit 1; }
codekey="$(printf '%s' "$cmd" | grep -oE -- '-i "[^"]+"' | head -1 | cut -d'"' -f2)"
known="$(printf '%s' "$cmd" | grep -oE 'UserKnownHostsFile=[^" ]+' | head -1 | cut -d= -f2)"
# actions/checkout writes these paths with a literal $RUNNER_TEMP (so they work in a container): expand it here
codekey="${codekey//\$RUNNER_TEMP/$RUNNER_TEMP}"; known="${known//\$RUNNER_TEMP/$RUNNER_TEMP}"
[ -s "$codekey" ] && [ -s "$known" ] || { echo "results-remote: the checkout's key files were not found"; exit 1; }
rk="$RUNNER_TEMP/results_key"; cfg="$RUNNER_TEMP/results_ssh_config"
( umask 077; printf '%s\n' "$SUBSOFF_RESULTS_KEY" > "$rk" )
cat > "$cfg" <<CFG
Host github.com
  IdentityFile $codekey
  IdentitiesOnly yes
  UserKnownHostsFile $known
  StrictHostKeyChecking yes
Host github-results
  HostName github.com
  HostKeyAlias github.com
  IdentityFile $rk
  IdentitiesOnly yes
  UserKnownHostsFile $known
  StrictHostKeyChecking yes
CFG
git config core.sshCommand "ssh -F $cfg"
git remote set-url --push origin git@github-results:productscombine/subsoff-results.git
echo "pushes of this run go to the private results repository"
