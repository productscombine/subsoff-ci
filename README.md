# subsoff-ci

Runs the merge train of the Subsoff app on GitHub Actions. This repository holds only the workflow. The product code is private:
the workflow fetches it with a deploy key for the run, and its log shows only verdict lines (item ids, gate names, exit codes).
Started by hand (`workflow_dispatch`) by the team; pull requests and forks start nothing.

`deploy` (`.github/workflows/deploy.yml`) runs the backend's deploy commands the same way: `what` is `smoke` (checks only, the
default), `migrate`, `deploy` or `set-webhook`, `ref` the code branch. The Cloudflare token and account id are repo secrets
passed to the one step as environment variables. The log shows check names, exit codes and seconds; the full output goes to
the private repo (branch `deploy-result/<what>-<run id>`).
