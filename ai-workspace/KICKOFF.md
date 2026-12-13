# KICKOFF: from an idea to the first build

For `claude-orch`, when `PROJECT.md` says `Status: TEMPLATE`. The order matters: the costliest mistake so far was building
before the whole picture was known (LESSONS L1).

## Step 1: understand (one round of questions)
Read what the Owner wrote. Ask only what changes the plan, at most five questions in one message, each with your recommended
answer. Usual ones: who uses it, what it must match or beat, web or phone or both, which data is sensitive, money and launch
date. Fill `PROJECT.md`. What he does not know stays `unknown`.

## Step 2: complete inventory
List **everything** the product has before designing any of it, in `knowledge/inventory.md` (`templates/inventory.md`):
- every page or screen, and every button, option and state with where it leads;
- which part affects which other part;
- for a reference product: each line marked SEEN, FROM FILES or UNKNOWN. Never fill a gap with a guess.

Looking inside an account of the Owner needs his yes, is look-only, and he signs in himself.

Show the Owner a short version: what is in, what is later, what is unknown. **Stop until he says yes.**

## Step 3: blueprint
- `vision/VISION.md` and `vision/PHASES.md`: waves, most useful first.
- Stack: prefer ready, free, maintained parts. Record it in `PROJECT.md` and one decision each in `decisions/`.
- `team/OWNERSHIP.md`: real folders. `team/ROSTER.md`: remove roles this project does not need, add missing ones.
- `CONSTRAINTS.md` section 5: rules special to this project (law, money, data).

**Stop until the Owner approves the blueprint.** Then set `Status: ACTIVE` in `PROJECT.md` and update `STATUS.md`.

## Step 4: foundation
Cards for: repository skeleton, CI with `ci-gate`, test setup, first deploy or a local run with one command, and the first thin
slice through all layers. Adjust `scripts/config.sh` (commands the agents may use).

## Step 5: waves
From here on follow `ORCHESTRATOR.md`. Every wave ends with a real run the Owner can try.
