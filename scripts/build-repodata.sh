#!/usr/bin/env bash
set -euo pipefail
# Build repodata for one arch: createrepo + rewrite to upstream URLs, copy to _site
# Usage: scripts/build-repodata.sh x86_64   or   scripts/build-repodata.sh aarch64
arch="${1:?arch required (x86_64 or aarch64)}"
work_dir="${2:-_work}"
site_dir="${3:-_site}"

repo_dir="${work_dir}/repo/fedora/45/${arch}"
site_arch_dir="${site_dir}/fedora/45/${arch}"

if [ -z "$(ls -A "$repo_dir" 2>/dev/null)" ]; then
  echo "No RPMs for $arch, skipping"
  exit 0
fi

ls -lh "$repo_dir"
createrepo_c "$repo_dir"
python3 scripts/rewrite-repodata.py --repo-dir "$repo_dir" --upstream-map "${work_dir}/upstream-map-${arch}.json"

mkdir -p "$site_arch_dir"
cp -a "${repo_dir}/repodata" "$site_arch_dir/"
echo "${arch} repodata:"
ls -lh "${site_arch_dir}/repodata/"
