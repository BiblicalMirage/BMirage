#!/usr/bin/env bash
# Updates the download log on the `stats` branch (see tools/download_stats.py).
# Needs GH_TOKEN with contents: write and GITHUB_REPOSITORY; run from the repo root.
set -euo pipefail
REPO="${GITHUB_REPOSITORY:?}"
TOOLS="$(cd "$(dirname "$0")" && pwd)"
W="$(mktemp -d)"
gh api "repos/$REPO/releases?per_page=100" > "$W/releases.json"
URL="https://x-access-token:${GH_TOKEN}@github.com/$REPO.git"
for try in 1 2 3; do
  rm -rf "$W/stats"
  if git ls-remote --exit-code --heads "$URL" stats >/dev/null 2>&1; then
    git clone -q --depth 1 -b stats "$URL" "$W/stats"
  else
    mkdir -p "$W/stats" && git -C "$W/stats" init -q -b stats && git -C "$W/stats" remote add origin "$URL"
  fi
  python3 "$TOOLS/download_stats.py" "$W/releases.json" "$W/stats"
  cd "$W/stats"
  git add -A
  if git diff --cached --quiet; then echo "Download log already up to date"; exit 0; fi
  git -c user.name=ci -c user.email=ci@users.noreply.github.com commit -qm "Download counts $(date -u +%F)"
  if git push -q origin stats; then exit 0; fi
  cd - >/dev/null; sleep 5   # someone else pushed first: start again from their version
done
exit 1
