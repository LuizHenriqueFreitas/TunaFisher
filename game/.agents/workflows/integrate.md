# Workflow: integrate a contribution

Only in the owner role, on `main`. Integrates a pull request (or a branch), reviewing code, mission and documentation. Do not use GitHub's merge button: the merge done here reconciles the project memory, and GitHub marks the pull request as merged when the push arrives.

Argument: the pull request number (`/integrate 42`) or `<remote-or-url> <branch>`.

1. Preconditions: owner role (`node scripts/session-start.mjs`); on `main` with a clean `git status`; `git fetch origin` and `git merge --ff-only origin/main`.
2. Fetch the branch **without switching to it** (its code has not been reviewed yet):
   - pull request: `git fetch origin pull/<N>/head:pr/<N>`;
   - remote or URL: `git fetch <remote-or-url> <branch>:pr/<branch-with-slashes-replaced-by-hyphens>`.
3. Analyze without running anything from the branch: `node scripts/integrate.mjs --analyze pr/<...>` (the script is the one on your `main`, not the branch's). Also read the whole diff (`git diff main...pr/<...>`) and review it through the categories of `review-code.md`, plus:
   - **mission**: does each commit and each file fit it? Something with another purpose is a reason to ask for it to go to another branch;
   - **infrastructure, `@tool` scripts and sensitive APIs** (the analysis lists each one): what changes and why. Anything that runs commands, accesses the network or touches files outside the project without a justification in the mission is a blocker;
   - **shared memory** (`docs/status.md`, numbered decisions): the contributor should not change it; the content goes to the reconciliation in step 6 or back to them;
   - **proposed decisions** (`docs/branches/<branch>/decisions/`): do they contradict `AGENTS.md`, the conventions or an accepted decision?
4. **Stop** and present the report: summary, problems by severity, infrastructure changed and your recommendation (integrate, request changes or refuse). Nothing from the branch runs before the developer's approval. Changes requested or refusal: draft the comment for the pull request, delete `pr/<...>` and end.
5. Approved: `git merge --no-ff --no-commit pr/<...>`.
   - Conflict: resolve it keeping the intent of both sides; if it involves a design decision, `git merge --abort` and ask.
   - Run the full check (`node scripts/check.mjs`) on the result. A failure caused by the branch: `git merge --abort` and send it back to the contributor. A small integration adjustment (e.g. the same input action on both sides) can be made here, with approval.
   - Commit: `merge(<scope>): integrate <branch> (#<N>)`, with the mission's goal in the body.
6. Reconcile the documentation in a commit of its own, `docs(<scope>): incorporate the documentation of <branch>`:
   - each decision in `docs/branches/<branch>/decisions/` becomes `docs/decisions/NNNN-<title>.md`, with the next free number and status "accepted"; update the references to it; if it replaces another one, mark the old one;
   - `docs/status.md`: incorporate the mission's Status and Validate by playing (what went in, what to validate, pending items);
   - `docs/architecture.md` and `docs/systems/`: check that they reflect the integrated code;
   - delete `docs/branches/<branch>/` with `git rm -r` and remove the empty folders left on disk (the mission stays in git history).
7. Run the full check again and `git push origin main`. The pull request then shows as merged on GitHub.
8. Cleanup: `git branch -D pr/<...>`.
9. Answer with: what went in, the numbered decisions, what to validate by playing and the merged pull request.
