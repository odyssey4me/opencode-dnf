# AGENTS.md — opencode-dnf

For repo context, see [README.md](README.md) (user install), [CONTRIBUTING.md](CONTRIBUTING.md) (dev workflow), and [SECURITY.md](SECURITY.md) (signing/hardening). This file is only for agent handoff — do not duplicate those docs.

- **What it is:** `repodata`-only shim on Pages for `anomalyco/opencode` Releases; no RPMs in git.
- **Current state:** `main` at `odyssey4.me/opencode-dnf`, `KEEP_VERSIONS=10`, Fedora + podman, `registry.fedoraproject.org/fedora:45` in CI, linear history (rebase or squash, no merge commits).
- **Do not add:** `HANDOFF.md` was a one-time handoff artifact (removed).
- **No duplication:** `scripts/fetch-upstream.py` + `scripts/build-repodata.sh` are the single source for fetch/createrepo/rewrite. `Makefile` (`make lint/build/test`) and CI (`ci.yml:test-dnf`, `sync.yml`) are thin wrappers around them — same scripts, same `KEEP_VERSIONS` handling. Apply changes in scripts, not in workflow heredocs.
