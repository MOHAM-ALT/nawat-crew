#!/usr/bin/env bash
# Start one agent on one card in a fresh session, its own folder and branch. Run it as a background task.
#   bash scripts/dispatch.sh <agent> <run-name> <brief-file> [--base <ref>] [--branch <name> | --detach]
# Build:   dispatch.sh claude-backend backend-T-0012-orders brief.md --branch task/T-0012-orders
# Review:  dispatch.sh claude-qa qa-PR7 brief.md --base <head sha> --detach
set -euo pipefail
usage() { sed -n '2,6p' "$ROOT/scripts/dispatch.sh"; exit 2; }
caller=$(pwd); cd "$(dirname "$0")/.."; ROOT=$(pwd); RUNS="$ROOT/.runs"; mkdir -p "$RUNS" "$ROOT/.worktrees"
source scripts/config.sh; source scripts/_run.sh; source scripts/find-claude.sh
[ $# -ge 3 ] || usage
agent=$1 name=$2 brief=$3; shift 3
case $brief in /*|[A-Za-z]:*) ;; *) brief="$caller/$brief";; esac # relative to where it was called from
base="" branch="" detach=0
while [ $# -gt 0 ]; do case $1 in
  --base) base=$2; shift 2;; --branch) branch=$2; shift 2;; --detach) detach=1; shift;; *) usage;; esac; done
[[ $name =~ ^[A-Za-z0-9._-]+$ ]] || { echo "run name: letters, digits, dot, dash only"; exit 2; }
[ -f ".claude/agents/$agent.md" ] || { echo "unknown agent $agent"; exit 2; }
[ -f "$brief" ] || { echo "brief not found: $brief"; exit 2; }
[ "$detach" = 1 ] || [ -n "$branch" ] || { echo "give --branch <name> or --detach"; exit 2; }
folder="$ROOT/.worktrees/$name"
[ ! -e "$folder" ] || { echo "$folder exists: use resume.sh or another run name"; exit 2; }
git rev-parse -q --verify HEAD >/dev/null || { echo "no commit yet: git init, git add -A, git commit first"; exit 2; }
git remote get-url origin >/dev/null 2>&1 && git fetch -q origin || echo "no GitHub copy reachable: working from the local state"
# not "git cat-file <ref>:<path>": Git Bash on Windows rewrites that when the ref has a slash
has_crew() { [ -n "$(git ls-tree --name-only "$1" -- ".claude/agents/$agent.md" 2>/dev/null)" ]; }
if [ -z "$base" ]; then base=HEAD; for b in origin/main origin/master; do git rev-parse -q --verify "$b" >/dev/null && { base=$b; break; }; done
  # crew files not pushed yet (right after scripts/adopt.sh): start from the local commit
  has_crew "$base" || base=HEAD
fi
# the agent needs its own definition and the planning files in its folder
has_crew "$base" || { echo "$base has no crew files yet: commit them, or pass --base with the branch that has them"; exit 2; }
if [ "$detach" = 1 ]; then git worktree add -q --detach "$folder" "$base"; else git worktree add -q -b "$branch" "$folder" "$base"; fi
id=$(node -p 'crypto.randomUUID()')
printf 'agent=%s\nid=%s\nstarted=%s\n' "$agent" "$id" "$(date +%s)" > "$RUNS/$name.session"
{
  echo "You are $agent in a FRESH session, dispatched by claude-orch. Your folder is a clean worktree: work only here."
  echo "Short session start: ai-workspace/START_HERE.md, PROJECT.md, CONSTRAINTS.md, PROTOCOL.md, your notebook, your card."
  echo "Do not edit BOARD.md or STATUS.md. Wait for CI only with: bash scripts/wait-ci.sh <PR number>."
  echo
  cat "$brief"
} > "$RUNS/$name.prompt.md"
run_agent "$folder" "$name" "$agent" "$RUNS/$name.prompt.md" --session-id "$id"
