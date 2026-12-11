# Project skills

Reusable agent instructions for this repository are in `.agents/skills/`. They are copied into the repository so a new development session can find the same review and design guidance without relying on this conversation.

| Skill | Use for |
| --- | --- |
| `gstack-review` | Review changes before merging or submitting |
| `gstack-investigate` | Trace and explain a defect before editing |
| `gstack-health` | Survey code quality and project checks |
| `gstack-context-save`, `gstack-context-restore` | Hand off work between development sessions |
| `gstack-careful` | Guard potentially destructive commands |
| `ux-ui-design`, `accessibility-basic-check` | Review or improve the Flutter experience |
| `api-contract-checker` | Check API response and request compatibility |
| `db-migration-reviewer` | Review schema changes |
| `ci-failure-triage` | Diagnose GitHub Actions failures |
| `codebase-orientation` | Get oriented in this repository |

The copied gstack skill files are **instructions**, not the full gstack runtime. They refer to tools in `~/.codex/skills/gstack`. Install gstack in that location to run its commands on another machine. The standalone skills work from their copied Markdown files and references. The complete gstack runtime was left out because it is about 300 MB and includes platform-specific browser binaries.

For this project, start with [PROJECT_GUIDE.md](PROJECT_GUIDE.md). The skill files supplement that guide; the guide records the actual implementation and current validation status.
