#!/usr/bin/env bash
# One line per repo: branch, ahead/behind upstream, dirty file count.
set -euo pipefail

cd "$(dirname "$0")"

for entry in $(grep -v '^\s*#' repos.txt); do
  repo=${entry##*/}
  if [ ! -d "$repo/.git" ]; then
    printf '%-20s missing (run ./bootstrap.sh)\n' "$repo"
    continue
  fi
  branch=$(git -C "$repo" branch --show-current)
  dirty=$(git -C "$repo" status --porcelain | wc -l | tr -d ' ')
  track=$(git -C "$repo" rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null \
    | awk '{print "-" $1 " +" $2}' || true)
  printf '%-20s %-32s %-10s %s dirty\n' "$repo" "$branch" "${track:-no-upstream}" "$dirty"
done
