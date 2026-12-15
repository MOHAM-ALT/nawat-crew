#!/usr/bin/env bash
# Checks the promises of the crew without spending money: hooks, install into an existing project, dispatch with a fake claude.
#   bash scripts/test-crew.sh
set -euo pipefail
cd "$(dirname "$0")/.."; ROOT=$(pwd); tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
unset NAWAT_AGENT
fail() { echo "FAILED: $*"; exit 1; }
guard() { printf '%s' "$1" | node "$2/.claude/hooks/crew.mjs" guard; }
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

# an existing project with its own code, notes and settings
p="$tmp/my shop"; mkdir -p "$p/.claude"; cd "$p"; git init -q -b main
echo 'console.log(1)' > app.js; echo 'My own notes' > CLAUDE.md; echo 'node_modules' > .gitignore
echo '{"permissions":{"deny":["Read(./private/**)"]}}' > .claude/settings.json
git add -A; git commit -qm start; echo 'console.log(2)' > app.js   # unsaved work of the user
bash "$ROOT/scripts/adopt.sh" "$p" > "$tmp/out"
[ "$(git status --porcelain)" = " M app.js" ] || fail "adopt touched the user's work: $(git status --porcelain)"
grep -q 'My own notes' CLAUDE.md && grep -q claude-orch CLAUDE.md || fail "CLAUDE.md not merged"
node -e 'const s=JSON.parse(require("fs").readFileSync(".claude/settings.json"));if(s.agent!=="claude-orch"||!s.permissions.deny.length||!s.hooks.PreToolUse)process.exit(1)' || fail "settings not merged"
grep -q '^Kind: EXISTING' ai-workspace/PROJECT.md || fail "project kind missing"
node scripts/check-workspace.mjs >/dev/null || fail "workspace check"
if bash "$ROOT/scripts/adopt.sh" "$p" >/dev/null 2>&1; then fail "second install was not refused"; fi

git -c core.autocrlf=true worktree add -q --detach "$tmp/crlf" HEAD
if grep -q $'\r' "$tmp/crlf/scripts/dispatch.sh"; then fail "scripts get Windows line ends"; fi

# hooks
echo '{}' | node .claude/hooks/crew.mjs start | grep -q 'SAME turn' || fail "start hook says nothing"
guard '{"tool_input":{"file_path":"app.js"}}' "$p" | grep -q '"deny"' || fail "orchestrator may write product code"
[ -z "$(guard '{"tool_input":{"file_path":"ai-workspace/STATUS.md"}}' "$p")" ] || fail "orchestrator may not write planning files"
[ -z "$(guard '{"agent_id":"x","tool_input":{"file_path":"app.js"}}' "$p")" ] || fail "subagent blocked"
[ -z "$(NAWAT_AGENT=claude-web guard '{"tool_input":{"file_path":"app.js"}}' "$p")" ] || fail "dispatched agent blocked"

# dispatch without GitHub and without claude on PATH: found inside the editor extension
home="$tmp/home"; bin="$home/.vscode/extensions/anthropic.claude-code-9.9.9-x/resources/native-binary"; mkdir -p "$bin"
printf '#!/usr/bin/env bash\necho "{\\"total_cost_usd\\":0.01,\\"result\\":\\"I am $NAWAT_AGENT\\"}"\n' > "$bin/claude"; chmod +x "$bin/claude"
mkdir "$tmp/path"; for t in bash git node sed date cat mkdir ls dirname rm mv basename env; do ln -s "$(command -v $t)" "$tmp/path/$t" 2>/dev/null || true; done
mkdir -p .runs; echo "look only" > .runs/b.md
run() { if [ "$(uname -s)" = Linux ]; then env -u CLAUDE HOME="$home" PATH="$tmp/path" "$@"; else CLAUDE="$bin/claude" "$@"; fi; }
run bash scripts/dispatch.sh claude-qa kickoff-qa .runs/b.md --detach > "$tmp/out" 2>&1 || { cat "$tmp/out"; fail "dispatch"; }
grep -q 'I am claude-qa' "$tmp/out" || { cat "$tmp/out"; fail "agent did not answer"; }
bash scripts/crew.sh | grep -q '| claude-qa | kickoff-qa | finished' || { bash scripts/crew.sh; fail "crew table"; }
git branch card/T-0002-x
run bash scripts/dispatch.sh claude-web build .runs/b.md --base card/T-0002-x --branch task/T-0002-x > "$tmp/out" 2>&1 || { cat "$tmp/out"; fail "dispatch from a branch with a slash"; }
printf 'agent=claude-web\nid=1\nstarted=1\npid=999999\n' > .runs/dead.session
bash scripts/crew.sh | grep -q '| claude-web | dead | broke off' || fail "a dead run is shown as working"
echo "crew ok: install, hooks, dispatch, table"
