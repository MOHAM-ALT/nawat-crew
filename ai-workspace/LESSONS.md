# LESSONS: mistakes already paid for

Each line cost real time or money once. Add to the list; do not repeat them.

| # | What happened | Rule now |
|---|---|---|
| L1 | Features were built from a partial map. The Owner then named eight pages nobody knew, and finished work had to change | Complete inventory first, shown to the Owner, then build (`KICKOFF.md` step 2) |
| L2 | Gaps were filled with assumptions and only mentioned later | Mark every fact SEEN / FROM FILES / UNKNOWN and say it before building on it |
| L3 | The orchestrator decided alone not to use a source the Owner had asked for, because of cost | His instruction first. Tell the cost once, let him decide |
| L4 | One question to an old, huge session cost over 200 dollars | Fresh sessions, money limit per run |
| L5 | Review, fix, re-review rounds went on for days | One reviewer, one round; only the blocking list blocks |
| L6 | Many small pushes used up the CI minutes | One push per card |
| L7 | Days went into a hand-written login | Ready, maintained parts for login, cryptography and protocols |
| L8 | All checks were green, but the first real run found missing names, an unusable phone view and too many login prompts | A real run in a real browser at the end of each wave |
| L9 | Agents waited an hour on a check that never ended | Bounded waits on `ci-gate` only |
| L10 | A data migration silently changed nothing, because row rules hid the rows from it | Upgrade test with old data: compare before and after |
| L11 | A faster page used most database connections at once | A speed-up also needs a look at load |
| L12 | The demo felt slow because of a debug build on a weak laptop | Give the Owner the optimized build; measure on his machine |
| L13 | Sensitive review details were written in a public place | Public repository: private companion from day one |
| L14 | A task ticked as done did not mean the thing had happened | "Done" is proven by the state of the thing, not by a tick |
| L15 | A test that failed at random was repeated for days; it was a real bug | Explain unreliable tests at once |
| L16 | Work stopped whenever an agent ended until someone noticed | Run agents as background tasks and act on their end |
| L17 | The rules said "the main chat only coordinates", and the chat did the work itself and opened no agent | What must hold is enforced by a hook, and the first answer already starts agents |
| L18 | The way of working was tested only as "does it ask good questions", not as "do agents really start" | Test the promise itself, in a new and in an existing project |
