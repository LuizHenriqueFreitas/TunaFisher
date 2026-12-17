# 0025 — Contribution without an AI agent

- **Date**: 2026-11
- **Status**: accepted (extends 0021)

## Context
Contribution by fork (0021) assumes an AI agent on both sides: `/contribute` asks for the mission and creates the branch, and `/finish` updates the mission, checks the original main, pushes the branch and drafts the pull request. A contributor without access to an agent would be left without those steps. The rules that protect the project (check, CI on the pull request and `/integrate`) are already mechanical and do not depend on the contributor's agent.

## Decision
- The contributor can work without an agent, following the guide for their system, at the repository root: `CONTRIBUTING-WITHOUT-AI-WINDOWS.md` or `CONTRIBUTING-WITHOUT-AI-LINUX.md`. Both have the same flow; only the installation of the programs changes.
- `node scripts/contribute.mjs` without arguments is the guided mode: it asks for the type, name, goal, what is included, what is excluded and the folders; creates the branch from `upstream/main`, fills in the mission and commits it. With `--branch`, it works as before (the agent fills in the mission).
- `node scripts/finish-contributor.mjs` does the contributor's `/finish`: stops on uncommitted changes or a merge in progress; merges the original main only when it conflicts with the branch; runs the full check and stops if it generates files (such as `.uid`); asks for the status, what to validate by playing and proposed decisions and commits them; pushes the branch to the fork (never `--force`) and shows the pull request's text and link.
- The rules are still those of 0021. The two paths mix: a branch started by hand can be finished by the agent, and vice versa.

## Alternatives discarded
- **A free agent only at the start and end of the session** (Codex, Gemini CLI): `/finish` is the step that uses the most quota, a review without the session's context is worth little, and the flow would depend on a quota that may change.
- **Only a guide with git commands**: it would leave by hand the most error-prone part (mission, merge with the original main, the pull request's text).

## Consequences
- A change to a contribution rule needs to keep `AGENTS.md`, the workflows, both guides and both scripts consistent.
- The review of what the contributor did stays in CI and in `/integrate`, as before.
