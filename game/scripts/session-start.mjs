// Session start context: Godot version and this machine's role in the collaboration.
// Runs in Claude Code's SessionStart hook (the output goes into the agent's context) and in the
// start workflow.
// Usage: node scripts/session-start.mjs   (exit 1 only when the Godot version is wrong)
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { loadEnv, projectRoot } from "./lib/common.mjs";
import { baseRef, branchDir, currentBranch, currentRole, missionFirstLine } from "./lib/collab.mjs";
import { checkGodotVersion } from "./lib/godot-version.mjs";

loadEnv();
const version = checkGodotVersion();
console.log(version.message);

const role = currentRole();
const branch = currentBranch();
if (role === "") {
    console.log("WARNING: this machine's role is not configured. Run /setup before working.");
} else if (role === "contributor") {
    if (branch === "" || branch === "main") {
        console.log("Contributor mode, but on main: do not change anything here. Create the task's branch with /contribute.");
    } else {
        const missionPath = join(projectRoot, branchDir(branch), "mission.md");
        const mission = existsSync(missionPath) ? readFileSync(missionPath, "utf8") : "";
        const goal = mission ? missionFirstLine(mission, "Goal") : "(mission missing: run /contribute)";
        console.log(`Contributor mode | branch: ${branch} | base: ${baseRef()}`);
        console.log(`Mission: ${goal}`);
        console.log(`Read ${branchDir(branch)}/mission.md before any task; what does not fit the mission goes to another branch.`);
    }
} else {
    console.log(`Owner mode | branch: ${branch || "(detached HEAD)"}`);
}
process.exit(version.ok ? 0 : 1);
