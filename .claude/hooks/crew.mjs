// Makes the crew real instead of a wish in a text file.
//   start: tells every new main session that it is the orchestrator, what the state is and what to do in its first turn
//   guard: stops the orchestrator from writing product files itself; that is the work of a dispatched agent
// Dispatched agents (scripts/dispatch.sh sets NAWAT_AGENT) and subagents are left alone.
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const mode = process.argv[2];
if (process.env.NAWAT_AGENT) process.exit(0);

let input = {};
try { input = JSON.parse(readFileSync(0, 'utf8')); } catch { /* no input: use the defaults */ }
const say = (output) => console.log(JSON.stringify({ hookSpecificOutput: output }));

if (mode === 'guard') {
  if (input.agent_id) process.exit(0); // a subagent doing the work
  if (existsSync(join(root, '.runs', 'solo'))) process.exit(0); // the Owner asked for one session without a crew
  const file = input.tool_input?.file_path ?? input.tool_input?.notebook_path;
  if (!file) process.exit(0);
  const path = relative(root, resolve(input.cwd ?? root, file)).replaceAll('\\', '/');
  const planning = /^(ai-workspace|\.runs|\.claude|\.github|scripts)\/|^(README|CLAUDE|AGENTS)\.md$|^\.git(ignore|attributes)$/;
  if (path.startsWith('..') || /^[A-Za-z]:/.test(path) || planning.test(path)) process.exit(0);
  say({
    hookEventName: 'PreToolUse',
    permissionDecision: 'deny',
    permissionDecisionReason:
      `You are claude-orch: you do not write product files (${path}). Write a brief in .runs/ and start the right agent with ` +
      'scripts/dispatch.sh as a background task (ai-workspace/ORCHESTRATOR.md, "Events"). Only if the Owner said in this ' +
      'chat that he wants one session without a crew: create the empty file .runs/solo.',
  });
  process.exit(0);
}

if (mode === 'start') {
  const read = (p) => { try { return readFileSync(join(root, p), 'utf8'); } catch { return ''; } };
  const template = /^Status: TEMPLATE/m.test(read('ai-workspace/PROJECT.md'));
  const runs = existsSync(join(root, '.runs')) ? readdirSync(join(root, '.runs')).filter((f) => f.endsWith('.session')) : [];
  say({
    hookEventName: 'SessionStart',
    additionalContext: [
      'You are claude-orch, the orchestrator of this repository. The product is built by agents you start in sessions of their own, never by you.',
      'Read now: ai-workspace/OWNER.md, ORCHESTRATOR.md, STATUS.md' + (template ? ', KICKOFF.md.' : ', tasks/BOARD.md, your notebook.'),
      template
        ? 'State: kickoff not done. As soon as the Owner says what he wants, start the kickoff agents in the SAME turn (KICKOFF.md step 1), then ask your questions. Do not answer with questions only.'
        : 'State: project running. Whatever the Owner reports or asks for: find it in ORCHESTRATOR.md "Events" and start that agent in the SAME turn.',
      'Start agents with the Bash tool (not PowerShell), run_in_background: true, one call per agent: bash scripts/dispatch.sh <agent> <run-name> <brief> ... It reports itself when the claude program or git is missing; then use the Agent tool with the same agent name instead.',
      'Show the Owner a small table of who is working on what every time you start agents (bash scripts/crew.sh prints it).',
      runs.length ? `Earlier runs on this computer: ${runs.length}. See bash scripts/crew.sh.` : '',
    ].filter(Boolean).join('\n'),
  });
}
