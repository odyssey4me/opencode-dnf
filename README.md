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

## Files

- `.github/workflows/sync.yml` — scheduled sync + Pages deploy
- `scripts/rewrite-repodata.py` — rewrites `location href` to absolute upstream URLs and re-checksums `repomd.xml`
- `opencode.repo` — template `.repo` file served from Pages (also at repo root for `curl`)

## Security

No signing by default (`gpgcheck=0`). To add signing, generate a GPG key, add as repo secret, and extend the workflow to `rpmsign` ephemeral RPMs before `createrepo_c` and publish the pubkey as `RPM-GPG-KEY-opencode`.

## Why not just point a .repo at upstream?

Upstream has no `repodata/` — GitHub Releases is not a DNF repo. Someone must host `repomd.xml`/`primary.xml.gz`. This repo is that someone, without rebuilding or storing binaries.
