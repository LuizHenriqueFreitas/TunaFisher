# 0017 — Git: commits per module and push at the end, without multi-agent

- **Date**: 2026-11
- **Status**: superseded by 0019

## Context
0007 created, together with the commits per module, the `multiagente` (multi-agent) workflow: subagents in parallel, each on its own branch and worktree, reviewed and integrated into `main` by an orchestrator. In practice it did not prove necessary: it spends more time and tokens (a full prompt for each subagent, a review of each branch, importing the project from scratch in each worktree) and gains no precision over one agent working directly on `main`.

## Decision
- Work directly on `main`, without branches. The agent makes a commit at the end of each module, with the check passing, in the `<type>(<scope>): <summary>` format described in `AGENTS.md`, without a co-author footer.
- The `finish` workflow reviews the unpushed commits and pushes `main` if the check and the review pass. Never `--force`.
- The `multiagente` workflow leaves the project: `.agents/fluxos/multiagente.md`, the `/multiagente` commands, the `merge` commit type and the handling of `.worktrees/` in `.gitignore` and in `check.ps1`.

## Alternatives discarded
- **Keeping the multi-agent workflow as optional**: instructions nobody uses keep taking up context and requiring maintenance (`check.ps1`, for example, stopped checking formatting and lint inside the worktrees).
- **A branch per task with a pull request**: a heavy process for a single developer.
- **One commit per session**: mixes modules and makes it hard to revert a part.

## Consequences
Large tasks are done in sequence, module by module, through the normal workflow. The history shows each module separately and the remote is up to date at the end of each session. The check and the `finish` review are still the barrier before the push.
