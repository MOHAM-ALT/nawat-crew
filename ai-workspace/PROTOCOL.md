# PROTOCOL: how several agents work at once

## 1. A card's life
`backlog/` → claim → `active/` → submit → `review/` → approve → `done/`. Waiting on something: `blocked/`.
- One card = one owner = one branch = one fresh session.
- The folder is the status. The owner moves the file; `claude-orch` alone edits `tasks/BOARD.md`, in batches.
- IDs are never reused. The next free ID is in `BOARD.md`.

## 2. Locks
Each card lists `Files / areas locked`. Edit only those paths. Need another one: add it only if no active or review card holds
it, otherwise ask `claude-orch`.
Only one card at a time may hold: database migrations (numbers are handed out by `claude-orch`), the API contract, root
configuration and CI.

## 3. Contract first
When two sides depend on each other, the shared contract (API, schema, file format) is written and pushed first, early. Then both
sides build in parallel against it. A missing piece is listed as a gap; nobody invents it.

## 4. Git
- Branch `task/T-0012-short-slug`; commits start with the card ID.
- Commit locally while working. **Push once**, when the card is complete. Review fixes go into one push. The early contract push is
  the only exception.
- Never force-push `main`, never push to it directly except through `scripts/merge-pr.sh`.
- Planning files and product code in the same PR only if they belong to the same card.

## 5. Build and test
Build the whole feature, then test it once as a whole, then fix what that shows. Not test-fix-test on every small step.
Waiting for CI is always bounded (a time limit, only the `ci-gate` check). Never an endless watch.

## 6. Review: one reviewer, one round
Reviewer: `claude-qa`, or `claude-security` for login, permissions, isolation, personal data, money. Never the author.
**Blocking** only: someone sees or changes data that is not theirs, a way in without the right, wrong money, lost data, broken
build or tests. Everything else becomes one line in the review file and the PR merges; `claude-orch` collects these
lines in the hardening card T-0001. Small fixes need no second review.
The reviewer merges, moves the card to `done/`, and says what was **not** checked.

## 7. Areas
`team/OWNERSHIP.md` says who guards which folder. Touching another area needs its owner's word that its rules still hold
(`claude-orch` may give it for small lines). Each large area has an `AREA.md`: what it does, what must never break, how to
change it safely.

## 8. Done means
- [ ] every acceptance criterion has evidence (test name or command output)
- [ ] tests added; `ci-gate` green on the merged head
- [ ] reviewed by another agent
- [ ] contract, docs and `.env.example` updated if touched
- [ ] notebook and daily report written; untested points named

## 9. End of every session
Notebook first, then `reports/daily/YYYY-MM-DD_HHMM_<agent>_<slug>.md` with HANDOFF: exact state, next step, what to open or run
first, traps. If it is not written, it did not happen.

## 10. Names
Card `T-0001_slug.md` · decision `ADR-0001_slug.md` · issue `YYYY-MM-DD_HHMM_slug.md` · review
`YYYY-MM-DD_HHMM_<agent>_T-0001.md`.
