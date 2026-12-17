# AGENTS.md — Terror Month Game

Instructions for any AI agent (Claude Code, Codex, Gemini CLI and others) working in this repository. This file is the source of truth; `CLAUDE.md` and `GEMINI.md` only import it.

## Project

- Game in **Godot 4.7** with **GDScript 2.0**. MVP in development.
- Environment: Windows or Linux. The project's tools are Node scripts (`node scripts/...`), the same on both systems; run them from the project root. The Godot path is in `GODOT_PATH`, read from the local `.env` (template in `.env.example`) or from an environment variable. Never write a machine's paths into tracked files (decision 0020).
- The developer reads and reviews all the code. Readability is worth more than cleverness.

## Language

Decision `0030`. The team has several nationalities, and the repository is in English.
- **Conversation**: reply in the language of the developer's prompt (usually English or Portuguese). A developer who writes in Portuguese gets the conversation in Portuguese.
- **Everything written to the repository is in English**, whatever the conversation language: code and identifiers, comments and `##`, file, folder and node names, notes in `docs/`, agent instructions, commit messages, branch names, missions, console messages and game text.
- When turning a request in Portuguese into English text, use the terms in `docs/glossary.md`. A new concept gets its term added there.

## Start here

1. Confirm the Godot version and this machine's role: `node scripts/session-start.mjs`. In Claude Code a hook already does this when the session opens; in other agents (Codex, Gemini CLI), run it yourself. If it reports ERROR, stop and warn before reading or editing any project file. Role not configured: propose `/setup`. Contributor mode: also follow the **Contribution** section.
2. Read `docs/status.md`: where we stopped, next step, blockers. Contributor: also read the branch's mission.
3. Before touching a system, read `docs/architecture.md` and the system's note in `docs/systems/`.
4. Before writing GDScript, read `docs/gdscript-conventions.md`.
5. Before proposing a structural change, check `docs/decisions/`.

## Workflow

Detailed procedures in `.agents/workflows/` (also exposed as commands in Claude Code and Gemini CLI):

| Workflow | When |
|---|---|
| `start.md` | Session start |
| `plan-task.md` | Any task that creates a system, a scene or more than ~3 files |
| `review-code.md` | Review of a diff, on request, with an audit of comments, duplication and dead code in the touched flows (`all`: the whole game) |
| `audit-flow.md` | Used by `review-code`, one flow at a time; not a command |
| `finish.md` | End of a session or task: check, memory, review of the commits and push |
| `setup.md` | Once per machine: prerequisites, `.env` and role (owner or contributor) |
| `contribute.md` | Contributor: new contribution (branch with a mission, from the original repository) |
| `integrate.md` | Owner: integrate a pull request or branch into `main` |
| `build.md` | Owner: export and pack the Windows, Linux and macOS builds (`node scripts/build.mjs`) |

General rules:
- Non-trivial task: **plan first, code only after approval**.
- Small, incremental changes. One verifiable step at a time.
- Do not refactor what was not asked for; suggest it in the summary.
- A real design or scope doubt: ask instead of assuming.
- Commits and push follow the **Git** section below.

## Essential GDScript rules

Details and examples in `docs/gdscript-conventions.md`. The non-negotiable minimum:
- **Static typing everywhere**: variables, parameters, returns, arrays (`Array[Enemy]`). The type is always written on the left, without `:=` (the check fails it).
- **Godot 4 syntax only** (`@export`, `@onready`, `await`, `signal.connect(callable)`). Never Godot 3 syntax.
- Semantic input actions (`move_left`, `jump`), never `ui_*` for gameplay.
- "Call down, signal up": the parent calls the child; the child emits a signal. No `get_parent().get_parent()`.
- One script, one responsibility: new behavior is born in its own component, and game rules live in pure, testable functions, outside the node.
- No magic numbers: `@export` for per-instance tuning, constants for global values.
- `##` on every game function (one line with the contract); the check fails a function without one. `#` comments explain **why**, not what.

## Verification

Commands (run from the project root):

```sh
node scripts/check.mjs --fix --fast   # format + fast check
node scripts/check.mjs                # full check
```

- `--fix` applies `gdformat` to the project's scripts (never to `addons/`).
- During implementation: `--fast` after each relevant step.
- **Before declaring a task done: full check passing.**
- Never delete, skip or weaken a test to make the check pass. If the failure is not yours or has no clear solution, report it.
- `ERROR: Remote Debugger ... port` lines in the test output are known noise, not a failure.

## Tests (gdUnit4)

- Every new mechanic: unit tests of the rules in `test/unit/`.
- At most one scene test per mechanic, for the main behavior, in `test/scenes/`.
- Physics and movement tests check **ranges** of values, never exact equality.
- Files `<target>_test.gd`, functions `test_<behavior>`.
- Game feel is not testable: describe in the summary what the developer should validate by playing.

## Contribution

Decision `0021`. The project accepts contributors through fork and pull request. Each machine's role lives outside the repository (`git config project.role`), set in `/setup`; the session start shows the role, the branch and the mission.

- **Owner**: follows the **Git** section below and integrates contributions only through `/integrate`, never through GitHub's merge button.
- **Contributor**: works in their own fork (`origin`), with the original repository as `upstream`.
  - Never changes or pushes `main`. Each contribution is a branch created by `/contribute` from `upstream/main`, named `<type>/<description-in-kebab-case>` (commit types; lowercase unaccented letters, digits and hyphens; up to 50 characters).
  - **One branch, one purpose.** The mission lives in `docs/branches/<branch>/mission.md`. Before each task, compare the request with the mission; if it does not fit, warn and propose another branch instead of doing it.
  - Commits only of the types the branch accepts: `feat/` accepts feat, test, docs and assets; `fix/` accepts fix, test and docs; `refactor/` and `perf/`, their own type, test and docs; `test/`, test and docs; `docs/`, only docs; `assets/`, assets and docs; `chore/`, chore and docs.
  - Does not change the shared memory and instructions or the tools: `docs/status.md`, `docs/decisions/`, other branches' folders in `docs/branches/`, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.agents/`, `.claude/`, `.gemini/`, `.mcp.json`, `scripts/`, `addons/`, `requirements.txt`, `.gitignore`, `.editorconfig` and the files outside `game/` (except `notes/`). If the mission needs one of them, it goes under "Authorized protected files" in the mission, and the integrator reviews it.
  - Status and decisions live in the branch's folder: the status in `mission.md`; each proposed decision in `decisions/<title>.md`, without a number (the number is given in `/integrate`). `docs/architecture.md` and `docs/systems/` are updated together with the code, as always.
  - Push only their own branch to the fork, in `/finish`; never to `upstream`. The original `main` moved ahead: `git merge upstream/main` on the branch, never a rebase of an already pushed commit.
  - The check fails: a branch on `main`, a name outside the pattern, a missing mission, a protected file changed without authorization and a commit of a type the branch does not accept. A file outside the mission's folders produces a warning.
- **Contributor without an agent** (decision `0025`): follows the guide for their system (`../CONTRIBUTING-WITHOUT-AI-WINDOWS.md` or `../CONTRIBUTING-WITHOUT-AI-LINUX.md`), with `node scripts/contribute.mjs` without arguments (guided mode) and `node scripts/finish-contributor.mjs`, which do the same as `/contribute` and `/finish`. A branch started one way can be finished the other way. Changed a contribution rule? Keep both guides and both scripts consistent with it.

## Git

The owner's rules (the contributor follows the **Contribution** section). Decision `0019`. The repository is the folder above `game/` (it covers `game/` and `notes/`).

- **All work happens directly on `main`.** Create a branch only at the developer's explicit request (e.g. to test a feature apart). The same commit rules apply on it; merging into `main`, rebasing and deleting the branch also only on request.
- **Commit at the end of each module.** A module is a coherent, verifiable unit: a component with its tests, a scene with its script, a fix, a configuration. A task with several independent parts becomes several commits; do not pile the whole task into a single commit, and do not commit a broken step.
- Before each commit: `node scripts/check.mjs --fix --fast` passing (full check if the module touches a scene or a scene test). Never commit with the check failing.
- Add the module's files by name (`git add <files>`) and check `git status` and `git diff --staged` before the commit. Changes that are not yours stay out; mention them in the summary.
- New script: include in the same commit the `.uid` the check generated for it (e.g. `player.gd` and `player.gd.uid`). Without it, another clone generates a different UID and the scenes that point to the script start giving warnings.
- Notes in `docs/` (systems, architecture, decisions) go in the same commit as the code that motivated them. `docs/status.md` is updated in `finish`.
- **Push only in the `finish` workflow**, and only `main`: `git push origin main`.
- Forbidden: `push --force`, changing already pushed commits (`commit --amend`, `rebase`, `reset` over them), `--no-verify`, pushing other branches to the remote.

### Commit message

```
<type>(<scope>): <summary>

<optional body>
```

- **type**: `feat` (new mechanic, scene or content), `fix` (bug fix), `refactor` (structure changes, behavior does not), `perf`, `test` (tests only), `docs` (only `docs/` or agent instructions), `assets` (art, sound, fonts), `chore` (configuration, scripts, `project.godot`, tools), `merge` (integration of a contribution through `/integrate`).
- **scope**: the affected system or area, lowercase (`player`, `combat`, `hud`, `input`, `status`). Leave it out if the change cuts across: `chore: update gdUnit4`.
- **summary**: in English, imperative verb (`add`, `fix`, `remove`), lowercase, no final period, up to 72 characters.
- **body**: only when the why is not obvious (reason, effect for the player, known limitation). Lines of up to 72 characters, separated from the summary by a blank line.
- **No co-author footer** (`Co-Authored-By`), tool signature or mention of the agent.

Examples:

```
feat(player): add jump with coyote time and input buffer

A 0.1 s window after leaving the platform, exposed in @export for
tuning in the editor.
```

```
fix(hud): fix health bar that did not update after healing
test(combat): cover zero damage and damage greater than health
docs(status): record the end of the jump system session
```

## Project memory (`docs/`)

The memory between sessions is the `docs/` folder, tracked with the code.

| File | Content | Update when |
|---|---|---|
| `status.md` | Current state, next step, blockers | End of every session |
| `architecture.md` | Scenes, autoloads, signals, input map, collision layers | One of these changed |
| `systems/<system>.md` | How a system works and its rules; the Components section cites the path of each script and scene, and `/review-code` takes the flows from it (decision 0023) | The system was created or changed |
| `decisions/NNNN-title.md` | Non-trivial decision: context, choice, alternatives | A structural decision was made |
| `glossary.md` | The English term for each game and process concept, with the Portuguese term (decision 0030) | A concept got a name |

Rules:
- Short, factual, current notes. Prefer **editing** a note to creating another.
- Record what is true about the project, not the history of attempts.
- Update the note in the same step as the change that made it outdated.
- An accepted decision only changes through a new decision that replaces it (mark the old one as superseded).
- When creating or changing a rule, convention or decision, check whether it contradicts `AGENTS.md`, `docs/gdscript-conventions.md` or an accepted decision. If it does, do not apply it: point out the conflict to the developer and decide together (resolving it may need a new decision in `docs/decisions/`).

## Godot files: care

- `addons/` and `.godot/`: **do not edit**. They are third-party code and cache, respectively.
- `.uid` and `.import` files: tracked. When moving or renaming a script, move its `.uid` along (`git mv`). Do not create or edit `.uid` files by hand; Godot generates them on the next import (the check does that).
- `.tscn` and `.tres`: small, careful edits. When referencing resources, use `path`; never make up `uid://` values.
- `project.godot`: you may change the input map, autoloads and layer names, always mentioning it in the summary. **Never** change `config/features` (Godot version).

## Optional tools

- If a `godot` MCP is available (configured for Claude Code in `.mcp.json`), use it to run the project and read the console after changes to scenes. Without it, ask the developer to run it and report.
