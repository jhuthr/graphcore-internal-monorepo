#!/usr/bin/env bash
# Clone missing repos from repos.txt and fetch the ones already present.
set -euo pipefail

ORG=graphcore-org
cd "$(dirname "$0")"

for repo in $(grep -v '^\s*#' repos.txt); do
  if [ -d "$repo/.git" ]; then
    echo "fetch  $repo"
    git -C "$repo" fetch --prune --quiet
  else
    echo "clone  $repo"
    gh repo clone "$ORG/$repo" "$repo" -- --quiet
  fi
done
