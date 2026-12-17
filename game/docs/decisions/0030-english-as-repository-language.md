# 0030 — English as the repository language

- **Date**: 2026-12
- **Status**: accepted

## Context
The game is developed with a team of several nationalities. Until now `AGENTS.md` asked agents to answer and document in Portuguese; only identifiers, file names and node names were in English. Docs, agent instructions, workflows, contributor guides, tool messages and code comments were all in Portuguese, which shuts out anyone who doesn't read it. The owner still prefers to talk to AI agents in Portuguese, their first language, because it is easier to describe the behavior they want.

## Decision
- Everything written to the repository is in English: code, comments and `##` docs, notes in `docs/`, agent instructions and workflows, contributor guides, console and terminal messages, commit messages, branch names, missions and game text.
- The conversation language follows the prompt: the agent replies in the language the developer writes in (usually English or Portuguese). A conversation in Portuguese still produces English files, comments and commits.
- File, folder, command and configuration names are in English too: `.agents/workflows/`, `docs/systems/`, `docs/decisions/`, `mission.md`, `git config project.role` (`owner` | `contributor`). The slash commands are `/start`, `/plan-task`, `/review-code`, `/finish`, `/setup`, `/contribute`, `/integrate` and `/build`; `/plan`, `/review` and `/init` were avoided because Claude Code or Gemini CLI already use them.
- `docs/glossary.md` fixes the English term for each game and process concept, with the Portuguese term next to it, so that prompts in Portuguese become consistent English and the older history stays readable.
- The git history before this decision stays in Portuguese: commits already pushed are never rewritten (0019).

## Alternatives discarded
- **Bilingual docs** (Portuguese and English side by side): double the upkeep, and the two copies drift apart.
- **Translate contents but keep Portuguese names** for files, folders and commands: a half-translated repository (`/inicio`, `docs/sistemas/`) still confuses whoever doesn't read Portuguese.

## Consequences
- The whole team can read the project and contribute without translating it.
- The agent translates the owner's Portuguese prompts into English text; the glossary keeps the terms stable.
- Machines configured before this decision have `projeto.papel` in `git config`; the tools move it to `project.role` on their own.
- Old commit messages, and references to removed files in older decisions, keep their Portuguese names.
