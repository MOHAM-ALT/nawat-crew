#!/usr/bin/env bash
# Put the crew into a project that already exists. Adds files, changes none of the project's code, pushes nothing.
#   bash scripts/adopt.sh <project folder>
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
[ $# -eq 1 ] && [ -d "$1" ] || { sed -n '2,3p' "$0"; exit 2; }
cd "$1"
to=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "$1 is not a git repository yet. Run there: git init, git add -A, git commit. Then repeat."; exit 2; }
cd "$to"
[ "$(pwd -P)" != "$(cd "$here" && pwd -P)" ] || { echo "this is the template itself"; exit 2; }
git rev-parse -q --verify HEAD >/dev/null || { echo "the repository has no commit yet: commit your files first, then repeat"; exit 2; }
git diff --cached --quiet || { echo "there are staged changes: commit or unstage them first, then repeat"; exit 2; }
[ ! -e ai-workspace ] || { echo "ai-workspace/ exists here already: the crew is installed"; exit 2; }

files=(scripts/{_run,config,crew,dispatch,find-claude,merge-pr,resume,wait-ci}.sh scripts/check-workspace.mjs .claude/hooks/crew.mjs)
for a in "$here"/.claude/agents/*.md; do files+=(".claude/agents/$(basename "$a")"); done
for f in "${files[@]}"; do [ ! -e "$f" ] || { echo "$f exists already and would be overwritten: rename yours first. Nothing was changed."; exit 2; }; done

mkdir -p scripts .claude/agents .claude/hooks
git -C "$here" archive HEAD ai-workspace "${files[@]}" | tar -x
sed -i.bak 's/^Status: TEMPLATE$/Status: TEMPLATE\nKind: EXISTING/' ai-workspace/PROJECT.md && rm -f ai-workspace/PROJECT.md.bak

# files the project may have already: add to them, never replace them
node - "$here" <<'JS'
const fs = require('fs'), here = process.argv[2];
const read = (p) => (fs.existsSync(p) ? fs.readFileSync(p, 'utf8') : '');
for (const f of ['CLAUDE.md', 'AGENTS.md']) {
  const own = read(f), crew = read(`${here}/${f}`).trimEnd();
  fs.writeFileSync(f, own ? `${crew}\n\n---\n\n# Project notes (from before the crew)\n\n${own}` : `${crew}\n`);
}
const ignore = read('.gitignore'), add = ['.runs/', '.worktrees/'].filter((l) => !ignore.split(/\r?\n/).includes(l));
if (add.length) fs.writeFileSync('.gitignore', `${ignore}${ignore && !ignore.endsWith('\n') ? '\n' : ''}${add.join('\n')}\n`);
// bash cannot run scripts with Windows line ends
const attr = read('.gitattributes');
if (!attr.includes('scripts/*.sh text eol=lf'))
  fs.writeFileSync('.gitattributes', `${attr}${attr && !attr.endsWith('\n') ? '\n' : ''}scripts/*.sh text eol=lf\n.claude/hooks/*.mjs text eol=lf\n`);
const p = '.claude/settings.json', own = JSON.parse(read(p) || '{}'), crew = JSON.parse(read(`${here}/${p}`));
const out = { ...crew, ...own, agent: crew.agent, hooks: { ...(own.hooks ?? {}) } };
for (const [event, list] of Object.entries(crew.hooks)) out.hooks[event] = [...(out.hooks[event] ?? []), ...list];
fs.writeFileSync(p, `${JSON.stringify(out, null, 2)}\n`);
JS
git remote get-url template >/dev/null 2>&1 || git remote add template "$(git -C "$here" remote get-url origin)"
git add -f .gitattributes 2>/dev/null; git -c core.safecrlf=false add -f ai-workspace .claude/settings.json CLAUDE.md AGENTS.md .gitignore "${files[@]}"
git -c core.safecrlf=false commit -q -m "Add the nawat crew: orchestrator, agents, planning files" -- .gitattributes ai-workspace .claude/settings.json CLAUDE.md AGENTS.md .gitignore "${files[@]}"
echo "Ready: the crew is in $to (one local commit $(git rev-parse --short HEAD), not pushed)."
echo "Open a NEW Claude Code chat in this folder and write:  ابدأ"
