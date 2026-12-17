# Workflow: session start

1. Confirm the Godot version and this machine's role:
   `node scripts/session-start.mjs`
   (in Claude Code, a hook already runs it when the session opens). If it reports ERROR, stop and warn. Role not configured: propose `/setup` before any work.
2. Check git: `git status -sb`. Warn if there are uncommitted changes or unpushed commits.
   - Owner: warn if the branch is not `main`.
   - Contributor: warn if on `main` (propose `/contribute`).
3. Read `docs/status.md` and the notes it cites. **Contributor**: also read the branch's mission (`docs/branches/<branch>/mission.md`).
4. Answer in up to 5 lines: current state (contributor: the mission's), next step, blockers, open questions (include the git warnings).
5. Do not write or change code in this workflow.
