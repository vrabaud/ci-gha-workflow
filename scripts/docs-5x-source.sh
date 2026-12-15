#!/usr/bin/env bash
set -euo pipefail

checkout() {
  local repo=$1 revision=$2 fork_revision=$3
  local -a fetch_args=()
  if [[ "$COMPONENT" == sphinx ]]; then
    # Treeless partial clone gives `git-restore-mtime` full commit/tree
    # history without downloading historical file blobs.
    fetch_args=(--no-tags --filter=blob:none)
  elif [[ -z "$fork_revision" ]]; then
    fetch_args=(--depth=1)
  fi
  mkdir -p "$HOME/$repo"
  (
    cd "$HOME/$repo"
    git init -q
    # Named remote is required for promisor lazy blob fetches under --filter=blob:none.
    git remote add origin "https://github.com/opencv/$repo"
    git fetch "${fetch_args[@]}" origin "$revision"
    git checkout --detach FETCH_HEAD
    if [[ -n "$fork_revision" ]]; then
      git fetch --no-tags "https://github.com/$PR_OWNER/$repo" "$fork_revision"
      git -c user.name=opencv.ci -c user.email=opencv.ci merge --no-edit FETCH_HEAD
    fi
  )
}

checkout opencv "$OPENCV_REV" ""
if [[ "$COMPONENT" != js ]]; then
  checkout opencv_contrib "$CONTRIB_BASE" "$CONTRIB_FORK"
fi
