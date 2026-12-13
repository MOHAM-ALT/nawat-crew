# PHASES

| Phase | Ends when |
|---|---|
| 0 Kickoff | The Owner approved the inventory and the blueprint (`KICKOFF.md`) |
| 1 Foundation | One thin slice runs through all layers, `ci-gate` protects `main`, one command starts everything |
| 2..n Waves | Each wave: built, reviewed, merged, tried in a real run, shown to the Owner |
| Hardening | T-0001 worked through, load tried, independent security test, backups restored once |
| Launch | Legal and privacy points closed, the Owner says go |

One file per phase from `templates/phase-plan.md`.
