# 0019 — Git: branches only at the developer's request

- **Date**: 2026-11
- **Status**: accepted (supersedes 0017)

## Context
0017 kept the work directly on `main` and forbade branches. The developer wants to be able to test a feature apart, without mixing it into `main` before deciding, as they did in the-beacon (`teste/*` branches with demo versions for evaluation).

## Decision
- Work directly on `main`. The agent only creates a branch at the developer's explicit request. The same commit rules apply on the branch; merging into `main`, rebasing and deleting the branch also only on request.
- The agent makes a commit at the end of each module, with the check passing, in the `<type>(<scope>): <summary>` format described in `AGENTS.md`, without a co-author footer.
- The `finish` workflow reviews the unpushed commits and pushes `main` if the check and the review pass. On a branch, `finish` does everything but the push. Never `--force`.
- Still without the `multiagente` workflow (0017).

## Alternatives discarded
- **Keeping the ban**: the agent would refuse to work on a test branch, and the developer would have to manage it alone.
- **A branch per task with a pull request**: a heavy process for a single developer.

## Consequences
`main` remains the default, and a branch is always an explicit choice of the developer. Whatever is on a branch does not go to the remote through the agent: the developer decides whether it is integrated, pushed or deleted.
