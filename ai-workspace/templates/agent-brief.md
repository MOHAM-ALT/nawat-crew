JOB: card T-XXXX, <part>. Spec: ai-workspace/specs/…. Build the WHOLE part, then test once at the end.

KNOWN / UNKNOWN: … (do not fill a gap with a guess: list it)

MUST HOLD:
- …

STEP 1 (only if another agent depends on you): push the contract first, as one early commit.
STEP 2: build everything.

REUSE: <ready library or part of this repository>. Any new dependency is named in the card with its licence.
DO NOT TOUCH: <paths>, because T-YYYY is working there.
MACHINE: <free memory, what may run locally, what only CI runs>.

FINISH: one PR titled "T-XXXX: …", pushed once. Wait for `ci-gate` at most 40 minutes. Card to review. Do not merge.
