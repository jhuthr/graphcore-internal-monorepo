#!/usr/bin/env bash
# Clone missing repos from repos.txt; fetch existing ones and fast-forward them when safe.
set -euo pipefail

ORG=graphcore-org
cd "$(dirname "$0")"

update() {
  local repo=$1 branch upstream dirty behind ahead
  git -C "$repo" fetch --prune --quiet

  branch=$(git -C "$repo" branch --show-current)
  [ -n "$branch" ] || { echo "skip   $repo: detached HEAD"; return; }
  upstream=$(git -C "$repo" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null) \
    || { echo "skip   $repo: $branch has no upstream"; return; }

  read -r behind ahead < <(git -C "$repo" rev-list --left-right --count "$upstream...HEAD")
  if [ "$behind" -eq 0 ]; then
    echo "ok     $repo: $branch up to date, $ahead to push"
    return
  fi
  [ "$ahead" -eq 0 ] || { echo "skip   $repo: $branch diverged from $upstream (-$behind +$ahead)"; return; }

  dirty=$(git -C "$repo" status --porcelain --untracked-files=no | wc -l | tr -d ' ')
  [ "$dirty" -eq 0 ] || { echo "skip   $repo: $behind incoming, $dirty uncommitted files"; return; }

  if git -C "$repo" merge --ff-only --quiet "$upstream" 2>/dev/null; then
    echo "pull   $repo: $branch +$behind commits"
  else
    echo "skip   $repo: fast-forward of $branch failed (untracked files in the way?)"
  fi
}

for entry in $(grep -v '^\s*#' repos.txt); do
  case $entry in */*) slug=$entry ;; *) slug=$ORG/$entry ;; esac
  repo=${entry##*/}
  if [ -d "$repo/.git" ]; then
    update "$repo"
  else
    echo "clone  $repo"
    gh repo clone "$slug" "$repo" -- --quiet
  fi
done
