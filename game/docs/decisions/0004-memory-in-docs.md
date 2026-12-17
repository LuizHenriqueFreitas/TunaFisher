# 0004 — Project memory in docs/

- **Date**: 2026-10
- **Status**: accepted

## Context
Agents remember nothing between sessions. Re-explaining the project costs time and tokens.

## Decision
Curated memory in markdown inside `docs/`, tracked with the code: status, architecture, systems and decisions. Updated at the end of each session by the `finish` workflow. Personal notes, wireframes and drafts stay outside the game's repository, in `../notes`.

## Alternatives discarded
- **Obsidian vault**: the value was in the markdown files, not in the application.
- **Automatic memory (claude-mem)**: records attempts, not what is true.

## Consequences
Code and documentation go back together in any commit. The memory requires reviewing the diff of `docs/`.
