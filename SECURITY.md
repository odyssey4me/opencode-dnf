# Security Policy

## Supported Versions

Only `main` via `https://odyssey4.me/opencode-dnf/` is supported. Pin to a tag if you need reproducibility.

## Reporting

Use GitHub's **Private vulnerability reporting** (Security → Report a vulnerability) for any issue with `repodata` generation or signing. Do not open a public issue for sensitive reports.

## Signing

This repo leverages upstream RPMs directly from `anomalyco/opencode` Releases — they are published unsigned (no `RPM-GPG-KEY`, only `SHA256SUMS`). We do not re-sign them, so the repo has no GPG check (`gpgcheck=0`, `repo_gpgcheck=0`) by design.

## Hardening

- Branch protection on `main` (linear history, `lint-and-test` strict), Dependabot weekly (`github-actions` minor/patch grouped), secret scanning + push protection enabled.
- Workflows use least privilege (`contents: read`, `pages: write`, `id-token: write`).
