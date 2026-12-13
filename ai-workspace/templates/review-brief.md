You are the single independent reviewer AND the merger of PR #… (card T-XXXX, head <sha>). One round.

CHECK: …
BLOCK ONLY on: data seen or changed by the wrong person, a way in without the right, wrong money, lost data, red build or tests.
Everything else: one line each in ai-workspace/tasks/backlog/T-0001_hardening.md.
DO NOT fix a blocker yourself: say exactly what must change.

IF FINE: short approval comment on the PR. One commit on the PR branch with the review file, the card in done/ (Status DONE)
and the T-0001 lines; push it once (`git push origin HEAD:<PR branch>`), `bash scripts/wait-ci.sh <number>`, then
`bash scripts/merge-pr.sh <number>`.
FINAL ANSWER: merged or not + commit, blockers, findings, what you did NOT check.
