#!/usr/bin/env bash
# Update this workspace, clone missing repos, and fast-forward each repo's default and current branches when safe.
# Never merges, rebases, stashes, switches branches, or deletes anything.
set -euo pipefail

ORG=graphcore-org
cd "$(dirname "$0")"

# All GitHub access goes through gh; no tokens or credentials live in this repo.
command -v gh >/dev/null 2>&1 \
  || { echo "error: GitHub CLI (gh) not found. Install it from https://cli.github.com/ and run 'gh auth login'." >&2; exit 2; }
gh auth status --hostname github.com >/dev/null 2>&1 \
  || { echo "error: gh is not logged in to github.com. Run 'gh auth login' (or set GH_TOKEN), then rerun ./sync.sh." >&2; exit 2; }

# Fetch over https using gh as the credential helper, scoped to this command only
# (no global git config changes, so it works on a fresh machine after 'gh auth login').
gh_git() {
  git -c credential.helper= -c 'credential.https://github.com.helper=!gh auth git-credential' "$@"
}

# Fast-forward a branch that is not checked out to its upstream, without touching the working tree.
advance() {
  local dir=$1 label=$2 branch=$3 upstream behind ahead
  upstream=$(git -C "$dir" rev-parse --abbrev-ref "$branch@{upstream}" 2>/dev/null) || return 0
  read -r behind ahead < <(git -C "$dir" rev-list --left-right --count "$upstream...$branch")
  [ "$behind" -gt 0 ] || return 0
  [ "$ahead" -eq 0 ] || { echo "skip   $label: $branch diverged from $upstream (-$behind +$ahead)"; return; }
  # A local fetch refuses non-fast-forwards and branches checked out in any worktree.
  if git -C "$dir" fetch --quiet . "refs/remotes/$upstream:refs/heads/$branch" 2>/dev/null; then
    echo "pull   $label: $branch +$behind commits"
  else
    echo "skip   $label: fast-forward of $branch failed"
  fi
}

# Fast-forward the checked-out branch when it is clean and has no unpushed commits.
advance_current() {
  local dir=$1 label=$2 branch=$3 upstream behind ahead dirty
  upstream=$(git -C "$dir" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null) \
    || { echo "skip   $label: $branch has no upstream"; return; }

  read -r behind ahead < <(git -C "$dir" rev-list --left-right --count "$upstream...HEAD")
  if [ "$behind" -eq 0 ]; then
    echo "ok     $label: $branch up to date, $ahead to push"
    return
  fi
  [ "$ahead" -eq 0 ] || { echo "skip   $label: $branch diverged from $upstream (-$behind +$ahead)"; return; }

  dirty=$(git -C "$dir" status --porcelain --untracked-files=no | wc -l | tr -d ' ')
  [ "$dirty" -eq 0 ] || { echo "skip   $label: $behind incoming, $dirty uncommitted files"; return; }

  if git -C "$dir" merge --ff-only --quiet "$upstream" 2>/dev/null; then
    echo "pull   $label: $branch +$behind commits"
  else
    echo "skip   $label: fast-forward of $branch failed (untracked files in the way?)"
  fi
}

sync_repo() {
  local dir=$1 label=$2 current ref default b track
  gh_git -C "$dir" fetch --prune --quiet origin || { echo "fail   $label: fetch failed"; return 1; }

  ref=$(git -C "$dir" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || true)
  if [ -z "$ref" ]; then
    git -C "$dir" remote set-head origin --auto >/dev/null 2>&1 || true
    ref=$(git -C "$dir" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || true)
  fi
  default=${ref#origin/}
  current=$(git -C "$dir" branch --show-current)

  if [ -n "$default" ] && [ "$default" != "$current" ] \
    && git -C "$dir" show-ref --verify --quiet "refs/heads/$default"; then
    advance "$dir" "$label" "$default"
  fi

  while read -r b track; do
    [ "$track" = "[gone]" ] || continue
    if [ "$b" = "$current" ]; then
      echo "gone   $label: on $b, upstream deleted (merged?); git switch ${default:-main}"
    else
      echo "gone   $label: $b upstream deleted (merged?)"
    fi
  done < <(git -C "$dir" for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads)

  if [ -z "$current" ]; then
    echo "skip   $label: detached HEAD"
  elif [ "$(git -C "$dir" for-each-ref --format='%(upstream:track)' "refs/heads/$current")" != "[gone]" ]; then
    advance_current "$dir" "$label" "$current"
  fi
}

# Update the workspace first, then rerun so a changed repos.txt or sync.sh takes effect.
if [ -z "${SYNC_REEXEC:-}" ]; then
  head=$(git rev-parse HEAD)
  sync_repo . workspace || true
  if [ "$(git rev-parse HEAD)" != "$head" ]; then
    export SYNC_REEXEC=1
    exec ./sync.sh "$@"
  fi
fi

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

pids=() i=0
for entry in $(grep -v '^\s*#' repos.txt); do
  case $entry in */*) slug=$entry ;; *) slug=$ORG/$entry ;; esac
  repo=${entry##*/}
  if [ -d "$repo/.git" ]; then
    sync_repo "$repo" "$repo" >"$out/$i" 2>&1 &
  elif ! err=$(gh repo view "$slug" --json name 2>&1 >/dev/null) && [[ $err == *"Could not resolve"* ]]; then
    # gh reports repos it cannot see (private without access, or nonexistent) this way.
    echo "skip   $repo: no access to $slug" >"$out/$i" &
  else
    { gh repo clone "$slug" "$repo" -- --quiet && echo "clone  $repo" || { echo "fail   $repo: clone of $slug failed"; false; }; } >"$out/$i" 2>&1 &
  fi
  pids+=($!)
  i=$((i + 1))
done

status=0 i=0
for pid in "${pids[@]}"; do
  wait "$pid" || status=1
  cat "$out/$i"
  i=$((i + 1))
done
exit $status
