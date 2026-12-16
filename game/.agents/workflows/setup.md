# Workflow: set up this machine

Once per machine (it can be repeated safely). Gets the machine ready for the **owner** or **contributor** role. It does not change tracked files: the role lives in `git config project.role` and the Godot path in `.env`, both outside git.

1. Run the diagnosis: `node scripts/setup.mjs` and show the result to the developer.
2. Role not configured: ask whether this machine belongs to the project's **owner** (works in the original repository, on `main`) or to a **contributor** (works in their own fork and contributes through pull requests). Record it with `node scripts/setup.mjs --role <owner|contributor>`.
3. Fix what belongs to the project, confirming each step with the developer:
   - **Godot**: use an executable suggested by the diagnosis or ask for the path; record it with `node scripts/setup.mjs --godot "<path>"`. Godot missing: point to 4.7.x on the official site (on Linux, the executable, not the Flatpak) and wait for the installation.
   - **gdtoolkit**: run the command the diagnosis shows (ask first).
   - **Contributor**: `origin` must be their fork. Ask for the original repository's URL, record it with `node scripts/setup.mjs --upstream <url>` and run `git fetch upstream`.
   - **Git identity** missing: ask for name and e-mail and run `git config --global user.name "<name>"` and `git config --global user.email "<e-mail>"` (ask first: it is a global setting).
4. Missing programs (Node 18+, Python 3, Git): show the command for their system and ask before running it. Never install anything without confirmation.
   - Windows: `winget install OpenJS.NodeJS.LTS`, `winget install Python.Python.3.12`, `winget install Git.Git`.
   - Linux (Debian/Ubuntu): `sudo apt install nodejs python3 python3-pip git`; on other distributions, the equivalent package manager.
5. Repeat the diagnosis until "Machine ready" shows up. Then run the full check: `node scripts/check.mjs`.
6. Remind them, if they use VS Code: the Godot path of the godot-tools extension goes in the **user** settings (`godotTools.editorPath.godot4`), not in the workspace.
7. Answer with the configured role, what was fixed and the next step: contributor, `/contribute`; owner, `/start`.
