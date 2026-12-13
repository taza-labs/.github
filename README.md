# taza-labs

Organization-wide CI factory: reusable workflows, shared scripts and
prompts consumed by every `taza-labs` project. Heavy builds run on
Oracle Cloud ARM64 workers, long OpenCode reviews on the maintainer's
laptop, everything else on free cloud tiers in parallel — the shared
Gradle cache and Garage S3 artifacts live on the personal homelab,
reachable over Tailscale only.

## Layout

| Path | Role |
|:---|:---|
| `.github/workflows/` | `reusable-ci-and-review.yml` (the factory), `build-runner-image.yml` (weekly image) |
| `scripts/` | Job bodies: triage, reports sync, lint, iOS/Docker tests, review bootstrap/run, `/oc fix`, `post-review.py` |
| `scripts/tailscale-up.sh` · `s3-sync.sh` | Tailnet join (Linux/macOS) · Garage sync (path-style) |
| `prompts/` | `review.md`, `fix.md` — zero prompt text in YAML |
| `runner-image/` | Pre-baked multi-arch runner image (GHCR weekly) |

## Use from a project

Copy `caller-ci.yml` from the template kit into the project's
`.github/workflows/ci.yml`. The caller pins this repository at `@v1`;
each job checks this repo back out at the same ref into `.ci-factory`
and runs those scripts. Branch `main` and tag-branch `v1` are kept in
sync on every factory change.

## Example

```yaml
uses: taza-labs/.github/.github/workflows/reusable-ci-and-review.yml@v1
secrets: inherit
```
