# subsoff-ci

Runs the merge train of the Subsoff app on GitHub Actions. This repository holds only the workflow. The product code is private:
the workflow fetches it with a deploy key for the run, and its log shows only verdict lines (item ids, gate names, exit codes).
Started by hand (`workflow_dispatch`) by the team; pull requests and forks start nothing.
