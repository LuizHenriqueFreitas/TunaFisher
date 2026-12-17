@AGENTS.md

## Claude Code specifics

- Workflows available as commands: `/start`, `/plan-task`, `/review-code`, `/finish`, `/setup`, `/contribute`, `/integrate`, `/build`.
- The `SessionStart` hook (`.claude/settings.json`) runs `scripts/session-start.mjs` when the session opens (Godot version and this machine's role); if it reports ERROR, warn before anything else.
- Subagent `flow-reviewer` (`.claude/agents/`, Haiku, read-only): `/review-code` launches one per touched flow, in parallel (decision 0023).
- The `godot` MCP (`.mcp.json`) is available to run the project and read the console.
- Automatic commit attribution is turned off in `.claude/settings.json` (`attribution`). Even so, never write `Co-Authored-By` or a signature in the message.
