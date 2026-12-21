#!/usr/bin/env python3
"""Fetch upstream releases and download RPMs, emitting tags.txt and upstream-map JSONs.

Usage:
  python3 scripts/fetch-upstream.py --keep 10 --work-dir _work

Creates:
  _work/tags.txt
  _work/upstream-map-x86_64.json
  _work/upstream-map-aarch64.json
  _work/repo/fedora/45/<arch>/opencode-<ver>-1.<arch>.rpm
"""

import argparse
import json
import os
import subprocess
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--keep", type=int, required=True)
parser.add_argument("--work-dir", default="_work")
args = parser.parse_args()

keep = args.keep
work = Path(args.work_dir)
work.mkdir(parents=True, exist_ok=True)

owner = os.environ.get("UPSTREAM_OWNER", "anomalyco")
repo = os.environ.get("UPSTREAM_REPO", "opencode")

# Ensure repo dirs
for arch in ("x86_64", "aarch64"):
    (work / f"repo/fedora/45/{arch}").mkdir(parents=True, exist_ok=True)
(work / "repo/fedora/45").mkdir(parents=True, exist_ok=True)

# Fetch tags for change detection (via gh, respects GH_TOKEN)
tags_out = subprocess.check_output(
    [
        "gh",
        "api",
        f"repos/{owner}/{repo}/releases?per_page={keep}",
        "--jq",
        '.[] | "\\(.tag_name) \\(.published_at)"',
    ],
    text=True,
)
(work / "tags.txt").write_text(tags_out)
print(tags_out, end="")

# Fetch structured releases
out = subprocess.check_output(
    ["gh", "api", f"repos/{owner}/{repo}/releases?per_page={keep}"],
    text=True,
)
releases = json.loads(out)

upstream_map_x86 = {}
upstream_map_aarch = {}

for rel in releases:
    tag = rel["tag_name"]
    ver = tag.lstrip("v")
    for asset in rel.get("assets", []):
        name = asset["name"]
        url = asset["browser_download_url"]
        if name == "opencode-desktop-linux-x86_64.rpm":
            local = f"opencode-{ver}-1.x86_64.rpm"
            dest = work / f"repo/fedora/45/x86_64/{local}"
            if not dest.exists():
                print(f"downloading {tag} x86_64 -> {local}")
                subprocess.check_call(["curl", "-L", "-o", str(dest), url])
            upstream_map_x86[local] = url
        elif name == "opencode-desktop-linux-aarch64.rpm":
            local = f"opencode-{ver}-1.aarch64.rpm"
            dest = work / f"repo/fedora/45/aarch64/{local}"
            if not dest.exists():
                print(f"downloading {tag} aarch64 -> {local}")
                subprocess.check_call(["curl", "-L", "-o", str(dest), url])
            upstream_map_aarch[local] = url

(work / "upstream-map-x86_64.json").write_text(json.dumps(upstream_map_x86, indent=2))
(work / "upstream-map-aarch64.json").write_text(
    json.dumps(upstream_map_aarch, indent=2)
)
print(f"x86_64: {len(upstream_map_x86)} packages")
print(f"aarch64: {len(upstream_map_aarch)} packages")
