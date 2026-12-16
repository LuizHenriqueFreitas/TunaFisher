# Contributing without an AI agent (Windows)

A guide for those who contribute to this project **without Claude, Codex or another agent**, on **Windows**. Using Linux? See [CONTRIBUTING-WITHOUT-AI-LINUX.md](CONTRIBUTING-WITHOUT-AI-LINUX.md).

The workflow is the same as the agents' (fork, one branch per contribution, pull request); the difference is that you run the scripts directly in the terminal. **Once per machine** you set things up; **for each contribution** you run two commands, one at the start and one at the end:

```powershell
node scripts/contribute.mjs        # start: asks for the mission and creates the branch
# ... work in Godot and commit ...
node scripts/finish-contributor.mjs  # finish: check, mission, push and pull request text
```

Every command in this guide runs in PowerShell (or in the VS Code terminal: *Terminal > New Terminal*), **inside the project's `game/` folder**.

## 1. Once per machine

### Programs

Install them from PowerShell (close and reopen the terminal afterwards, so the new commands are found):

```powershell
winget install OpenJS.NodeJS.LTS
winget install Python.Python.3.12
winget install Git.Git
```

| Program | What for | How to check |
|---|---|---|
| Godot **4.7.x**: through Steam or the [official site](https://godotengine.org/download) (the `.zip` has the `.exe`; keep it in a fixed folder, e.g. `C:\Godot`) | the game | open Godot and see the version |
| Node.js 18+ | the project's scripts | `node --version` |
| Python 3 | GDScript formatter and lint | `py --version` |
| Git | version control | `git --version` |
| GitHub account | fork and pull request | — |
| VS Code + godot-tools extension (optional) | editing GDScript and resolving conflicts | — |

If `python` opens the Microsoft Store instead of running, use `py` in its place (it is the same Python, installed by winget).

### Fork and clone

1. On GitHub, open the original repository and click **Fork**. This creates a copy in your account.
2. Clone **your fork** (not the original): `git clone <url-of-your-fork>`.
3. Go into the clone's `game/` folder: `cd <clone-folder>/game`.

### Set up

```powershell
node scripts/setup.mjs                              # diagnosis: shows what is missing
node scripts/setup.mjs --role contributor
node scripts/setup.mjs --upstream <url-of-the-original-repository>
node scripts/setup.mjs --godot "C:\Godot\Godot_v4.7.2-stable_win64.exe"
git fetch upstream
```

- The Godot path is the path to the executable **file**, not to its folder. The diagnosis suggests the ones it finds.
- GDScript formatter and lint (gdtoolkit, at the version pinned in `requirements.txt`):

  ```powershell
  py -m pip install -r requirements.txt
  ```

  Afterwards, `gdformat --version` should show the version. If it says the command is not found, reopen the terminal.
- If the diagnosis says the git identity is missing: `git config --global user.name "Your Name"` and `git config --global user.email "you@email"`.
- Repeat `node scripts/setup.mjs` until **"Machine ready"** shows up. Then run the full check once: `node scripts/check.mjs` (the first time takes a while: Godot imports the project).

## 2. Start a contribution

```powershell
node scripts/contribute.mjs
```

The script asks, in this order:

1. The **type** of change: `feat` (something new), `fix` (a fix), `refactor`, `perf`, `test`, `docs`, `assets` (art, sound, fonts), `chore`.
2. A **short description**, which becomes the branch name (e.g. `fix/double-jump`). You can accept the suggestion with Enter or type another name.
3. The **goal**: what changes for the player or for the project.
4. **What goes in** and **what stays out**: one item per line, an empty line ends.
5. The **folders** you expect to change (e.g. `player/`, `test/unit/`).

It creates the branch from the original's `main` (no need to update the fork first), writes the mission to `docs/branches/<branch>/mission.md` and commits it.

**One branch, one purpose.** Fixing the jump and creating a menu are two contributions: two branches, two pull requests. The check fails a commit of a type that does not fit the branch (e.g. `feat` on a `fix/` branch).

## 3. Work

### Code rules (the check enforces them)

Details in `docs/gdscript-conventions.md`. The essentials:

- **Type written on everything**: `var speed: float = 200.0`, `func jump() -> void:`, `for enemy: Enemy in enemies:`. Never `:=`.
- **Godot 4 syntax**: `@export`, `@onready`, `await`, `signal.connect(callable)`.
- **`##` above every function** (outside `test/` and `addons/`), saying what it does or returns.
- Changed a function and its `##` is still right? Confirm it: `node scripts/check-doc-review.mjs --reviewed "player/player.gd::jump"`. The check tells you when this is needed and shows the command.
- A new mechanic comes with a test in `test/unit/` (gdUnit4). Files `<target>_test.gd`, functions `test_<behavior>`.
- Everything in English: names of files, nodes and variables, comments, commit messages (decision 0030).

### Files you do not change

`docs/status.md`, `docs/decisions/`, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.agents/`, `.claude/`, `.gemini/`, `.mcp.json`, `scripts/`, `addons/`, `requirements.txt`, `.gitignore`, `.editorconfig` and everything outside `game/` (except `notes/`). They are the project's memory and tools; the check fails if they change. If your mission really needs one of them, list it under "Authorized protected files" in `mission.md` and explain it in the pull request.

`docs/architecture.md` and `docs/systems/` you do update, together with the code that changed them.

### Commits

Commit each part that is done and working (a component with its tests, a fix), not a single commit at the end.

```powershell
node scripts/check.mjs --fix --fast    # formats and runs the fast check; it must pass
git status                             # check what changed
git add player/player.gd player/player.gd.uid test/unit/player_test.gd
git commit -m "fix(player): fix double jump when leaving the platform"
```

- Message: `<type>(<scope>): <summary>`, in English, imperative verb, lowercase, no final period. E.g. `feat(hud): add stamina bar`, `test(player): cover jump at the edge of the platform`.
- Types each branch accepts: `feat/` → feat, test, docs, assets; `fix/` → fix, test, docs; `refactor/` and `perf/` → their own type, test, docs; `test/` → test, docs; `docs/` → docs; `assets/` → assets, docs; `chore/` → chore, docs.
- New script: the `.uid` that Godot (or the check) generates for it goes **in the same commit**.
- VS Code works too (*Source Control* tab): select the files, write the message in the same format and commit.

## 4. Finish

```powershell
node scripts/finish-contributor.mjs
```

The script:

1. Stops if there are uncommitted changes (commit them and run it again).
2. Fetches the original `main`. If it changed in a way that conflicts with your branch, it brings the changes into the branch; if there is a conflict, it explains how to resolve it.
3. Runs the **full check**. Failed: fix it, commit and run it again.
4. Asks for the **status** (what is done and what is left), what the owner should **test by playing** and whether there was any **design decision** to record. It writes everything into the mission and commits it.
5. Asks for confirmation and **pushes the branch to your fork**.
6. Shows the **pull request's title and description** and the link to open it.

You can run it as many times as needed: what was already done is kept (Enter keeps what was recorded).

## 5. Pull request

1. Open the link the script showed (or, on your fork's page, **Compare & pull request**). The target is the **original** repository's `main`.
2. Paste the title and the description and create the pull request.
3. GitHub runs the check (CI) with the same rules. If it fails, the PR page shows why.
4. The owner reviews it. Changes requested? Keep going **on the same branch**, commit and run `node scripts/finish-contributor.mjs` again: the pull request updates itself.
5. Merged: start the next contribution with `node scripts/contribute.mjs`. It lists the old branches that can already be deleted.

## Common problems

| Message | What to do |
|---|---|
| `not in the contributor role` | `node scripts/setup.mjs --role contributor` |
| `the upstream remote is missing` | `node scripts/setup.mjs --upstream <url-of-the-original>` |
| `there are uncommitted changes` | commit (section 3) or discard with `git restore <file>` |
| `GODOT_PATH is not set` | `node scripts/setup.mjs --godot "<path>"` |
| `gdformat not found` | `py -m pip install -r requirements.txt` and reopen the terminal |
| `python` opens the Microsoft Store | use `py` in place of `python` |
| the check reports formatting | `node scripts/check.mjs --fix --fast` and commit the result |
| the check reports a function without `##` or with an unreviewed `##` | write or update the `##`, or confirm it with the command the check shows |
| the check reports a commit type the branch does not accept | the commit has another purpose: it should be on another branch. Ask the owner for help before touching commits already made |
| conflict at the end | follow the instructions the script shows; to give up: `git merge --abort` |
| `ERROR: Remote Debugger ... port` in the tests | known noise, not a failure |

Never use `git push --force` or change commits already pushed. When in doubt, stop and ask the owner.

## For those who use an agent

The same steps exist as commands: `/setup`, `/contribute`, `/finish` (and `/plan-task`, `/review-code`). This guide and the commands can be mixed: a branch created by hand can be finished by the agent, and vice versa.
