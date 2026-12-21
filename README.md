# opencode-dnf

[![CI](https://github.com/odyssey4me/opencode-dnf/actions/workflows/ci.yml/badge.svg)](https://github.com/odyssey4me/opencode-dnf/actions/workflows/ci.yml)
[![Sync repo](https://github.com/odyssey4me/opencode-dnf/actions/workflows/sync.yml/badge.svg)](https://github.com/odyssey4me/opencode-dnf/actions/workflows/sync.yml)
[![Pages](https://img.shields.io/badge/Pages-odyssey4.me-blue)](https://odyssey4.me/opencode-dnf/)

DNF/YUM repo for OpenCode Desktop on Fedora, hosting only `repodata` on GitHub Pages. RPMs stay on upstream GitHub Releases (`anomalyco/opencode`), so this repo never stores 170 MB binaries in git.

## How it works

- GitHub Action runs daily (and on demand) — fetches last `KEEP_VERSIONS` releases from `anomalyco/opencode`
- Downloads each `opencode-desktop-linux-x86_64.rpm` + `aarch64.rpm` ephemerally in CI
- Runs `createrepo_c` to generate `repodata/`
- Rewrites `primary.xml` so `<location href="...">` is an absolute URL to upstream releases (no RPMs deployed to Pages)
- Deploys only `repodata/` to Pages via `actions/deploy-pages`

Result: `baseurl=https://odyssey4.me/opencode-dnf/fedora/$releasever/$basearch` works with normal `dnf update`, but Pages stays ~2 MB.

## Install on Fedora

```bash
sudo curl -o /etc/yum.repos.d/opencode.repo https://odyssey4.me/opencode-dnf/opencode.repo
sudo dnf update opencode
# optional: auto-apply
sudo dnf install -y dnf-automatic
sudo systemctl enable --now dnf-automatic.timer
```

Disable the built-in updater so it doesn't fight DNF — for example, in `~/.opencode/opencode.json`:

```json
{ "update": "disable" }
```

Verify: `dnf repolist | grep opencode`, `dnf list opencode --showduplicates`

See [CONTRIBUTING.md](CONTRIBUTING.md) for dev validation and [SECURITY.md](SECURITY.md) for signing.

## Configuration

Edit `.github/workflows/sync.yml` env:

- `KEEP_VERSIONS`: how many upstream releases to keep in repodata (default 10, supports `dnf downgrade` / `dnf history`)

## Local validation (same as CI)

Clone and run what CI does — no GitHub needed. **Assumes Fedora workstation with podman** (the dev environment this repo targets). CI uses `registry.fedoraproject.org/fedora:45`, not Docker Hub or Quay.

Prerequisites (auto-installed if missing): `createrepo_c`, `zstd`, `python3`, `curl`, `gh` (for fetch), `podman` (fallback if `dnf` not present locally).

```bash
git clone https://github.com/odyssey4me/opencode-dnf && cd opencode-dnf
make lint          # py_compile + actionlint (if installed)
make build         # KEEP_VERSIONS=1 by default; KEEP_VERSIONS=10 make build for full
make test          # build + dnf makecache/list via local dnf or podman Fedora container
make serve         # python http.server on _site/
```

CI (`.github/workflows/ci.yml`) calls the same `scripts/fetch-upstream.py` and `scripts/build-repodata.sh` then `test-dnf` in `registry.fedoraproject.org/fedora:45` — local `make` is identical.

## Files

- `scripts/fetch-upstream.py` — fetch last N releases, download RPMs, emit tags.txt + upstream-maps
- `scripts/build-repodata.sh` — createrepo_c + rewrite to absolute URLs, copy to _site
- `scripts/rewrite-repodata.py` — rewrites `location href` to upstream URLs and fixes zstd checksums
- `.github/workflows/sync.yml` — scheduled sync + Pages deploy (calls same scripts)
- `.github/workflows/ci.yml` — PR checks: lint + dry-run + DNF integration test in Fedora container
- `opencode.repo` — template `.repo` file served from Pages (also at repo root for `curl`)

## Security

No signing by default (`gpgcheck=0`). Upstream RPMs are published unsigned, so this repo does not re-sign them.

## Why not just point a .repo at upstream?

Upstream has no `repodata/` — GitHub Releases is not a DNF repo. Someone must host `repomd.xml`/`primary.xml.gz`. This repo is that someone, without rebuilding or storing binaries.
