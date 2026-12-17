# Workflow: plan a task

1. If the request is ambiguous, ask up to 3 objective questions before planning.
2. Read `docs/architecture.md`, the `docs/systems/` notes involved and the relevant decisions in `docs/decisions/`.
   - **Contributor**: read the branch's mission (`docs/branches/<branch>/mission.md`). A request that does not fit it: do not plan; warn and propose another branch (`/contribute`).
3. Present the plan:
   - **Goal**: what changes for the player.
   - **Files**: to create / change, with a one-line purpose each.
   - **Scenes, nodes and signals**: what goes into the tree and who connects to whom.
   - **Tests**: planned unit tests and, if any, the scene test.
   - **Steps**: a sequence of small steps, each one verifiable with `node scripts/check.mjs --fast`.
   - **Commits**: one per module, with the planned message following the pattern in `AGENTS.md`.
   - **Alternatives discarded**: at most 2, with the reason.
   - **Risks**: what may break or become hard to change later.
4. Stop and wait for approval. Do not write code before it.
