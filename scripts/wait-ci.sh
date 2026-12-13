#!/usr/bin/env bash
# Wait for the ci-gate check of a PR, never longer than the limit.
#   bash scripts/wait-ci.sh <PR number> [minutes, default 40]     exit: 0 green · 1 red · 3 time is up
set -uo pipefail
[[ ${1:-} =~ ^[0-9]+$ ]] || { sed -n '2,3p' "$0"; exit 2; }
gh pr view "$1" --json number >/dev/null || { echo "no PR $1 here"; exit 2; }
end=$(( $(date +%s) + ${2:-40} * 60 ))
while :; do
  state=$(gh pr checks "$1" --json name,state -q '.[] | select(.name=="ci-gate") | .state' 2>/dev/null | head -1)
  case "$state" in
    SUCCESS) echo "ci-gate green"; exit 0;;
    FAILURE|ERROR|CANCELLED|TIMED_OUT) echo "ci-gate $state"; exit 1;;
  esac
  [ "$(date +%s)" -lt "$end" ] || { echo "time is up, ci-gate: ${state:-not started}"; exit 3; }
  sleep 30
done
