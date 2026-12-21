# Contributing to opencode-dnf

This repo is a thin `repodata` shim — no RPMs in git, no rebuilds. Keep it simple.

## Assumptions

- **Fedora workstation with podman** (dev target). CI uses `registry.fedoraproject.org/fedora:45`.
- `createrepo_c`, `zstd`, `python3`, `curl`, `gh` installed (Makefile auto-installs `createrepo_c`/`zstd` via `sudo dnf`).
- Upstream is `anomalyco/opencode` GitHub Releases; we mirror via absolute `location href`.

## Workflow

1. Branch from `main` (`git checkout -b fix/foo`), make changes.
2. Validate locally (same as CI):
   ```bash
   make lint                 # py_compile + actionlint if installed
   make build                # KEEP_VERSIONS=1 (quick) or KEEP_VERSIONS=10 make build
   make test                 # http.server + dnf makecache/list in Fedora container or native dnf
   ```
3. Push and open PR — must pass `lint-and-test` + `test-dnf`, maintain linear history (no merge commits).

## History

- Clean history only: **squash or rebase**, merge commits disabled (`allow_merge_commit: false`, `required_linear_history: true`).
- **Dependabot** handles `github-actions` weekly (minor/patch grouped). It auto-merges via `dependabot-automerge.yml` (`--rebase`) when `lint-and-test` is green. Labels `dependencies`/`github-actions` must exist (already created).
- Manual PRs: respect multiple commits → prefer **Rebase and merge** in UI.

## Adding a change

- Keep `KEEP_VERSIONS` (default 10) unless you have a reason — supports `dnf downgrade`/`history`.
- Touching `scripts/` or `.github/workflows/sync.yml` triggers the daily `Sync repo` → deploy. Schedule-only deploys are skipped if `tags.txt` hasn't changed; pushes always deploy.
- For signing (`gpgcheck=1`): generate GPG key, add as repo secret, `rpmsign` ephemeral RPMs before `createrepo_c`, publish `RPM-GPG-KEY-opencode`.

## Docs

- `README.md` — user install + local validation
- `AGENTS.md` — agent handoff (thin, links here — do not duplicate)
- This file — contributor guide

## Security

No secrets in PRs. Enable Dependabot security updates in Settings → Code security. Report vulnerabilities via private vulnerability reporting.
