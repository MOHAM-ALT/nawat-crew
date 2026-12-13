# Settings for dispatch.sh and resume.sh. The kickoff adjusts them to the project.

# Most an agent run may spend, in US dollars. Raise it for one run: MAX_USD=60 bash scripts/dispatch.sh …
MAX_USD="${MAX_USD:-40}"

# What agents may do without asking. Add the build tools of this project, e.g. "Bash(cargo:*)" "Bash(docker:*)".
# Keep it narrow: no unrestricted shell, no deployment, no payment tools.
ALLOWED_TOOLS=(
  "Read" "Edit" "Write" "Glob" "Grep" "WebSearch" "WebFetch"
  "Bash(git:*)" "Bash(gh pr:*)" "Bash(gh run:*)"
  "Bash(node:*)" "Bash(npm:*)" "Bash(npx:*)"
  "Bash(ls:*)" "Bash(cat:*)" "Bash(mkdir:*)" "Bash(mv:*)" "Bash(cp:*)" "Bash(pwd)"
  "Bash(head:*)" "Bash(tail:*)" "Bash(wc:*)" "Bash(grep:*)"
  "Bash(bash scripts/merge-pr.sh:*)" "Bash(bash scripts/wait-ci.sh:*)" "Bash(node scripts/check-workspace.mjs:*)"
)

# Agents do not get the connected services (mail, calendar, drive, browser …) of the person who runs them: safer and much cheaper.
# A project that needs one: list it in a JSON file and use MCP_FLAGS=(--strict-mcp-config --mcp-config that-file.json)
MCP_FLAGS=(--strict-mcp-config)
