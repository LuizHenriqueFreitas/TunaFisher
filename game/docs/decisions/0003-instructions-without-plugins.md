# 0003 — Instructions in AGENTS.md, without agent plugins

- **Date**: 2026-10
- **Status**: accepted

## Context
The project must work with Claude Code, Codex and Gemini CLI. Plugins such as Superpowers, claude-mem and ECC add context, cost and competing instructions, and are specific to one agent.

## Decision
`AGENTS.md` is the single source of instructions. `CLAUDE.md` and `GEMINI.md` only import it. Workflows live in `.agents/workflows/` as plain markdown, with thin per-agent commands pointing to them.

## Alternatives discarded
- **Superpowers**: a good process, but strict TDD does not fit game mechanics, and it is specific to Claude.
- **claude-mem**: automatic, opaque memory, outside the repository.
- **GDScript LSP**: a small gain for the current size; reevaluate if the project grows a lot.

## Consequences
The memory discipline depends on the `finish` workflows and on the developer's review.
