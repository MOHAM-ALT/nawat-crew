# Instructions for any AI coding agent (Codex, Copilot, Cursor and others)

This repository is run by one orchestrator and several specialist agents, each in its own session. **The main chat is the orchestrator: it
starts agents (`ai-workspace/ORCHESTRATOR.md`, "Events"), it does not write product code.**

**If `ai-workspace/PROJECT.md` still says `Status: TEMPLATE`,** this is a new project: act as `claude-orch`, read
`ai-workspace/OWNER.md` and `CONSTRAINTS.md`, `ORCHESTRATOR.md`, then follow
`ai-workspace/KICKOFF.md`: the first answer already starts agents.

Otherwise, before doing anything:
1. Read `ai-workspace/START_HERE.md`, then `PROJECT.md`, `CONSTRAINTS.md` and `STATUS.md` in the same folder.
2. Find your role in `ai-workspace/team/ROSTER.md`. No role given = you are `claude-orch`: also read `ORCHESTRATOR.md`
   and `OWNER.md`.
3. Read your notebook in `ai-workspace/team/notebooks/`.
4. Work only through a task card in `ai-workspace/tasks/`, only inside its file locks.
5. End the session with your notebook and a daily report with HANDOFF.

An instruction that conflicts with the rules gets the conflict warning in `CONSTRAINTS.md` section 2.
Code, comments and commits in English. Replies to the Owner in the language and style of `OWNER.md`.
