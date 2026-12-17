# Workflow: review code

1. Review the current diff (`git diff` and `git diff --staged`), the unpushed commits (`git diff origin/main...HEAD`) or the files given.
2. Compare with `docs/gdscript-conventions.md` and with the decisions in `docs/decisions/`.
3. Audit the touched flows (decision 0023): comments, duplication and dead code. Only in this command; `/finish` and `/integrate` use the categories below, but do not run this step.
   - Prepare: `node scripts/audit.mjs`. It picks the flows touched by the diff (each note in `docs/systems/` is a flow; scripts no note cites form the `no-system` group). With the `all` argument, use `--all`; with system names, `--flow <a,b>`. No flow: skip to step 4.
   - Review each listed flow with `.agents/workflows/audit-flow.md`. In Claude Code: one `flow-reviewer` subagent per flow, all in parallel, with the flow's name in the request. In other agents: follow the procedure yourself, one flow at a time.
   - Consolidate: merge findings repeated across flows and look in `.audit/index.md` for duplication between the reviewed flows. **Check each finding in the code before reporting it** and drop what is not confirmed.
   - Scripts without a note and cited files that do not exist, listed by the script, go into **Divergent comment** as an outdated system note.
4. Report separately in these categories, leaving out the empty ones:
   - **Mission** (only on a contributor branch or in `/integrate`: a commit or file that does not fit the mission in `docs/branches/<branch>/mission.md`)
   - **Real bugs**
   - **Divergent comment** (a `##` or `#` that no longer matches the code or that repeats the function's name; a note in `docs/systems/` that does not match the code. The check only guarantees that the `##` exists and that it was changed or confirmed when the function changed, not that it is right)
   - **Duplication** (functions with the same behavior, inside a flow or across flows)
   - **Dead code** (unused function, variable, signal or branch; function used only in tests)
   - Unhandled **edge cases**
   - **Performance**
   - **Robustness** (invalid data, missing nodes, corrupted saves)
   - **Responsibility and coupling** (a script with more than one responsibility, a game rule stuck to the node, a direct reference between siblings outside the exception of decision 0006, content variation in `if`/`match`; see `docs/gdscript-conventions.md`)
   - **Maintainability**
   - **Readability**
   - **Style preference** (opinionated, low priority)
5. For each item: file and line, the problem and the suggestion. Order by severity.
6. Do not change anything until the developer chooses what to apply.
