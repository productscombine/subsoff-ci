# subsoff-ci

Runs the merge train, the device tests and the builds of the Subsoff app on GitHub Actions. This repository holds only
the workflows and their small lane scripts. The product code is private: a workflow fetches it with a deploy key for the
run, and its log shows only verdict lines (item ids, gate names, flow names, exit codes, an APK's sha256 and size).
Full logs and built files go back to the private repository on a result branch; nothing is uploaded here as an artifact.
Started by hand (`workflow_dispatch`) by the team; pull requests and forks start nothing.

| Workflow | Inputs | Result branch in the private repository |
|---|---|---|
| `train.yml` | name, items, base, pre | `train-result/<name>` |
| `eas-project.yml` | ref | none (prints the project id and owner) |
| `app.yml` what=`e2e-android` | ref, name | `e2e-result/<name>`: logs + `verdict.json` |
| `app.yml` what=`e2e-ios` | ref, name | `e2e-result/<name>`: logs + `verdict.json` |
| `app.yml` what=`build-apk` | ref, name, version (optional) | `build-result/<name>`: the APK, `RESULT.md`, logs |

A name is new for each run: a result branch is pushed plainly, never forced, so a used name is refused.

Secrets (repository settings, never in a file or a log): `SUBSOFF_DEPLOY_KEY` (read and write on the private code),
`EXPO_TOKEN`, and for `build-apk` `ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`.
