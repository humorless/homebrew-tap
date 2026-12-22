# Decisions

## 2026-12-22 — Check for releases on Linux, use macOS only to verify a bump

Before: The whole `bump` job ran on `macos-latest` every six hours, even with no new release. Its push used `GITHUB_TOKEN`, so the `test` workflow never ran on bump commits.
Decision: A `check` job on `ubuntu-latest` detects a new release; the macOS `bump` job runs only if there is one, and starts `test` explicitly after pushing.
Reason: Run 50994124596 failed after 15 minutes because no macOS arm64 runner was available, although there was nothing to bump. Commit 997a48d (kmet 0.6.2) has no `test` run, so its Intel and Linux builds were not tested. A real bump can still hit a runner shortage; the next scheduled run retries it.

## 2026-12-22 — Check for releases once a day

Before: The `bump` workflow ran every six hours.
Decision: Run it once a day, at 18:23 UTC (02:23 in Taiwan).
Reason: The maintainer decided that a daily check is enough; `workflow_dispatch` covers urgent releases.
