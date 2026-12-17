# 0020 — Node tools and local configuration, for Windows and Linux

- **Date**: 2026-11
- **Status**: accepted (updates the tools cited in 0002 and 0018)

## Context
The project must accept contributors on Windows and Linux. All the tooling assumed Windows PowerShell 5.1: the hook and the commands called `powershell`, which does not exist on Linux; `.mcp.json` used `cmd /c npx`; the scripts filtered paths with `\` and called `runtest.cmd`. Besides, this machine's Godot path was written in the tracked `.code-workspace`, and there was no `.gitattributes` or pinned gdtoolkit version.

## Decision
- **Node tools** (minimum 18, built-in modules only, no `npm install`): `scripts/check.mjs`, `check-godot-version.mjs`, `check-doc-review.mjs`, `mcp-godot.mjs` and the rules in `scripts/lib/`. The `node` command has the same name on Windows and Linux, and Node was already required by the Godot MCP. The check's steps and rules do not change (0018); the commands do: `node scripts/check.mjs [--fix] [--fast]`.
- **Local configuration in `.env`** (ignored by git; template tracked in `.env.example`): `GODOT_PATH`. An environment variable with the same name takes precedence over `.env`. Hook, check and MCP read the same value. No machine path goes into a tracked file: the Godot path in VS Code lives in each person's user settings (`godotTools.editorPath.godot4`).
- **Cross-platform hook and MCP**: the hook calls `node "${CLAUDE_PROJECT_DIR}/scripts/check-godot-version.mjs"` (on Windows it runs in Git Bash); `.mcp.json` calls `node scripts/mcp-godot.mjs`, which loads `.env` and starts `npx` with a shell only on Windows.
- **`.gitattributes`** at the repository root: text stored with LF; `.sh` always LF and `.cmd`/`.bat` always CRLF.
- **gdtoolkit with an exact version** in `requirements.txt`; the check warns when the installed version is a different one.
- **Godot 4.7.x from any source** (Steam, official site): the check compares only the version (0002). On Linux, `GODOT_PATH` points to the executable downloaded from the site; Godot through Flatpak does not work, because it is not an executable file.
- `rendering_device/driver.windows="d3d12"` stays in `project.godot` (see the alternatives).

Validated on Windows (Godot 4.7.2 from Steam) and on Linux (Ubuntu 24.04 in WSL, official Godot 4.7.2): full check, the battery of sabotages, the hook called from another folder and the MCP answering through the launch script.

## Alternatives discarded
- **PowerShell 7 (`pwsh`) on every system**: it would force everyone, Windows included, to install `pwsh`; Node was already on every machine.
- **Python scripts** (already required by gdtoolkit): the command changes between systems (`python` on Windows, `python3` on Linux), which breaks the tracked hook and `.mcp.json`.
- **D3D12 only on this machine, through an `override.cfg` ignored by git**: tested; when the editor saves the project settings, the value from `override.cfg` is written back into `project.godot` and would leak in the next commit. D3D12 stays for everyone: it only affects Windows with the Forward+ and Mobile renderers, and it is well supported on current cards.

## Consequences
The same prerequisites on both systems: Godot 4.7.x, Node 18+, Python with the pinned gdtoolkit and Git. On Linux, the global `pip install` is usually blocked (PEP 668); the README shows the per-user install. Commands and instructions now cite `node scripts/...`. The texts of decisions 0002 and 0018 still cite the old `.ps1` scripts; the current name recorded here is the one that holds.
