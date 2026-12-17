// Analysis of a received branch before integrating it (integrate workflow). Only reads git: it
// does not check out or run anything from the branch, because its code has not been reviewed yet.
// Usage: node scripts/integrate.mjs --analyze <ref> [--base main]
//   <ref> is the local branch fetched from the pull request (e.g. pr/42).
import { projectRoot as root } from "./lib/common.mjs";
import { ALLOWED_COMMITS, COMMIT_PATTERN, branchNameError, git } from "./lib/collab.mjs";

const args = process.argv.slice(2);
const refIndex = args.indexOf("--analyze");
const ref = refIndex >= 0 ? args[refIndex + 1] ?? "" : "";
const baseIndex = args.indexOf("--base");
const base = baseIndex >= 0 ? args[baseIndex + 1] : "main";
if (ref === "") {
    console.log("Usage: node scripts/integrate.mjs --analyze <ref> [--base main]");
    process.exit(1);
}
const mergeBase = git(["merge-base", base, ref], root);
if (mergeBase === "") {
    console.log(`ERROR: no common base found between ${base} and ${ref}.`);
    process.exit(1);
}

const prefix = git(["rev-parse", "--show-prefix"], root);
const top = git(["rev-parse", "--show-toplevel"], root);
const show = (path) => git(["show", `${ref}:${path}`], top);
const changed = git(["-c", "core.quotepath=off", "diff", "--name-status", mergeBase, ref], top)
    .split(/\r?\n/)
    .filter(Boolean)
    .map((line) => {
        const [status, ...paths] = line.split("\t");
        return { status: status[0], path: paths.at(-1) };
    });

// Classification. "Infrastructure" runs on the integrator's machine (check, hooks, editor, MCP).
const INFRA = /^(scripts\/|\.claude\/|\.gemini\/|\.agents\/|addons\/|\.mcp\.json$|project\.godot$|AGENTS\.md$|CLAUDE\.md$|GEMINI\.md$|requirements\.txt$|\.gitignore$|\.editorconfig$)/;
const SHARED_MEMORY = /^(docs\/status\.md$|docs\/decisions\/)/;
const SENSITIVE = /OS\.(execute|execute_with_pipe|create_process|create_instance|shell_open|shell_show_in_file_manager|kill|move_to_trash)\b|HTTPRequest|HTTPClient|StreamPeerTCP|TCPServer|PacketPeerUDP|WebSocketPeer|ENetMultiplayerPeer|JavaScriptBridge|(FileAccess|DirAccess)\.\w+\(\s*"(?!res:\/\/|user:\/\/)/;
const groups = { infra: [], memory: [], branch: [], docs: [], content: [] };
const toolScripts = [];
const sensitive = [];
let missionPath = "";
for (const file of changed) {
    const inProject = file.path.startsWith(prefix);
    const path = inProject ? file.path.slice(prefix.length) : `../${file.path}`;
    const entry = `${file.status} ${path}`;
    if (!inProject) {
        (file.path.startsWith("notes/") ? groups.docs : groups.infra).push(entry);
    } else if (INFRA.test(path)) {
        groups.infra.push(entry);
    } else if (SHARED_MEMORY.test(path)) {
        groups.memory.push(entry);
    } else if (path.startsWith("docs/branches/")) {
        groups.branch.push(entry);
        if (path.endsWith("/mission.md") && file.status !== "D") {
            missionPath = file.path;
        }
    } else if (path.startsWith("docs/")) {
        groups.docs.push(entry);
    } else {
        groups.content.push(entry);
    }
    // @tool scripts run inside the editor as soon as the project is opened.
    if (inProject && path.endsWith(".gd") && file.status !== "D" && /^@tool\b/m.test(show(file.path))) {
        toolScripts.push(path);
    }
    // APIs that run programs, access the network or touch files outside the project, in the
    // added lines: a game almost never needs them, and they deserve a justification.
    if (inProject && path.endsWith(".gd") && file.status !== "D") {
        const added = git(["diff", "-U0", mergeBase, ref, "--", file.path], top)
            .split(/\r?\n/)
            .filter((line) => line.startsWith("+") && !line.startsWith("+++"));
        for (const line of added) {
            if (SENSITIVE.test(line)) {
                sensitive.push(`${path}: ${line.slice(1).trim()}`);
            }
        }
    }
}

const branch = missionPath.replace(`${prefix}docs/branches/`, "").replace(/\/mission\.md$/, "");
const commits = git(["log", "--no-merges", "--format=%h %s", `${mergeBase}..${ref}`], top).split(/\r?\n/).filter(Boolean);
const allowed = ALLOWED_COMMITS[branch.split("/")[0]] ?? [];

const out = [];
const section = (title, items) => {
    out.push(`\n## ${title} (${items.length})`);
    items.forEach((item) => out.push(`  ${item}`));
};
out.push(`# Analysis of ${ref} against ${base} (common base ${mergeBase.slice(0, 8)})`);
out.push(branch
    ? `Branch by its mission: ${branch}${branchNameError(branch) ? " — ATTENTION: name outside the pattern" : ""}`
    : "ATTENTION: mission not found (docs/branches/<branch>/mission.md); the branch did not go through /contribute.");
section("Commits", commits.map((line) => {
    const type = line.split(" ").slice(1).join(" ").match(COMMIT_PATTERN)?.[1];
    const flag = !type ? "  <- outside the pattern" : branch && !allowed.includes(type) ? `  <- type does not fit ${branch.split("/")[0]}/` : "";
    return `${line}${flag}`;
}));
section("ATTENTION: infrastructure (runs on your machine; review the diff below before running anything)", groups.infra);
section("ATTENTION: @tool scripts (run in the editor when the project is opened)", toolScripts);
section("ATTENTION: sensitive APIs in new lines (programs, network, files outside the project)", sensitive);
section("ATTENTION: shared memory changed (the contributor should not)", groups.memory);
section("Branch folder (mission and proposed decisions)", groups.branch);
section("Documentation", groups.docs);
section("Code and content", groups.content);
if (missionPath) {
    out.push("\n## Mission");
    out.push(show(missionPath));
}
for (const entry of groups.infra) {
    const path = entry.slice(2).replace(/^\.\.\//, "");
    const full = entry.slice(2).startsWith("../") ? path : `${prefix}${path}`;
    out.push(`\n## Infrastructure diff: ${entry.slice(2)}`);
    out.push(git(["-c", "core.quotepath=off", "diff", mergeBase, ref, "--", full], top) || "(no text diff)");
}
console.log(out.join("\n"));
