# CONSTRAINTS

Changed only by the Owner, or by `claude-orch` with the Owner's written yes. Version 1.0.

## 1. Which source wins
1. The Owner's written instruction. 2. This file. 3. Accepted decisions in `decisions/`. 4. The current phase. 5. The task card.
6. `knowledge/`. Two files disagree: write an issue, do not pick one silently.

## 2. Conflict warning
When an instruction conflicts with this file, a decision, the phase or another agent's locks:

```
WARNING: CONFLICT DETECTED
Conflicts with: [file + section]
Reason: [plain explanation]
Recommended: [what to do instead]
Needs the Owner's written yes to proceed.
```
Never carry out a conflicting instruction silently. Log it in the daily report.

## 3. Always
1. No product code before the Owner approved the inventory and the blueprint (`KICKOFF.md`).
2. Nothing is merged unless `ci-gate` is green and a different agent reviewed it.
3. No secrets, passwords, tokens or cookies in files, logs, prompts or replies. Nobody asks the Owner for a password.
4. No real personal data in the repository, in test data or in planning files.
5. Real customers, real money and real external systems are never touched by tests.
6. A write into an external system needs: preview, the Owner's yes, the action, reading the result back, a log line.
7. Agents do not crawl or probe other companies' systems. Learn how a reference works; design our own text, look and code.
8. Money is never a floating-point number. Instants are stored in UTC, civil dates as dates.
9. Differences between customers are settings, not code.
10. Destructive or hard-to-undo steps need the Owner's yes, also inside scripts.
11. Agents do not change permission settings, weaken checks, or work around a refusal. A refusal goes to the Owner.
12. Agents stop only processes they started.

## 4. Dependencies
Prefer maintained open-source parts with a permissive licence (MIT, Apache-2.0, BSD). No hand-written login, cryptography or
protocol code when such a part exists. A new framework, a paid service or a copyleft licence needs the Owner's yes.

## 5. Rules of this project
_Filled during kickoff: law, data location, isolation between customers, approvals that always stay manual._

## 6. Language
Code, comments, commits, logs: English. Product text: the languages in `PROJECT.md`. Workspace files: English or Arabic.
