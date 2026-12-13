#!/usr/bin/env node
// Keeps the planning files honest: node scripts/check-workspace.mjs [folder]
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

const root = process.argv[2] ?? '.';
const ws = join(root, 'ai-workspace');
const errors = [];
const read = (...p) => readFileSync(join(...p), 'utf8').replace(/\r\n/g, '\n');

for (const f of ['START_HERE', 'PROJECT', 'KICKOFF', 'CONSTRAINTS', 'PROTOCOL', 'QUALITY', 'STATUS', 'ORCHESTRATOR', 'OWNER', 'LESSONS'])
  if (!existsSync(join(ws, `${f}.md`))) errors.push(`missing ai-workspace/${f}.md`);

// cards: one file per ID, status matches the folder, required parts present
const folders = { backlog: 'BACKLOG', active: 'ACTIVE', blocked: 'BLOCKED', review: 'REVIEW', done: 'DONE' };
const cards = new Map();
for (const [folder, status] of Object.entries(folders)) {
  const dir = join(ws, 'tasks', folder);
  for (const file of existsSync(dir) ? readdirSync(dir) : []) {
    if (file === '.gitkeep') continue;
    const id = file.match(/^(T-\d{4}[a-z]?)_[a-z0-9-]+\.md$/)?.[1];
    if (!id) { errors.push(`tasks/${folder}/${file}: name must be T-0001_slug.md`); continue; }
    if (cards.has(id)) errors.push(`${id} exists twice: ${cards.get(id)} and ${folder}`);
    cards.set(id, folder);
    const text = read(dir, file);
    const s = text.match(/^\| *Status *\| *([A-Z]+)/m)?.[1];
    if (s !== status) errors.push(`${id}: status ${s ?? 'missing'}, but it lies in ${folder}/`);
    for (const part of ['## Goal', '## Files / areas locked', '## Acceptance criteria'])
      if (!text.includes(part)) errors.push(`${id}: "${part}" is missing`);
  }
}
// board: known cards only. A card may run ahead of the board, the board is synced in batches.
for (const [, id] of read(ws, 'tasks', 'BOARD.md').matchAll(/^\| *(T-\d{4}[a-z]?) *\|/gm))
  if (!cards.has(id)) errors.push(`BOARD.md lists ${id}, but there is no card`);

// every agent in the roster has a definition and the other way round
const agents = new Set(readdirSync(join(root, '.claude', 'agents')).filter((f) => f.endsWith('.md')).map((f) => f.slice(0, -3)));
const roster = new Set([...read(ws, 'team', 'ROSTER.md').matchAll(/^\| *(claude-[a-z0-9-]+) *\|/gm)].map((m) => m[1]));
for (const a of agents) if (!roster.has(a)) errors.push(`agent ${a} is not in team/ROSTER.md`);
for (const a of roster) if (!agents.has(a)) errors.push(`${a} is in the roster, but .claude/agents/${a}.md is missing`);

// once the project runs, the kickoff must be filled in
if (/^Status: ACTIVE/m.test(read(ws, 'PROJECT.md')) && read(ws, 'PROJECT.md').includes('_to fill'))
  errors.push('PROJECT.md is ACTIVE but still has "_to fill" parts');

if (errors.length) { console.error(errors.map((e) => `✗ ${e}`).join('\n')); process.exit(1); }
console.log(`workspace ok: ${cards.size} card(s), ${agents.size} agents`);
