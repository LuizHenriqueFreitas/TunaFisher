# Workflow: end of session or task

1. Check the role and the state: `node scripts/session-start.mjs` and `git status -sb`.
   - **Owner on `main`**: follow every step.
   - **Owner on a branch created on request**: follow steps 1 to 4 and do not push (step 5 is only for `main`); say in the summary which branch the commits are on.
   - **Contributor** (always on the mission's branch): follow the steps with the differences marked "Contributor".
   - Changes from this session still uncommitted: commit the corresponding module (pattern in the **Git** section of `AGENTS.md`).
   - Changes that are not yours: do not include them; mention them in the summary.
2. Run the full check:
   `node scripts/check.mjs`
   If it fails, fix it in a commit of its own or report it. **With the check failing there is no push.**
3. Update the memory in `docs/`:
   - `status.md`: where we stopped, next step, blockers.
   - `architecture.md`, `systems/` and `decisions/`: whatever was left pending (normally they already went in the module's commit).
   Commit: `docs(status): <session summary>`.
   - **Contributor**: do not touch `status.md` or `decisions/`. Update `docs/branches/<branch>/mission.md` (Status, Proposed decisions, Validate by playing); each proposed decision lives in `docs/branches/<branch>/decisions/<title>.md`, without a number. Commit: `docs(contribution): update the mission status`.
4. Review the unpushed commits:
   - List them: `git log --oneline origin/main..HEAD` (without a remote: the commits of this session). **Contributor**: `git log --oneline upstream/main..HEAD`.
   - In each commit (`git show --stat <hash>`): message following the pattern, no co-author footer, scope consistent with the module, no improper file (`.godot/`, reports, secrets, binaries without a reason).
   - Whole diff (`git diff origin/main...HEAD`; contributor: `git diff upstream/main...HEAD`) through the categories of `review-code.md`.
   - **Contributor**: does everything fit the mission? What does not fit leaves this branch (it goes to another one) before the push.
   - A real bug or an improper file: fix it in a new commit and go back to step 2.
   - A message outside the pattern: fix it with `git commit --amend` if it is the last commit and not yet pushed; otherwise, mention it in the summary.
   - The other categories do not block the push: report them in the summary.
5. Push: `git push origin main` (the first time, `git push -u origin main`).
   - No `origin` remote: do not push; warn.
   - Rejected because the remote has new commits: `git pull --rebase=merges origin main` (keeps the `/integrate` merges). With a conflict, `git rebase --abort` and report. Without a conflict, run the full check again and repeat the push.
   - Never use `--force`.
   - **Contributor**: `git push -u origin <branch>` (your fork). Never push `main` or to `upstream`. Before that, `git fetch upstream`: if the original `main` moved ahead and the branch does not integrate cleanly with it (`git merge-tree --write-tree upstream/main HEAD` fails), run `git merge upstream/main -m "merge: update the branch with the original main"` on the branch, resolve it (what belongs to the mission prevails; in doubt, ask), run the check and only then push. Never rebase an already pushed commit.
6. Answer with:
   - A summary of the code changes (files and purpose).
   - The `docs/` files changed.
   - The commits pushed (short hash and title), or the reason for not pushing.
   - The review points that did not block the push.
   - What the developer should validate by playing (game feel, visuals).
   - **Contributor**: the pull request text, ready to paste: title `<type>(<scope>): <mission summary>`; body with Goal, what went in, Status, Proposed decisions and Validate by playing, taken from the mission. Say where to open it: on GitHub, the fork's page shows "Compare & pull request" for the pushed branch; the target is the original repository's `main`.
