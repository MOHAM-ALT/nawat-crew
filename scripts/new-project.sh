#!/usr/bin/env bash
# Create a new project from this template: a private GitHub repository plus a local copy.
#   bash scripts/new-project.sh <name> [--public] [--in <parent folder>]
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
usage() { sed -n '2,3p' "$0"; exit 2; }
[ $# -ge 1 ] || usage
name=$1; shift; visibility=--private parent=$(dirname "$here")
while [ $# -gt 0 ]; do case $1 in --public) visibility=--public; shift;; --in) parent=$2; shift 2;; *) usage;; esac; done
[[ $name =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || { echo "name: letters, digits, dot, dash, underscore"; exit 2; }
[ -d "$parent" ] || { echo "no such folder: $parent"; exit 2; }
[ ! -e "$parent/$name" ] || { echo "$parent/$name already exists"; exit 2; }
login=$(gh api user -q .login); uid=$(gh api user -q .id)
template=$(git -C "$here" remote get-url origin | sed -E 's#^.*github\.com[:/]##; s#\.git$##')
gh repo create "$login/$name" "$visibility" --template "$template"
# GitHub fills a repository from a template a few seconds later
for _ in $(seq 1 20); do
  git ls-remote --exit-code --heads "https://github.com/$login/$name.git" main >/dev/null 2>&1 && break; sleep 2
done
gh repo clone "$login/$name" "$parent/$name" -- -q
cd "$parent/$name"
git rev-parse -q --verify HEAD >/dev/null || { echo "the copy is still empty: wait a minute, then run 'git pull' in $parent/$name"; exit 1; }
git config user.name "$login"
git config user.email "$uid+$login@users.noreply.github.com"   # keeps the private e-mail out of the history
echo "Ready: $parent/$name"
echo "Open it in VS Code, start Claude Code and write:  ابدأ المشروع: <فكرتك>"
