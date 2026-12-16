@AGENTS.md

## Gemini CLI specifics

- Workflows available as commands: `/start`, `/plan-task`, `/review-code`, `/finish`, `/setup`, `/contribute`, `/integrate`, `/build`.
- The audit step of `/review-code` runs without subagents: follow `.agents/workflows/audit-flow.md` one flow at a time.
- There is no start hook: run the version check described in `.agents/workflows/start.md`.
