# 0022 — `##` on every game function

- **Date**: 2026-11
- **Status**: accepted (supersedes the rule in `docs/gdscript-conventions.md` that asked for `##` only on classes and public methods)

## Context
The developer reads and reviews all the code. Until now `##` appeared only on classes and on part of the public methods: 292 of the game's 420 functions had no documentation, and a loose `#` above some of them does not show up in the editor's help. Whoever reviewed needed to read the body to know the contract.

A `##` only helps if it keeps up with the function: when the body changes and the text stays as it was, the documentation starts to lie. The `godot-template` (its decision 0011) solved both problems with a check step, and this project brings the same tools (`scripts/lib/docs.mjs`, `scripts/check-doc-review.mjs`).

## Decision
- **Every game function has `##` on the line right above it**, public or private, virtual or signal handler. Left out are `test/` (the tests already describe themselves by the name `test_<behavior>`), `addons/` and `.godot/`.
- The `##` is one line with the contract: what the function does or guarantees, in the present tense, without repeating the name. A non-obvious rule, a side effect or the value returned in edge cases go on more lines. `#` stays for the **why** (design rule, bug workaround, non-obvious value) and lives inside the body.
- **A changed function has its `##` reviewed.** The check compares against `HEAD`: if the signature or the body changed and the `##` did not, it fails and lists the function. Whoever changed it updates the text or, if it is still correct, confirms with `node scripts/check-doc-review.mjs --reviewed "file::function"`. The confirmation holds for that body (a hash in `.doc-review`, ignored by git); touching the function again invalidates it.
- The step is turned on by `functionDocs` in `scripts/check.config.json`, after the migration of the existing functions has been finished, system by system.

## Alternatives discarded
- **`##` only on public methods** (the old rule): the handlers and the private functions concentrate the scene logic, and that is where the review most needs the contract.
- **Generating the text by script from the function's name**: produces "Updates the health", which repeats the code and passes the check without helping whoever reads it.

## Consequences
A new or changed function costs one more line, and the check fails the forgotten one. Reviewing the `##` of changed functions may ask for `--reviewed` on small changes; that is on purpose. The text of the 292 migrated functions was written by reading each one's body and should be fixed like any code, in the diff, when it is inaccurate. New `.gd` files need to be born with the `##`.
