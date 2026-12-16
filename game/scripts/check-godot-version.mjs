// Checks the Godot version. Runs in Claude Code's session start hook and in the start workflow.
// Usage: node scripts/check-godot-version.mjs   (exit 0 = ok; 1 = problem)
import { loadEnv } from "./lib/common.mjs";
import { checkGodotVersion } from "./lib/godot-version.mjs";

loadEnv();
const { ok, message } = checkGodotVersion();
console.log(message);
process.exit(ok ? 0 : 1);
