#!/usr/bin/env bash
# sweep-push.sh: report local repositories that hold real unpushed work.
# It never creates commits and never pushes empty changes.
# Usage: sweep-push.sh [workspace_root]
set -u
ROOT="${1:-$HOME/workspace}"
find "$ROOT" -maxdepth 4 -name .git -type d 2>/dev/null | while read -r g; do
  repo="$(dirname "$g")"
  cd "$repo" 2>/dev/null || continue
  upstream="$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || echo none)"
  dirty="$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
  if [ "$upstream" != "none" ]; then
    ahead="$(git log '@{u}..HEAD' --oneline 2>/dev/null | wc -l | tr -d ' ')"
  else
    ahead="no-upstream"
  fi
  if [ "$dirty" != "0" ] || { [ "$ahead" != "0" ] && [ "$ahead" != "no-upstream" ]; }; then
    echo "$repo dirty:$dirty ahead:$ahead"
  fi
done
echo "sweep done"
