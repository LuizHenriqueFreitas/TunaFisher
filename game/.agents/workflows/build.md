# Workflow: build

Generates the release builds and the delivery zips. Only for the owner; it does not change code or commit.

1. Confirm Godot: `node scripts/session-start.mjs`. If it reports ERROR, stop and warn.
2. Targets: without an argument, all three (`windows`, `linux`, `macos`). If the request names platforms, pass only those.
3. Run `node scripts/build.mjs [targets]` (it takes about 1 minute).
4. Answer with the path of each zip (`../dist/release/TerrorMonthGame-<platform>.zip`) and its size. A target that fails: show the script's error; a missing template error is solved in Editor > Manage Export Templates.
5. Remind them that the builds have not been played, and that on Windows the Linux zip may need `chmod +x` on the binary.
