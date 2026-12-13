# ADR-0001: One orchestrator, specialist agents, fresh session per card
Status: ACCEPTED (carried over by the Owner)

**Why:** one agent that does everything loses the thread, and cannot see its own mistakes.
**Decision:** `claude-orch` plans and dispatches. Each card runs in a new session of a specialist, in its own folder and branch.
Memory is in files. A different agent reviews and merges.
**Cost:** more writing (cards, briefs, handoffs). It pays off as soon as two things run at once.
