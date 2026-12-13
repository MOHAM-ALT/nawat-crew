# OWNERSHIP: who guards which folder

The last matching row wins. The first row catches everything else.

| Path | Owner | Second |
|---|---|---|
| ** | claude-orch | claude-qa |
| .github/** | claude-devops | claude-security |
| scripts/** | claude-devops | claude-orch |
| tests/** | claude-qa | none |
| ai-workspace/specs/** | claude-ux | claude-orch |
| ai-workspace/knowledge/** | claude-research | claude-orch |
| ai-workspace/reports/security/** | claude-security | none |

Everyone may write without asking: the own notebook, own daily reports, new issues, the own card.
If the owner is the author or not active, the second one answers; if there is none, claude-qa.
