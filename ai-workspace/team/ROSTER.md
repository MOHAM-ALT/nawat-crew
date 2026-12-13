# ROSTER: roles and zones

One session = one role = one card. Definitions: `.claude/agents/<id>.md`. The kickoff removes roles a project does not need and adds
missing ones (for example `claude-mobile`, `claude-data`, `claude-content`): one row here, one agent file, one row in `OWNERSHIP.md`.

| ID | Role | Writes in | Active from |
|---|---|---|---|
| owner | Final say: idea, inventory, blueprint, money, law, anything that goes outside | all | day one |
| claude-orch | Plans, cuts cards, dispatches, tracks, reports. No building plus reviewing | ai-workspace/** | kickoff |
| claude-research | Facts with sources: domain, law, vendors, references | ai-workspace/knowledge/**, reports/analysis/** | kickoff |
| claude-ux | Flows, specs, product wording, review of screens | ai-workspace/specs/** | blueprint |
| claude-backend | API, logic, jobs, contract | _set at blueprint_ | foundation |
| claude-db | Tables, migrations, isolation, speed of queries | _set at blueprint_ | foundation |
| claude-web | Screens | _set at blueprint_ | foundation |
| claude-devops | CI, hosting, scripts, backups | .github/**, scripts/**, infra/** | foundation |
| claude-qa | Independent review and tests | tests/**, reports/reviews/** | foundation |
| claude-security | Review of login, rights, isolation, personal data, money | reports/security/** | foundation |

Several sessions of one role at the same time: only on different cards without shared locks.
