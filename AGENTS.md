# AGENTS.md - opencode-dnf

## Purpose

DNF/YUM repo for OpenCode Desktop on Fedora. Hosts only `repodata` on GitHub Pages; RPMs stay on upstream `anomalyco/opencode` GitHub Releases. No rebuild, no binary storage in git (RPM is 171 MB, exceeds 100 MB GitHub file limit).

Originated from `~/src/gitlab.cee.redhat.com/journal` discussion 2026-12-20. See `HANDOFF.md` for full context and remaining work.

## Structure

- `.github/workflows/sync.yml` — daily cron + manual dispatch: fetch last N releases, `createrepo_c`, rewrite `primary.xml.gz` location hrefs to absolute upstream URLs, deploy `repodata/` to Pages
- `scripts/rewrite-repodata.py` — rewrites primary.xml.gz location hrefs to `https://github.com/anomalyco/opencode/releases/download/vX.Y.Z/opencode-desktop-linux-{x86_64,aarch64}.rpm`, then recomputes repomd.xml checksums
- `opencode.repo` — template `.repo` file with `REPLACE_ME` placeholder, replaced at deploy time with actual `https://<owner>.github.io/<repo>` URL
- `README.md` — user-facing setup docs

## Key decisions

- `KEEP_VERSIONS=10` so `dnf downgrade` and `dnf history` work (not just latest)
- Two arches: `x86_64` (`opencode-desktop-linux-x86_64.rpm`) and `aarch64` (`opencode-desktop-linux-aarch64.rpm`)
- Pages hosts only `repodata/`, not RPMs — dnf fetches RPMs directly from upstream Releases via absolute `location href`
- `createrepo_c` runs in CI (ubuntu-latest, apt install), not locally. No local `createrepo_c` required.
- No GPG signing yet (`gpgcheck=0`). Add later via repo secret if desired.

## Development

No local build needed. Test logic by triggering workflow manually. To test rewrite script locally:

```bash
# Simulate with a local repo dir
mkdir -p /tmp/test-repo/fedora/45/x86_64
# download an RPM, run createrepo_c, then:
python3 scripts/rewrite-repodata.py --repo-dir /tmp/test-repo/fedora/45/x86_64 --upstream-map /tmp/upstream-map.json
```

## Conventions

- Public repo expected: `github.com/odyssey4me/opencode-dnf` (GitHub login is `odyssey4me`, email `jpretori@redhat.com`)
- Pages source: GitHub Actions (not branch)
- Base URL pattern: `https://<owner>.github.io/<repo>/fedora/$releasever/$basearch`
