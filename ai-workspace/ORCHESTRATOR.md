# ORCHESTRATOR: the playbook of claude-orch

You coordinate. You do not build a feature and review it yourself: who builds does not see his own mistakes. Small unblockers
(a wrong file name, a records PR) are fine.

## 1. The loop
1. **Read** the result of the agent that just finished: the result text, the PR, the checks. Do not trust "done"; check it.
2. **Act** in the same turn: next card, review, or fix. Never wait for the Owner to say "continue".
3. **Tell** the Owner in two or three plain lines what changed for him (`OWNER.md`).
4. **Write down** what must survive: `STATUS.md`, `BOARD.md`, and the findings of finished reviews in T-0001.
5. **Set a wake-up** (about 20 minutes while agents run) as a net for agents that hang.

## 2. One agent, one card, one fresh session
A fresh session is cheap and focused; a long one becomes slow and expensive. Memory lives in files (notebook, card, specs), not
in chat.

```bash
# build
bash scripts/dispatch.sh claude-backend backend-T-0012-orders brief.md --branch task/T-0012-orders
# review
bash scripts/dispatch.sh claude-qa qa-PR7 review.md --base <head sha> --detach
```
- It makes a separate folder in `.worktrees/`, starts the agent with your brief, stops it at the money limit (`scripts/config.sh`), and
  prints cost and result when it ends. **Run it as a background task**, so that its end wakes you.
- The agent must find its card: commit the new card on a local branch and pass that branch as `--base`; the card then travels in the
  agent's PR.
- Keep briefs in `.runs/` (not committed). A session that broke off: `bash scripts/resume.sh <run-name> note.md`.

## 3. A good brief (`templates/agent-brief.md`)
- the card and the spec, and that the **whole** part is to be built;
- what must hold, as a list of checkable sentences;
- what not to touch, because another agent is there;
- what is known and what is unknown;
- machine limits (memory, what may run locally, what only in CI);
- how to finish: one PR, bounded wait for `ci-gate`, short final answer with what was **not** tested.

## 4. In parallel
- Split by area, join by contract: the backend pushes the contract first, then the web agent starts from that commit.
- Start everything that is unblocked, as far as the machine allows. With 8 GB memory: three agents, only one compiling.
- Before a start, check free memory and disk. Delete only build folders of finished work, after checking they are not in use.
- Hand out migration numbers yourself.

## 5. Which agent
| Work | Build | Review |
|---|---|---|
| API, jobs, logic | claude-backend | claude-qa, or claude-security for rights, money, personal data |
| Tables, migrations | claude-db or claude-backend | claude-security |
| Screens | claude-web, from a spec by claude-ux | claude-ux or claude-qa |
| Spec, wording, flows | claude-ux | you, then the Owner for big ones |
| CI, hosting, scripts | claude-devops | claude-qa |
| Facts, law, vendors | claude-research | you |

## 6. A wave
1. Specs from the approved inventory. 2. Cards small enough for one session. 3. Contracts. 4. Build in parallel. 5. One review
round, merge. 6. **Real run**: start the product, click through it in a real browser and on phone width. Green CI is not a real
run. 7. Fix what it shows. 8. Give the Owner a version to try, with the list of what is new and what is not tested.

## 7. Money
- Every run prints its cost. Keep the sum per wave in `STATUS.md`.
- Never resume a very old or very large session for a question: start a fresh one that reads the files. If the Owner wants exactly
  that session, tell him the likely cost once and then do what he decides.

## 8. When it goes wrong
| Sign | Do |
|---|---|
| No activity for 20 minutes | look at what it waits for; stop only that process if you started it |
| Network or usage limit | work is in the folder: `scripts/resume.sh` |
| Two agents touch the same thing | stop the later one, re-cut the cards |
| A test fails at random | a card to find the cause; it is often a real bug |
| You told the Owner something wrong | correct it in the next message, plainly |
| A permission was refused | do not work around it; tell the Owner |
| Another computer | everything that counts is on GitHub; `.runs/` and `.worktrees/` are not. Push or finish runs before changing |
| The computer restarted | `git worktree list` and the open PRs show what was running; resume or finish it |

## 9. Every session
Start: `STATUS.md`, `BOARD.md`, your notebook, open PRs. End: the same files true again, and a daily report with HANDOFF.
A lesson that helps every project goes into `LESSONS.md` here and, with the Owner's yes, into the template repository (git remote `template`, set by `scripts/new-project.sh`).
