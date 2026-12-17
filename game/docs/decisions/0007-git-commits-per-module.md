# 0007 — Git: commits per module, push at the end and multi-agent

- **Date**: 2026-11
- **Status**: superseded by 0017

## Context
Before, the agent never committed: it only suggested a message in `finish`. The history ended up with few large commits, put together by hand. There was also no way to split large tasks among several agents in parallel.

## Decision
- Work directly on `main`. The agent makes a commit at the end of each module, with the check passing, in the `<type>(<scope>): <summary>` format described in `AGENTS.md`, without a co-author footer.
- The `finish` workflow reviews the unpushed commits and pushes `main` if the check and the review pass. Never `--force`.
- The `multiagente` (multi-agent) workflow (on request) distributes tasks to subagents, each on an `agente/<slug>` branch and a worktree in `game/.worktrees/`. The orchestrator reviews, tests and merges `--no-ff` into `main`; the branches are deleted locally and never go to the remote.

## Alternatives discarded
- **A branch per task with a pull request**: a heavy process for a single developer.
- **One commit per session**: mixes modules and makes it hard to revert a part.
- **Subagents in the same folder, without a worktree**: parallel edits and checks trip over each other.

## Consequences
The history shows each module separately and the remote is up to date at the end of each session. The agent gets permission to commit and push, so the check and the `finish` review are the barrier before the push. Each worktree imports the project from scratch on the first check, which makes each subagent's first check slower.
