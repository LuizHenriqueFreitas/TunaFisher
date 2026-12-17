# Workflow: contribute (new contribution)

Only in the contributor role. Each contribution is a branch with a single mission, created from the original repository's `main` (`upstream/main`), without depending on the fork being up to date.

1. Preconditions: `node scripts/session-start.mjs` without ERROR and showing "Contributor mode" (otherwise, `/setup`). Previous uncommitted work: finish it or ask what to do.
2. Ask the contributor for the contribution's mission:
   - **goal**: what changes for the player or for the project;
   - **includes** and **excludes**: the limit of what the branch delivers;
   - project **folders** they expect to change.
   A mission with more than one purpose (e.g. fixing the jump and creating a menu): propose splitting it into branches and stop until they choose one.
3. Propose the branch name and confirm it with them: `<type>/<description-in-kebab-case>`, with the type that describes the mission (`feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `assets`, `chore`), only lowercase unaccented letters, digits and hyphens, up to 50 characters. E.g. `fix/double-jump`, `feat/pause-menu`.
4. Create the branch: `node scripts/contribute.mjs --branch <name>`.
5. Fill in `docs/branches/<name>/mission.md` with the answers (Goal, Includes, Excludes, Folders). A protected file (list in `AGENTS.md`, **Contribution** section) only goes under "Authorized protected files" if the mission needs it; warn that the integrator will review it.
6. Commit: `docs(contribution): record the mission of branch <name>`.
7. Cleanup: list your branches already integrated into the original (`git branch --merged upstream/main`, except `main` and the current one) and offer to delete them: `git branch -d <branch>` and, in the fork, `git push origin --delete <branch>`. Ask first.
8. Answer with the branch, the mission in short and the next step (`/plan-task` for the first task).
