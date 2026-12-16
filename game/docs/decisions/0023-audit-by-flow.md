# 0023 — Audit of comments, duplication and dead code by flow

- **Date**: 2026-11
- **Status**: accepted

## Context
0022 guarantees through the check that every function has `##` and that it is reviewed when the function changes, but not that it is right; the consistency was left to the review. `/review-code` only looked at the diff, so a `##` that went wrong in an old commit was no longer seen.

A wrong comment is the most expensive defect for whoever works with agents: the agent reads the `##`, trusts it, does not recognize the function that already does what it needs and writes another one just like it. The duplication is born from the comment, and dead code shows up when one of the two stops being called.

## Decision
- `/review-code` gains an audit step (`.agents/workflows/review-code.md`), only there: `/finish` and `/integrate` do not run it.
- A flow is a note in `docs/systems/` with the files it cites between backticks and the scripts of the cited scenes. Scripts no note cites form the `no-system` group, and that is already a finding: the note is out of date.
- `scripts/audit.mjs` prepares the audit without judging anything: the flow → scripts map, the index of all the game's functions (signature and `##`) and the dead code candidates (a function with no reference by name in `.gd`, `.tscn` and `.tres`, outside comments, or referenced only in tests). Output in `.audit/`, ignored by git.
- By default, only the flows touched by the diff (local changes, new files and unpushed commits). `/review-code all` audits the whole game.
- Each flow is reviewed through `.agents/workflows/audit-flow.md`. In Claude Code, one `flow-reviewer` subagent (Haiku, high effort, read-only) per flow, in parallel. In the other agents, the agent itself follows the procedure, one flow at a time (decision 0003).
- The main agent consolidates: merges repeated findings, looks for duplication between flows in the index and checks each finding in the code before reporting. Nothing is changed until the developer chooses.

## Alternatives discarded
- **Auditing the whole game on every `/review-code`**: a cost proportional to the game's size on every review, almost always to reread code that did not change.
- **Only the subagent, without the script**: a reviewer who sees one flow does not know whether a function is called from another system, from a signal connected in the scene or through `call("name")`, nor does it know the outside functions to find duplication.
- **Only the script**: counting references finds dead code, but does not compare the comment's meaning with the body.
- **Reviewers with a larger model**: each flow is a local reading of a few scripts; the higher cost does not pay off, and the main agent already checks each finding.
- **Game flows described separately (e.g. "start of the night → end")**: one more document to maintain; the system notes already list the components and need to be current anyway.

## Consequences
The `##` and the system notes start being checked against the code whenever the system changes, and the index shows the reviewer the functions of the whole game. This is not the `multiagente` workflow removed by 0017: the reviewers only read, without a branch, worktree or commit. The **Components** section of the notes needs to cite the paths of the scripts and scenes, otherwise they fall into `no-system`. Counting by name does not distinguish functions with the same name in different classes: a name used anywhere counts for all of them, so the script may let dead code through, but it only marks as dead something that is used when the name is built at runtime (e.g. `call("_on_" + action)`).
