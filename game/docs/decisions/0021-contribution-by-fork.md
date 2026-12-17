# 0021 — Contribution by fork and pull request

- **Date**: 2026-11
- **Status**: accepted (extends 0019)

## Context
The project starts accepting contributors, with AI agents on both sides. The Git rules (0019) assume one person: work directly on `main`, push by the agent in `finish`, a single memory in `docs/status.md` and decisions numbered in sequence. With several people, the agents would fight over `main`, the memories would overwrite each other, two branches would create the same "decision 0015", and branches would mix purposes (a movement fix bringing a new menu). Besides, integrating a pull request runs third-party code on the owner's machine: the check runs game scripts, and a changed hook or script runs on the next command.

## Decision
- **Roles per machine, outside the repository**: `git config project.role` (owner | contributor), set in `/setup`. The rules of both roles are fixed in `AGENTS.md`; nothing tracked changes depending on who works. The start hook shows the role, the branch and the mission to the agent.
- **Contributor**: fork as `origin`, the original as `upstream`. Never changes or pushes `main`. Each contribution is a branch created by `/contribute` from `upstream/main`, named `<type>/<description-in-kebab-case>` (commit types, lowercase ASCII, up to 50 characters), with a mission in `docs/branches/<branch>/mission.md`. Pushes only their own branch to the fork; pull request to the original `main`.
- **One branch, one purpose**, verified by the check in contributor mode: it fails a branch on `main`, a name outside the pattern, a missing mission, a protected file changed without authorization in the mission and a commit of a type the branch does not accept (e.g. `feat` on a `fix/`); it warns about a file outside the declared folders. The agent compares each request with the mission before acting.
- **Memory without conflict**: the contributor does not edit `docs/status.md` or `docs/decisions/`. The branch's state lives in the mission, and the proposed decisions in `docs/branches/<branch>/decisions/`, without a number. `architecture.md` and `systems/` follow the code, as always.
- **Integration through `/integrate`, not through GitHub's button**: the owner fetches the branch (`pull/<N>/head`) without checking it out, analyzes it with their own `main`'s `scripts/integrate.mjs` (which lists infrastructure, `@tool` scripts and changed memory, with a diff), reviews it and only runs the branch's code after approving. Then: a `--no-ff` merge with the check, a commit that numbers the proposed decisions, folds the state into `status.md` and deletes the branch's folder, and push. GitHub marks the pull request as merged when the commits reach `main`.
- **CI on GitHub Actions** (`.github/workflows/check.yml`): the full check runs on Linux on each pull request, with the contributor rules, and on each push to `main`. The pull request is validated on a GitHub machine before it runs on the owner's. The check accepts `PROJECT_ROLE`, `PROJECT_BRANCH` and `PROJECT_BASE` in the environment, because in CI there is no local `git config` and the pull request's HEAD is detached. Without a display, the tests run on a virtual display (Xvfb): with `--headless`, Godot does not deliver input events and the scene tests with interaction would fail.
- **Text with LF on every machine** (`.gitattributes` with `eol=lf`): Godot always writes the files it generates with LF; with CRLF working copies, a fresh clone ended up with dozens of "changed" `.import` files after the first import, which blocked `/contribute` and `/integrate`, which require a clean tree.

## Alternatives discarded
- **Merging through GitHub's button**: the code would enter `main` without reconciling the memory (state and numbering of the decisions), and the owner's agent would not review the mission.
- **Contributor mode written in the tracked documentation**: the change would go in the branch, in the pull request and into the owner's `main`.
- **Contributors on branches of the original repository itself**: requires giving write permission to each contributor; the fork isolates what has not been reviewed yet.
- **The mission only as an instruction to the agent**: the experience with `##` in the-beacon and in godot-template showed that a rule that is only written is not followed; the verifiable part goes into the check.

## Consequences
Contributions arrive with a declared purpose and documentation without conflict, and the owner reviews before running any third-party code. In exchange, contributing requires a fork, `/setup` once and `/contribute` for each contribution, and the owner integrates through the agent. An infrastructure change coming from a contributor has to be authorized in the mission and reviewed in `/integrate`.
