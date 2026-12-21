# opencode-dnf

DNF/YUM repo for OpenCode Desktop on Fedora, hosting only `repodata` on GitHub Pages. RPMs stay on upstream GitHub Releases (`anomalyco/opencode`), so this repo never stores 170 MB binaries in git.

## How it works

- GitHub Action runs daily (and on demand) — fetches last `KEEP_VERSIONS` releases from `anomalyco/opencode`
- Downloads each `opencode-desktop-linux-x86_64.rpm` + `aarch64.rpm` ephemerally in CI
- Runs `createrepo_c` to generate `repodata/`
- Rewrites `primary.xml.gz` so `<location href="...">` is an absolute URL to upstream releases (no RPMs deployed to Pages)
- Deploys only `repodata/` to `gh-pages` via `actions/deploy-pages`

Result: `baseurl=https://<you>.github.io/opencode-dnf/fedora/$releasever/$basearch` works with normal `dnf update`, but Pages stays ~2 MB.

## Setup

1. Create a new **public** repo on GitHub (e.g. `jpretori/opencode-dnf`) and push this scaffold.
2. In GitHub: Settings → Pages → Build and deployment → Source: **GitHub Actions**.
3. Trigger the workflow: Actions → Sync repo → Run workflow (or wait for daily cron).
4. Install on Fedora:

```bash
sudo curl -o /etc/yum.repos.d/opencode.repo https://jpretori.github.io/opencode-dnf/opencode.repo
sudo dnf update opencode
# optional: auto-apply
sudo dnf install -y dnf-automatic
sudo systemctl enable --now dnf-automatic.timer
```

Disable the built-in Electron updater in `~/.config/opencode/opencode.json` → `"autoUpdate": false` so it doesn't fight DNF.

## Configuration

Edit `.github/workflows/sync.yml` env:

- `KEEP_VERSIONS`: how many upstream releases to keep in repodata (default 10, supports `dnf downgrade` / `dnf history`)
- `ARCHES`: `x86_64,aarch64` (aarch64 covers `opencode-desktop-linux-aarch64.rpm`)

## Local validation (same as CI)

Clone and run what CI does — no GitHub needed. **Assumes Fedora workstation with podman** (the dev environment this repo targets; dnf is expected to exist). CI uses the same assumption via `registry.fedoraproject.org/fedora:45`, not Docker Hub or Quay.

Prerequisites (auto-installed if missing): `createrepo_c`, `zstd`, `python3`, `curl`, `gh` (for fetch), `podman` (fallback if `dnf` not present locally).

```bash
git clone https://github.com/odyssey4me/opencode-dnf && cd opencode-dnf
make lint          # py_compile + actionlint (if installed)
make build         # KEEP_VERSIONS=1 by default; KEEP_VERSIONS=10 make build for full
make test          # build + dnf makecache/list via local dnf or podman Fedora container
make serve         # python http.server on _site/
```

CI (`.github/workflows/ci.yml`) calls the same `scripts/fetch-upstream.py` and `scripts/build-repodata.sh` then `test-dnf` in `registry.fedoraproject.org/fedora:45` — local `make` is identical. No Docker required; Quay is not used.

## Files

- `scripts/fetch-upstream.py` — fetch last N releases, download RPMs, emit tags.txt + upstream-maps
- `scripts/build-repodata.sh` — createrepo_c + rewrite to absolute URLs, copy to _site
- `scripts/rewrite-repodata.py` — rewrites `location href` to upstream URLs and fixes zstd checksums
- `.github/workflows/sync.yml` — scheduled sync + Pages deploy (calls same scripts)
- `.github/workflows/ci.yml` — PR checks: lint + dry-run + DNF integration test in Fedora container
- `opencode.repo` — template `.repo` file served from Pages (also at repo root for `curl`)

## Security

No signing by default (`gpgcheck=0`). To add signing, generate a GPG key, add as repo secret, and extend the workflow to `rpmsign` ephemeral RPMs before `createrepo_c` and publish the pubkey as `RPM-GPG-KEY-opencode`.

## Why not just point a .repo at upstream?

Upstream has no `repodata/` — GitHub Releases is not a DNF repo. Someone must host `repomd.xml`/`primary.xml.gz`. This repo is that someone, without rebuilding or storing binaries.
