# Handoff — opencode-dnf

## Context for next agent

**User**: Jesse Pretorius (jpretori@redhat.com), Fedora 45 Workstation, has `opencode-2.6.4-1` installed locally from upstream RPM (unsigned, no repo). Built-in Electron updater hangs.

**Goal**: Replace manual `rpm -i` + hanging updater with normal `dnf update` via a DNF repo that does not rebuild anything — just re-exposes upstream's already-hosted RPMs.

**Upstream**: `github.com/anomalyco/opencode` — publishes `opencode-desktop-linux-x86_64.rpm` (171 MB for v2.6.6) and `opencode-desktop-linux-aarch64.rpm` per release at `https://github.com/anomalyco/opencode/releases/download/vX.Y.Z/`. No `repodata` hosted (checked 2026-12-20). Latest is v2.6.6, user is on v2.6.4.

**Why GitHub Pages + repodata-only**: User wants simple, no COPR, keeps enough versions back for `dnf update`/`downgrade`. GitHub has no native yum facility (`ghcr.io` is containers only). Solution: new repo hosts only `repodata/` on Pages; RPMs stay on upstream Releases via absolute `location href` in `primary.xml.gz`. This avoids 100 MB GitHub file limit and 1 GB Pages soft limit.

## What is done

- Scaffold created at `~/src/github.com/odyssey4me/opencode-dnf` (also copied from `journal/.scratch/opencode-dnf-scaffold`)
- Files: `.github/workflows/sync.yml`, `scripts/rewrite-repodata.py`, `opencode.repo`, `README.md`, `AGENTS.md`, this file
- Git initialized on `main`, not yet pushed, no commits yet (staged)
- Workflow tested for Python syntax (py_compile ok), not yet run in Actions
- Placeholder `REPLACE_ME` in workflow and `opencode.repo` will be replaced at deploy time with actual `https://<owner>.github.io/<repo>` (derived from `github.repository` in Action)

## What remains

1. **Create GitHub repo**: `gh repo create odyssey4me/opencode-dnf --public --description "DNF repo for OpenCode Desktop (repodata-only mirror of upstream releases)"` or via web
2. **Push**: `git commit -m "Initial: repodata-only DNF repo on Pages" && git push -u origin main`
3. **Enable Pages**: Settings → Pages → Build and deployment → Source: GitHub Actions
4. **First run**: Actions → Sync repo → Run workflow → verify Pages deploys to `https://odyssey4me.github.io/opencode-dnf/`
5. **Verify**: `curl https://odyssey4me.github.io/opencode-dnf/opencode.repo` and `curl https://odyssey4me.github.io/opencode-dnf/fedora/45/x86_64/repodata/repomd.xml` should return 200
6. **Test on Fedora 45**: `sudo curl -o /etc/yum.repos.d/opencode.repo https://odyssey4me.github.io/opencode-dnf/opencode.repo && sudo dnf check-update && sudo dnf update opencode` — should see 2.6.6 available, download from upstream URL
7. **Optional**: Add `dnf-automatic.timer` or document `autoUpdate: false` in `~/.config/opencode/opencode.json` to disable hanging updater

## Open questions / decisions for next agent

- Repo name: user said `~/src/github*` — placed at `odyssey4me/opencode-dnf` (matches `gh api user` login). Confirm if they want `jpretori` org instead.
- `KEEP_VERSIONS=10` — adjust if upstream releases daily (currently ~1/day). 10 is safe for Fedora metadata_expire=6h.
- Signing: currently `gpgcheck=0`. If user wants `gpgcheck=1`, need to generate GPG key, add private key as Actions secret, sign ephemeral RPMs, publish pubkey.
- Verify `dnf` follows absolute `location href` (expected yes on F45 with libsolv, but test with `dnf --verbose update opencode` and check URL). Fallback is to host RPMs as release assets in this repo if upstream deletes old tags.

## Verification steps for next agent

```bash
# After push and Pages enable:
gh workflow run sync.yml --repo odyssey4me/opencode-dnf
sleep 60; gh run list --repo odyssey4me/opencode-dnf --limit 1
curl -s https://odyssey4me.github.io/opencode-dnf/fedora/45/x86_64/repodata/repomd.xml | head -20
# Should contain <location href="https://github.com/anomalyco/opencode/releases/download/v...">
zcat $(curl -s https://odyssey4me.github.io/opencode-dnf/fedora/45/x86_64/repodata/repomd.xml | grep -o 'repodata/[^"]*primary[^"]*') 2>&1 | head
```

## References

- Prior journal thread: `~/src/gitlab.cee.redhat.com/journal` 2026-12-20
- Upstream install script: `https://opencode.ai/v2/install` (just curls binary to ~/.opencode/bin, no repo)
- Upstream releases: `gh api repos/anomalyco/opencode/releases --jq '.[0:3] | .[].tag_name'` → v2.6.6, v2.6.5, v2.6.4
