// End of a contribution for those who work without an AI agent (equivalent to the contributor's /finish).
// Usage (from the project root): node scripts/finish-contributor.mjs
//
// Steps: checks role, branch and uncommitted work; updates the branch with the original main if
// it does not integrate cleanly; runs the full check; asks for the mission status, what to
// validate by playing and the proposed decisions, and commits them; pushes the branch to the fork
// (never --force) and shows the pull request's text and link. It can be run again as many times
// as needed.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { paint, projectRoot as root, run } from "./lib/common.mjs";
import { branchDir, branchNameError, currentBranch, currentRole, git } from "./lib/collab.mjs";
import { ask, askList, closeInput, confirm, slug } from "./lib/prompt.mjs";

function fail(message) {
    console.log(paint("red", `\nSTOPPED: ${message}`));
    closeInput();
    process.exit(1);
}

function title(text) {
    console.log(paint("cyan", `\n== ${text} ==`));
}

/** Text of a "## Title" section of the mission (without the title). */
function sectionBody(text, name) {
    const match = text.match(new RegExp(`(^|\\n)## ${name}\\r?\\n([\\s\\S]*?)(?=\\r?\\n## |$)`));
    return match ? match[2].trim() : "";
}

/** Replaces the body of a mission section, keeping the others. */
function replaceSection(text, name, body) {
    const pattern = new RegExp(`((?:^|\\n)## ${name}\\r?\\n)[\\s\\S]*?(?=\\r?\\n## |$)`);
    return pattern.test(text) ? text.replace(pattern, (_, head) => `${head}${body}\n`) : `${text.trimEnd()}\n\n## ${name}\n${body}\n`;
}

const isPlaceholder = (body) => body === "" || /^-?\s*\(/.test(body);
const bullets = (items) => items.map((item) => `- ${item}`).join("\n");

/** Owner and repository name from a GitHub URL (https or ssh), or null. */
function githubRepo(url) {
    const match = url.match(/github\.com[:/]([^/]+)\/([^/]+?)(?:\.git)?\/?$/);
    return match ? { owner: match[1], repo: match[2] } : null;
}

// 1. Role, branch and remotes
title("Branch and mission");
if (currentRole(root) !== "contributor") {
    fail("this machine is not in the contributor role. Run: node scripts/setup.mjs --role contributor");
}
const branch = currentBranch(root);
if (branch === "" || branch === "main") {
    fail("you are on main. Each contribution lives in a branch: run node scripts/contribute.mjs");
}
const nameError = branchNameError(branch);
if (nameError) {
    fail(`branch '${branch}' is outside the pattern: ${nameError}`);
}
const remotes = git(["remote"], root).split(/\s+/);
if (!remotes.includes("upstream")) {
    fail("the upstream remote is missing. Run: node scripts/setup.mjs --upstream <url-of-the-original-repository>");
}
if (!remotes.includes("origin")) {
    fail("the origin remote (your fork) is missing. Clone your fork or run: git remote add origin <url-of-your-fork>");
}
const missionFile = join(root, branchDir(branch), "mission.md");
if (!existsSync(missionFile)) {
    fail(`mission missing: ${branchDir(branch)}/mission.md. Every branch is born through node scripts/contribute.mjs.`);
}
console.log(`Branch: ${branch}`);

// 2. Uncommitted work: the script does not choose for you what goes in and with which message.
const top = git(["rev-parse", "--show-toplevel"], root);
if (run("git", ["rev-parse", "--verify", "--quiet", "MERGE_HEAD"], { cwd: top }).status === 0) {
    console.log(git(["-c", "core.quotepath=off", "status", "--short"], top));
    fail("a merge with the original main is in progress. Resolve the conflicts (files marked UU or AA above), run git add <files> and git commit --no-edit, and then run this script again. To give up: git merge --abort");
}
const pending = git(["-c", "core.quotepath=off", "status", "--short"], top);
const hasDiff = run("git", ["diff", "--quiet", "HEAD"], { cwd: top }).status !== 0;
const untracked = git(["ls-files", "--others", "--exclude-standard"], top) !== "";
if (hasDiff || untracked) {
    console.log(pending);
    fail("there are uncommitted changes (list above). Commit them (see 'Commits' in the guide CONTRIBUTING-WITHOUT-AI-WINDOWS.md or CONTRIBUTING-WITHOUT-AI-LINUX.md) or discard them, and run this script again.");
}
console.log("No pending changes.");

// 3. Original main: if it moved ahead and does not integrate cleanly with the branch, the merge is done here.
title("Update with the original main");
const fetched = run("git", ["fetch", "upstream"], { cwd: root });
if (fetched.status !== 0) {
    fail(`could not fetch the original repository (git fetch upstream):\n${fetched.output.trim()}`);
}
// merge-tree --write-tree simulates the merge without touching the files: 0 = clean, 1 = conflict.
// Any other code = git older than 2.38 (e.g. Ubuntu 22.04), without that option: merges directly.
const simulated = run("git", ["merge-tree", "--write-tree", "upstream/main", "HEAD"], { cwd: root }).status;
if (run("git", ["merge-base", "--is-ancestor", "upstream/main", "HEAD"], { cwd: root }).status === 0) {
    console.log("The branch already contains the original main.");
} else if (simulated === 0) {
    console.log("The original main moved ahead, but it integrates with the branch without conflict: nothing to do.");
} else {
    console.log(simulated === 1
        ? "The original main moved ahead and conflicts with the branch. Bringing its changes here..."
        : "The original main moved ahead (this git is older than 2.38 and does not simulate the merge). Bringing its changes here...");
    const merged = run("git", ["merge", "upstream/main", "-m", "merge: update the branch with the original main"], { cwd: root });
    if (merged.status !== 0) {
        console.log(merged.output.trim());
        fail([
            "the merge stopped in a conflict. To resolve it:",
            "  1. open the files marked as conflicting (in VS Code: Source Control tab, 'Merge Changes');",
            "  2. in each hunk, keep what your mission needs without undoing what came from main;",
            "  3. git add <files>  and then  git commit --no-edit",
            "  4. run this script again.",
            "To give up and go back to how it was: git merge --abort",
        ].join("\n"));
    }
    console.log("Merge done without conflict.");
}

// 4. Full check
title("Full check");
const check = run(process.execPath, ["scripts/check.mjs"], { cwd: root, inherit: true });
if (check.status !== 0) {
    fail("the check failed (reason above). Fix it, commit the fix and run this script again. Without a passing check there is no push.");
}
// The check's import generates the .uid files of new scripts: if any showed up, it has to go in the commit.
if (run("git", ["diff", "--quiet", "HEAD"], { cwd: top }).status !== 0 || git(["ls-files", "--others", "--exclude-standard"], top) !== "") {
    console.log(git(["-c", "core.quotepath=off", "status", "--short"], top));
    fail(`the check generated or changed files (list above; usually the .uid files of new scripts). Commit them with your branch's type (e.g. git add . and git commit -m \"${branch.split("/")[0]}: add the uid files of the new scripts\") and run this script again.`);
}

// 5. Mission: status, validate by playing and proposed decisions
title("Mission");
let mission = readFileSync(missionFile, "utf8");
const currentState = sectionBody(mission, "Status");
const currentPlaytest = sectionBody(mission, "Validate by playing");
if (!isPlaceholder(currentState)) {
    console.log(`Recorded status:\n${currentState}\n`);
}
let state = await askList("Status: what is done and what is still left" + (isPlaceholder(currentState) ? "" : " (empty keeps the recorded one)"));
while (state.length === 0 && isPlaceholder(currentState)) {
    console.log("  (describe the status in at least one item: it is what the owner reads first)");
    state = await askList("Status");
}
if (state.length > 0) {
    mission = replaceSection(mission, "Status", bullets(state));
}
if (!isPlaceholder(currentPlaytest)) {
    console.log(`\nValidate by playing, recorded:\n${currentPlaytest}`);
}
const playtest = await askList("\nWhat the owner should test by playing (feel, visuals, a step by step)" + (isPlaceholder(currentPlaytest) ? "" : " (empty keeps it)"));
if (playtest.length > 0) {
    mission = replaceSection(mission, "Validate by playing", bullets(playtest));
}

console.log("\nProposed decisions: design choices the owner should record (e.g. 'enemies use a state machine'). None? Just press Enter.");
const decisions = [];
const decisionDir = join(root, branchDir(branch), "decisions");
for (;;) {
    const name = await ask("Decision title (empty ends)");
    if (name === "") {
        break;
    }
    const context = await ask("  Context: which problem led to it");
    const choice = await ask("  Choice: what was decided");
    const alternatives = await ask("  Alternatives discarded (optional)");
    mkdirSync(decisionDir, { recursive: true });
    const file = `${slug(name)}.md`;
    writeFileSync(join(decisionDir, file), `# ${name}

- **Status**: proposed by branch \`${branch}\` (the number is given at integration)

## Context
${context || "(not given)"}

## Decision
${choice || "(not given)"}

## Alternatives discarded
${alternatives || "(none recorded)"}
`, "utf8");
    decisions.push(`\`decisions/${file}\`: ${name}`);
}
if (decisions.length > 0) {
    const registered = sectionBody(mission, "Proposed decisions");
    const kept = isPlaceholder(registered) ? "" : `${registered}\n`;
    mission = replaceSection(mission, "Proposed decisions", `${kept}${bullets(decisions)}`);
}

writeFileSync(missionFile, mission, "utf8");
run("git", ["add", branchDir(branch)], { cwd: root });
if (run("git", ["diff", "--cached", "--quiet"], { cwd: root }).status !== 0) {
    const committed = run("git", ["commit", "-m", "docs(contribution): update the mission status"], { cwd: root });
    if (committed.status !== 0) {
        fail(`could not commit the mission:\n${committed.output.trim()}`);
    }
    console.log("OK: mission updated (commit docs(contribution): update the mission status)");
} else {
    console.log("Mission unchanged.");
}

// 6. What will be pushed
title("Branch commits");
const commits = git(["log", "--oneline", "--no-decorate", "upstream/main..HEAD"], root);
console.log(commits || "(none)");
const coauthored = git(["log", "--format=%h", "--grep=Co-Authored-By", "-i", "upstream/main..HEAD"], root);
if (coauthored !== "") {
    console.log(paint("yellow", `WARNING: commit with a Co-Authored-By footer (${coauthored.split(/\s+/).join(", ")}); the project does not use that footer.`));
}

// 7. Push to the fork
title("Push to your fork");
if (!(await confirm(`Push branch ${branch} to your fork (origin)?`))) {
    fail("push cancelled. The commits stay on this machine only; run the script again when you want to push.");
}
const pushed = run("git", ["push", "-u", "origin", branch], { cwd: root });
console.log(pushed.output.trim());
if (pushed.status !== 0) {
    fail("the push was rejected. If the fork's branch has commits this machine does not have (pushed from another computer), run git pull origin " + branch + " and this script again. Never use --force.");
}

// 8. Pull request
title("Pull request");
mission = readFileSync(missionFile, "utf8");
const type = branch.split("/")[0];
const defaultTitle = `${type}: ${branch.split("/")[1].replaceAll("-", " ")}`;
const prTitle = await ask("Pull request title in the <type>(<scope>): <summary> pattern", defaultTitle);
const section = (name) => sectionBody(mission, name) || "-";
const body = `## Goal
${section("Goal")}

## What went in
${git(["log", "--oneline", "--no-decorate", "--no-merges", "upstream/main..HEAD"], root).split(/\r?\n/).filter(Boolean).map((line) => `- ${line}`).join("\n")}

## Status
${section("Status")}

## Proposed decisions
${section("Proposed decisions")}

## Validate by playing
${section("Validate by playing")}
`;
const prFile = join(top, ".git", "PULL_REQUEST.md");
writeFileSync(prFile, `${prTitle}\n\n${body}`, "utf8");
console.log(`\nTitle:\n${prTitle}\n\nDescription:\n${body}`);
console.log(paint("gray", `(the same text was saved in ${prFile}, outside the repository)`));

const fork = githubRepo(git(["remote", "get-url", "origin"], root));
const upstream = githubRepo(git(["remote", "get-url", "upstream"], root));
if (fork && upstream) {
    const head = fork.repo === upstream.repo ? `${fork.owner}:${branch}` : `${fork.owner}:${fork.repo}:${branch}`;
    console.log(`\nOpen the pull request (target: main of the original repository) and paste the title and description:`);
    console.log(`https://github.com/${upstream.owner}/${upstream.repo}/compare/main...${head}?expand=1`);
} else {
    console.log("\nOpen the pull request on GitHub: your fork's page shows 'Compare & pull request' for this branch; the target is the original repository's main.");
}
console.log(paint("green", "\nFINISH OK. After you open the pull request, GitHub's CI runs the check and the owner reviews it."));
console.log("More work on this same mission? Keep going on the branch and run this script again: the pull request updates itself.");
closeInput();
