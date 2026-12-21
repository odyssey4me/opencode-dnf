# opencode-dnf

[![CI](https://github.com/odyssey4me/opencode-dnf/actions/workflows/ci.yml/badge.svg)](https://github.com/odyssey4me/opencode-dnf/actions/workflows/ci.yml)
[![Sync repo](https://github.com/odyssey4me/opencode-dnf/actions/workflows/sync.yml/badge.svg)](https://github.com/odyssey4me/opencode-dnf/actions/workflows/sync.yml)
[![Pages](https://img.shields.io/badge/Pages-odyssey4.me-blue)](https://odyssey4.me/opencode-dnf/)

DNF repo for OpenCode Desktop on Fedora. Upstream publishes RPMs on GitHub Releases but no `repodata`, so `dnf` can't use it directly. This repo fetches the last 10 releases, builds `repodata` with `createrepo_c`, rewrites `<location href>` to absolute upstream URLs, and deploys only `repodata` to Pages — no RPMs in git, no rebuilds.

Install:

```bash
sudo curl -o /etc/yum.repos.d/opencode.repo https://odyssey4.me/opencode-dnf/opencode.repo
sudo dnf update opencode
```

Disable the built-in updater so it doesn't fight DNF — for example, in `~/.opencode/opencode.json`:

```json
{ "update": "disable" }
```

Verify: `dnf repolist | grep opencode` and `dnf list opencode --showduplicates`.

## Local dev

Assumes Fedora with podman (CI uses `registry.fedoraproject.org/fedora:45`).

```bash
git clone https://github.com/odyssey4me/opencode-dnf && cd opencode-dnf
make lint          # py_compile + actionlint
make build         # KEEP_VERSIONS=1 (quick) or KEEP_VERSIONS=10 for full
make test          # build + dnf makecache/list (native dnf or podman)
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for workflow.

## Config

`KEEP_VERSIONS` in `.github/workflows/sync.yml` (default 10, keeps `dnf downgrade` working).
