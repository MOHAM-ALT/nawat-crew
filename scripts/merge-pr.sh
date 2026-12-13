#!/usr/bin/env bash
# Merge a reviewed PR into main. Only the reviewer runs this, never the author.
#   bash scripts/merge-pr.sh <PR number>
# Merges locally, because GitHub's own merge button writes the account's private e-mail into the history.
set -euo pipefail
[[ ${1:-} =~ ^[0-9]+$ ]] || { sed -n '2,4p' "$0"; exit 2; }
fields() { gh pr view "$1" --json state,isDraft,baseRefName,headRefOid,title -q '[.state,.isDraft,.baseRefName,.headRefOid,.title]|@tsv'; }
IFS=$'\t' read -r state draft base head title <<< "$(fields "$1")"
[ "$state" = OPEN ] || { echo "PR $1 is $state"; exit 1; }
[ "$draft" = false ] || { echo "PR $1 is a draft"; exit 1; }
[ "$base" = main ] || { echo "PR $1 goes into $base, not main"; exit 1; }
gate=$(gh pr checks "$1" --json name,state -q '.[]|select(.name=="ci-gate")|.state' | head -1) || true
[ "$gate" = SUCCESS ] || { echo "ci-gate is ${gate:-missing}, not green"; exit 1; }
login=$(gh api user -q .login) uid=$(gh api user -q .id)
git fetch -q origin main "$head"
tmp=$(mktemp -d); trap 'git worktree remove --force "$tmp/m" 2>/dev/null || true; rm -rf "$tmp"' EXIT
git worktree add -q --detach "$tmp/m" origin/main
git -C "$tmp/m" -c user.name="$login" -c user.email="$uid+$login@users.noreply.github.com" \
  merge --no-ff -q "$head" -m "Merge PR #$1: $title" || { echo "conflicts: merge main into the PR branch, wait for CI again"; exit 1; }
# refused by GitHub if main moved in the meantime: then simply run this again
git -C "$tmp/m" push -q origin HEAD:main
sleep 4; gh pr view "$1" --json state -q '"PR '"$1"' \(.state)"'; git -C "$tmp/m" rev-parse --short HEAD
