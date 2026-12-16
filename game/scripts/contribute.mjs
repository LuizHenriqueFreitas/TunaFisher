// Creates a contribution's branch from the original repository's main (contribute workflow).
// Usage:
//   node scripts/contribute.mjs                    interactive, without an AI agent: asks for the
//                                                 mission, creates the branch, fills in the mission
//                                                 and commits it
//   node scripts/contribute.mjs --branch <type>/<description>
//                                                 only creates the branch and the mission skeleton,
//                                                 which the agent fills in with the contributor
// The branch starts from upstream/main, without depending on the fork being up to date.
import { existsSync, mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { projectRoot as root, run } from "./lib/common.mjs";
import { ALLOWED_COMMITS, branchDir, branchNameError, currentRole, git } from "./lib/collab.mjs";
import { ask, askList, askRequired, choose, closeInput, confirm, slug } from "./lib/prompt.mjs";

function fail(message) {
    console.log(`ERROR: ${message}`);
    closeInput();
    process.exit(1);
}

/** Markdown list items, or the placeholder text when the list is empty. */
const bullets = (items, empty) => (items.length > 0 ? items.map((item) => `- ${item}`).join("\n") : `- ${empty}`);

/** Content of mission.md; without answers, the skeleton comes out with instructions in parentheses. */
function missionText(branch, answers = {}) {
    const { goal, includes = [], excludes = [], folders = [] } = answers;
    return `# Mission of branch ${branch}

One branch, one purpose: what does not fit this mission goes to another branch.

## Goal
${goal ?? "(one or two sentences: what changes for the player or for the project)"}

## Includes
${bullets(includes, "(what this branch delivers)")}

## Excludes
${bullets(excludes, "(what stays out, even if it looks related)")}

## Folders
${bullets(folders.map((folder) => `\`${folder}\``), "(project folders the branch should change, e.g. player/, test/unit/)")}

## Authorized protected files
- (none)

## Status
(updated at the end: what is done and what is left)

## Proposed decisions
- (none; each one in decisions/<title>.md in this folder, without a number)

## Validate by playing
- (updated at the end)
`;
}

/** Checks what must hold before creating any branch. */
function checkPreconditions() {
    if (currentRole(root) !== "contributor") {
        fail("this machine is not in the contributor role (run /setup or: node scripts/setup.mjs --role contributor). The owner creates a branch only to test something apart, by the Git rule in AGENTS.md.");
    }
    if (!git(["remote"], root).split(/\s+/).includes("upstream")) {
        fail("the upstream remote is missing (the original repository). Run: node scripts/setup.mjs --upstream <url-of-the-original-repository>");
    }
    // Compares content (git diff), not git status: files Godot rewrites with another line ending
    // show up in the status without any real change.
    if (run("git", ["diff", "--quiet", "HEAD"], { cwd: root }).status !== 0) {
        fail("there are uncommitted changes. Finish or stash the current work before starting another contribution.");
    }
}

/** Creates the branch from upstream/main and writes the mission (if it does not exist yet). */
function createBranch(branch, mission) {
    if (git(["rev-parse", "--verify", "--quiet", `refs/heads/${branch}`], root) !== "") {
        fail(`branch ${branch} already exists on this machine. To continue on it: git switch ${branch}`);
    }
    const fetched = run("git", ["fetch", "upstream"], { cwd: root });
    if (fetched.status !== 0) {
        fail(`could not fetch the original repository (git fetch upstream):\n${fetched.output.trim()}`);
    }
    const switched = run("git", ["switch", "--no-track", "-c", branch, "upstream/main"], { cwd: root });
    if (switched.status !== 0) {
        fail(`could not create the branch:\n${switched.output.trim()}`);
    }
    const dir = join(root, branchDir(branch));
    mkdirSync(dir, { recursive: true });
    const missionFile = join(dir, "mission.md");
    if (!existsSync(missionFile)) {
        writeFileSync(missionFile, mission, "utf8");
    }
    console.log(`OK: branch ${branch} created from upstream/main (${git(["rev-parse", "--short", "upstream/main"], root)})`);
    return missionFile;
}

const TYPES = [
    { value: "feat", label: "feat     new mechanic, scene or content" },
    { value: "fix", label: "fix      bug fix" },
    { value: "refactor", label: "refactor reorganizes the code without changing behavior" },
    { value: "perf", label: "perf     performance" },
    { value: "test", label: "test     tests only" },
    { value: "docs", label: "docs     documentation only" },
    { value: "assets", label: "assets   art, sound, fonts" },
    { value: "chore", label: "chore    project configuration" },
];

/** Mode without an agent: asks everything in the terminal and leaves the branch ready, with the mission committed. */
async function interactive() {
    checkPreconditions();
    console.log("New contribution. A branch has a single purpose: if it is two things, make two branches.\n");
    const type = await choose("What kind of change is it?", TYPES);
    let branch = "";
    for (;;) {
        const description = await askRequired("Describe the change in a few words (e.g. fix double jump)");
        branch = await ask("Branch name", `${type}/${slug(description)}`.slice(0, 50).replace(/-+$/, ""));
        const error = branchNameError(branch);
        if (error === "") {
            break;
        }
        console.log(`  Invalid name: ${error}`);
    }
    const goal = await askRequired("\nGoal: what changes for the player or for the project (one or two sentences)");
    const includes = await askList("\nWhat this branch delivers");
    const excludes = await askList("\nWhat stays out, even if it looks related");
    const folders = await askList("\nProject folders you expect to change (e.g. player/, test/unit/)");

    console.log(`\nBranch: ${branch} (accepted commits: ${ALLOWED_COMMITS[type].join(", ")})`);
    console.log(`Goal: ${goal}`);
    if (!(await confirm("Create the branch?"))) {
        fail("cancelled; nothing was created.");
    }
    const missionFile = createBranch(branch, missionText(branch, { goal, includes, excludes, folders }));
    run("git", ["add", missionFile], { cwd: root });
    const committed = run("git", ["commit", "-m", `docs(contribution): record the mission of branch ${branch}`], { cwd: root });
    if (committed.status !== 0) {
        fail(`the branch was created, but committing the mission failed:\n${committed.output.trim()}\nCheck the git identity (node scripts/setup.mjs) and commit ${branchDir(branch)}/mission.md.`);
    }
    console.log(`OK: mission recorded in ${branchDir(branch)}/mission.md`);

    // Old branches already integrated into the original: only suggests, never deletes on its own.
    const merged = git(["branch", "--merged", "upstream/main", "--format=%(refname:short)"], root)
        .split(/\r?\n/)
        .filter((name) => name !== "" && name !== "main" && name !== branch);
    if (merged.length > 0) {
        console.log("\nYour branches already integrated into the original project (you can delete them):");
        merged.forEach((name) => console.log(`  git branch -d ${name}   and   git push origin --delete ${name}`));
    }
    console.log("\nDone. Work in Godot, commit along the way and, when you finish, run: node scripts/finish-contributor.mjs");
    closeInput();
}

const args = process.argv.slice(2);
if (args.length === 0) {
    await interactive();
} else {
    const branchIndex = args.indexOf("--branch");
    const branch = branchIndex >= 0 ? (args[branchIndex + 1] ?? "") : "";
    if (branch === "") {
        fail("give the branch: node scripts/contribute.mjs --branch <type>/<description> (or run without arguments for the guided mode)");
    }
    const nameError = branchNameError(branch);
    if (nameError) {
        fail(`invalid name '${branch}': ${nameError}`);
    }
    checkPreconditions();
    createBranch(branch, missionText(branch));
    console.log(`OK: mission in ${branchDir(branch)}/mission.md — fill it in before the first commit`);
    closeInput();
}
