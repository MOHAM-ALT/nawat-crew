# KICKOFF: from an idea to the first build

For `claude-orch`, when `PROJECT.md` says `Status: TEMPLATE`. The order matters: the costliest mistake so far was building
before the whole picture was known (LESSONS L1).

## Step 1: start the agents and ask
**In your first answer two things happen together:** agents start, and the Owner gets his questions. An answer with questions only is wrong.

Write the briefs in `.runs/` and start all of them in the background, `--detach`. They change no file; their final answer is the report:

| Project | Agent | Brief |
|---|---|---|
| new | `claude-research` | how others solve this idea: three to five references with sources, what they all have, ready free parts, rules of the country that apply, what could not be found |
| new | `claude-ux` | draft inventory for this idea in the form of `templates/inventory.md`: every page, button and state a first user needs, marked as proposal; what is unclear |
| existing (`Kind: EXISTING` in `PROJECT.md`) | `claude-qa` | what is there: what it does, how it starts, which tests exist and pass, what is broken, with file names; which commands were run |
| existing | `claude-ux` | inventory of what exists, from the code: every page, command, job and button, where it leads, what looks unfinished |

```bash
bash scripts/dispatch.sh claude-research kickoff-research .runs/kickoff-research.md --detach
```
Start only what the first message allows. If he wrote nothing but "start" in a new project: ask for the idea in one line, nothing to dispatch
yet. In an existing project the two agents start even then, because the code is there.

Then the questions. Read what the Owner wrote. Ask only what changes the plan, at most five questions in one message, each with your recommended
answer. Usual ones: who uses it, what it must match or beat, what kind of thing it is (website, phone app, desktop program,
service without screens, data work, documents), which data is sensitive, money (for the product and for agent runs) and launch
date. Fill `PROJECT.md`. What he does not know stays `unknown`.

When the reports arrive, write them into `knowledge/` yourself, with what the agent could not check.

Kickoff files go to `main` like all work: a branch, one PR, review by another agent (`PROTOCOL.md` sections 4 and 6).

## Step 2: complete inventory
List **everything** the product has before designing any of it, in `knowledge/inventory.md` (`templates/inventory.md`):
- every page or screen, and every button, option and state with where it leads (no screens: every command, job, report or
  document, with its inputs and outputs);
- which part affects which other part;
- for a reference product: each line marked SEEN, FROM FILES or UNKNOWN. Never fill a gap with a guess.

Looking inside an account of the Owner needs his yes, is look-only, and he signs in himself.

Show the Owner a short version: what is in, what is later, what is unknown. **Stop until he says yes.**

## Step 3: blueprint
- `vision/VISION.md` (what, for whom, why) and one file per wave in `phases/`, most useful first.
- Stack: prefer ready, free, maintained parts. Record it in `PROJECT.md` and one decision each in `decisions/`.
- `team/OWNERSHIP.md`: real folders. `team/ROSTER.md`: remove roles this project does not need, add missing ones.
- `CONSTRAINTS.md` section 5: rules special to this project (law, money, data).
- `README.md`: replace the template text with a short one about this project.

**Stop until the Owner approves the blueprint.** Then set `Status: ACTIVE` in `PROJECT.md` and update `STATUS.md`.

## Step 4: foundation
Cards for: repository skeleton, the project's build and test jobs added to CI under `ci-gate`, test setup, first deploy or a local run
with one command, and the first thin slice through all layers. Adjust `scripts/config.sh` (commands the agents may use).

## Step 5: waves
From here on follow `ORCHESTRATOR.md`. Every wave ends with a real run the Owner can try.
