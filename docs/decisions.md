# Decisions

## 2026-12-22 — Check for releases on Linux, use macOS only to verify a bump

Before: The whole `bump` job ran on `macos-latest` every six hours, even with no new release. Its push used `GITHUB_TOKEN`, so the `test` workflow never ran on bump commits.
Decision: A `check` job on `ubuntu-latest` detects a new release; the macOS `bump` job runs only if there is one, and starts `test` explicitly after pushing.
Reason: Run 50994124596 failed after 15 minutes because no macOS arm64 runner was available, although there was nothing to bump. Commit 997a48d (kmet 0.6.2) has no `test` run, so its Intel and Linux builds were not tested. A real bump can still hit a runner shortage; the next scheduled run retries it.

## 2026-12-22 — Check for releases once a day

Before: The `bump` workflow ran every six hours.
Decision: Run it once a day, at 18:23 UTC (02:23 in Taiwan).
Reason: The maintainer decided that a daily check is enough; `workflow_dispatch` covers urgent releases.

## 2026-12-22 — Separate running the kmet binary from write access

Before: One macOS job installed and ran the downloaded `kmet` while holding a token with `contents: write` and `actions: write`.
Decision: A read-only `verify` job installs and tests; a `commit` job with write access pushes and never runs the binary. Both check the regenerated formula against the sha256 from the `check` job.
Reason: An automated security review of cd918c6 noted that a tampered kmet release could use the token to rewrite this tap. The checksum keeps a release that changes between jobs from being committed untested.

## 2026-12-22 — Retry once when no runner is available

Before: A job that got no runner failed, and a bump then waited for the next daily run.
Decision: A `retry` workflow reruns the failed jobs of `bump` and `test` once, only if every failed job has the "not acquired by Runner" annotation.
Reason: Runs 50994124596 and 51017874150 were both dropped after about 15 minutes in the queue, and we found no setting to extend that. The maintainer chose one retry; real failures are not rerun.
