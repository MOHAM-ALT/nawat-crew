#!/usr/bin/env bash
# Continue an agent run that broke off (network, limit, restart). For a new task start a new run instead: it is cheaper.
#   bash scripts/resume.sh <run-name> <note-file>
set -euo pipefail
caller=$(pwd); cd "$(dirname "$0")/.."; ROOT=$(pwd); RUNS="$ROOT/.runs"
source scripts/config.sh; source scripts/_run.sh; source scripts/find-claude.sh
[ $# -eq 2 ] || { sed -n '2,3p' scripts/resume.sh; exit 2; }
name=$1 note=$2
case $note in /*|[A-Za-z]:*) ;; *) note="$caller/$note";; esac # relative to where it was called from
[ -f "$RUNS/$name.session" ] && [ -d "$ROOT/.worktrees/$name" ] || { echo "no run called $name"; exit 2; }
[ -f "$note" ] || { echo "note not found: $note"; exit 2; }
agent=$(sed -n 's/^agent=//p' "$RUNS/$name.session"); id=$(sed -n 's/^id=//p' "$RUNS/$name.session")
run_agent "$ROOT/.worktrees/$name" "$name" "$agent" "$note" --resume "$id"
