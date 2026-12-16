// Prepares the audit of comments, duplication and dead code by flow (decision 0023). It judges
// nothing: it builds the flow -> scripts map from the notes in docs/systems/, the index of every
// game function and the dead code candidates, for the reviewers of the audit step of
// .agents/workflows/review-code.md to read.
//
// Usage: node scripts/audit.mjs                        flows touched by the diff
//        node scripts/audit.mjs --all                  every flow
//        node scripts/audit.mjs --flow fishing,combat  chosen flows
// Output in .audit/ (ignored by git): index.md and flows/<flow>.md.
import { existsSync, mkdirSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { projectRoot, readLines, run, toProjectPath } from "./lib/common.mjs";

const root = projectRoot;
const OUT_DIR = ".audit";
const SYSTEMS_DIR = "docs/systems";
const ORPHANS = "no-system";
// Scripts without a note per group in --all, so no reviewer gets the whole game.
const ORPHAN_GROUP_SIZE = 12;
const FUNC_PATTERN = /^(\s*)(?:static\s+)?func\s+(\w+)/;
const DOC_PATTERN = /^\s*##/;
const CITED_PATTERN = /`(?:res:\/\/)?([^`\s]+\.(?:gd|tscn|tres))`/g;
const NAME_PATTERN = /[A-Za-z_]\w*/g;
// Called by the engine, never by game code: they do not count as dead code candidates.
const ENGINE_CALLBACKS = new Set([
    "_init", "_static_init", "_ready", "_enter_tree", "_exit_tree", "_process", "_physics_process",
    "_input", "_unhandled_input", "_unhandled_key_input", "_shortcut_input", "_gui_input",
    "_notification", "_draw", "_to_string", "_get", "_set", "_get_property_list",
    "_validate_property", "_property_can_revert", "_property_get_revert",
    "_get_configuration_warnings", "_integrate_forces", "_can_drop_data", "_drop_data",
    "_get_drag_data", "_make_custom_tooltip", "_has_point", "_get_minimum_size", "_run",
    "_iter_init", "_iter_next", "_iter_get",
]);

function fail(message) {
    console.log(`ERROR: ${message}`);
    process.exit(1);
}

/** Files with one of the extensions, relative to the root, without addons/ or hidden folders. */
function listFiles(extensions) {
    const result = [];
    const walk = (dir) => {
        for (const entry of readdirSync(dir, { withFileTypes: true })) {
            if (entry.name.startsWith(".")) {
                continue;
            }
            const full = join(dir, entry.name);
            if (entry.isDirectory()) {
                if (entry.name !== "addons") {
                    walk(full);
                }
            } else if (extensions.some((ext) => entry.name.endsWith(ext))) {
                result.push(toProjectPath(full, root));
            }
        }
    };
    walk(root);
    return result.sort();
}

/** The line without the `#` comment, keeping strings (call("name") is a reference). */
function codeOf(line) {
    let quote = null;
    for (let i = 0; i < line.length; i++) {
        const char = line[i];
        if (quote) {
            if (char === "\\") {
                i++;
            } else if (char === quote) {
                quote = null;
            }
        } else if (char === '"' || char === "'") {
            quote = char;
        } else if (char === "#") {
            return line.slice(0, i);
        }
    }
    return line;
}

const indentOf = (line) => line.length - line.trimStart().length;

/** Functions of a script: name, line, signature and the ## on one line. */
function functionsOf(path) {
    const lines = readLines(join(root, path));
    const result = [];
    lines.forEach((line, i) => {
        const match = line.match(FUNC_PATTERN);
        if (!match) {
            return;
        }
        const signature = [line.trim()];
        for (let j = i + 1; j < lines.length && !signature.at(-1).endsWith(":"); j++) {
            signature.push(lines[j].trim());
        }
        let docStart = i;
        while (docStart > 0 && DOC_PATTERN.test(lines[docStart - 1]) && indentOf(lines[docStart - 1]) === indentOf(line)) {
            docStart--;
        }
        const doc = lines
            .slice(docStart, i)
            .map((docLine) => docLine.trim().replace(/^##\s?/, ""))
            .join(" ")
            .trim();
        result.push({
            path,
            name: match[2],
            line: i + 1,
            signature: signature.join(" ").replace(/:$/, ""),
            doc: doc.length > 200 ? `${doc.slice(0, 197)}...` : doc,
        });
    });
    return result;
}

/** Where each name appears outside its own definition: name -> list of files (with repeats). */
function referencesOf(names, files) {
    const refs = new Map([...names].map((name) => [name, []]));
    for (const path of files) {
        const isScript = path.endsWith(".gd");
        for (const raw of readLines(join(root, path))) {
            let code = isScript ? codeOf(raw) : raw;
            // The definition is not a reference to itself.
            code = code.replace(FUNC_PATTERN, "$1");
            for (const token of code.match(NAME_PATTERN) ?? []) {
                refs.get(token)?.push(path);
            }
        }
    }
    return refs;
}

/** Expands `folder/{a,b}.tres` into `folder/a.tres` and `folder/b.tres`. */
function expandBraces(token) {
    const match = token.match(/^(.*)\{([^}]+)\}(.*)$/);
    if (!match) {
        return [token];
    }
    return match[2].split(",").map((part) => `${match[1]}${part.trim()}${match[3]}`);
}

/** Scripts linked to a scene or resource by ext_resource. */
function scriptsOfResource(path) {
    const result = [];
    for (const line of readLines(join(root, path))) {
        if (line.startsWith("[ext_resource") && line.includes('type="Script"')) {
            const match = line.match(/path="res:\/\/([^"]+\.gd)"/);
            if (match) {
                result.push(match[1]);
            }
        }
    }
    return result;
}

/**
 * Reads the system notes. Each note is a flow; its members are the files cited between
 * backticks (full path or just the end, e.g. `bobber.gd`) and the scripts of the cited scenes.
 */
function readSystems(allFiles) {
    const systems = new Map();
    const broken = [];
    const dir = join(root, SYSTEMS_DIR);
    if (!existsSync(dir)) {
        return { systems, broken };
    }
    for (const entry of readdirSync(dir).sort()) {
        if (!entry.endsWith(".md") || entry === "README.md") {
            continue;
        }
        const note = `${SYSTEMS_DIR}/${entry}`;
        const members = new Set();
        const text = readLines(join(root, note)).join("\n");
        for (const match of text.matchAll(CITED_PATTERN)) {
            for (const token of expandBraces(match[1])) {
                // Patterns like `<enemy>.tres`, `*_animations.tres` or `level_0N.tscn` describe a
                // family of files; real names are always lowercase snake_case.
                if (/[<>*]/.test(token) || /[A-Z]/.test(token.split("/").at(-1))) {
                    continue;
                }
                const found = allFiles.includes(token) ? [token] : allFiles.filter((file) => file.endsWith(`/${token}`));
                if (found.length === 0) {
                    broken.push({ note, token });
                }
                found.forEach((file) => members.add(file));
            }
        }
        for (const file of [...members]) {
            if (!file.endsWith(".gd")) {
                scriptsOfResource(file).forEach((script) => members.add(script));
            }
        }
        systems.set(entry.replace(/\.md$/, ""), { note, members });
    }
    return { systems, broken };
}

/** Files touched by the diff: local changes, new files and commits not yet pushed. */
function changedFiles() {
    const commands = [
        ["-c", "core.quotepath=off", "diff", "--name-only", "--relative", "HEAD"],
        ["-c", "core.quotepath=off", "ls-files", "--others", "--exclude-standard"],
    ];
    // A contributor compares with the original main; the owner, with their own main on the remote.
    for (const base of ["upstream/main", "origin/main"]) {
        if (run("git", ["rev-parse", "--verify", "--quiet", base], { cwd: root }).status === 0) {
            commands.push(["-c", "core.quotepath=off", "diff", "--name-only", "--relative", `${base}...HEAD`]);
            break;
        }
    }
    const result = new Set();
    for (const args of commands) {
        const { status, output } = run("git", args, { cwd: root });
        if (status !== 0) {
            continue;
        }
        output
            .split(/\r?\n/)
            .map((path) => path.trim())
            .filter((path) => path !== "")
            .forEach((path) => result.add(path));
    }
    return result;
}

// ---- Arguments

const args = process.argv.slice(2);
let mode = "diff";
let requested = [];
for (let i = 0; i < args.length; i++) {
    if (args[i] === "--all") {
        mode = "all";
    } else if (args[i] === "--flow" && i + 1 < args.length) {
        mode = "flow";
        requested = args[++i].split(",").map((name) => name.trim()).filter((name) => name !== "");
    } else {
        fail(`unknown argument: ${args[i]}`);
    }
}

// ---- Map, index and references

const allFiles = listFiles([".gd", ".tscn", ".tres"]);
// scripts/ holds the project's tools (parse_check.gd), not game code.
const gameScripts = allFiles.filter((file) => file.endsWith(".gd") && !file.startsWith("test/") && !file.startsWith("scripts/"));
const { systems, broken } = readSystems(allFiles);
for (const system of systems.values()) {
    system.scripts = [...system.members].filter((file) => file.endsWith(".gd") && !file.startsWith("test/")).sort();
}
const flowsOfScript = new Map(gameScripts.map((script) => [script, []]));
for (const [name, system] of systems) {
    system.scripts.forEach((script) => flowsOfScript.get(script)?.push(name));
}
const orphans = gameScripts.filter((script) => flowsOfScript.get(script).length === 0);

const functions = gameScripts.flatMap(functionsOf);
const refs = referencesOf(new Set(functions.map((fn) => fn.name)), allFiles);
const deadCandidates = new Map();
for (const fn of functions) {
    if (ENGINE_CALLBACKS.has(fn.name)) {
        continue;
    }
    const where = refs.get(fn.name);
    const outsideTests = where.filter((file) => !file.startsWith("test/"));
    let reason = null;
    if (where.length === 0) {
        reason = "no reference outside the definition";
    } else if (outsideTests.length === 0) {
        reason = `referenced only in tests (${[...new Set(where)].join(", ")})`;
    }
    if (reason) {
        deadCandidates.set(`${fn.path}::${fn.name}`, { ...fn, reason });
    }
}

// ---- Chosen flows

const selected = new Map();
const addOrphanGroups = (scripts) => {
    if (scripts.length === 0) {
        return;
    }
    // Groups of the same size: 15 scripts become 8 + 7, not 12 + 3.
    const groups = Math.ceil(scripts.length / ORPHAN_GROUP_SIZE);
    const size = Math.ceil(scripts.length / groups);
    for (let g = 0; g < groups; g++) {
        const name = groups === 1 ? ORPHANS : `${ORPHANS}-${g + 1}`;
        selected.set(name, { note: null, scripts: scripts.slice(g * size, (g + 1) * size) });
    }
};
if (mode === "all") {
    systems.forEach((system, name) => selected.set(name, system));
    addOrphanGroups(orphans);
} else if (mode === "flow") {
    for (const name of requested) {
        if (!systems.has(name)) {
            fail(`unknown flow: ${name}. Flows: ${[...systems.keys()].join(", ")}`);
        }
        selected.set(name, systems.get(name));
    }
} else {
    const changed = changedFiles();
    for (const [name, system] of systems) {
        const touched = changed.has(system.note) || [...system.members].some((file) => changed.has(file));
        if (touched) {
            selected.set(name, system);
        }
    }
    addOrphanGroups(orphans.filter((script) => changed.has(script)));
}

// ---- Output

rmSync(join(root, OUT_DIR), { recursive: true, force: true });
mkdirSync(join(root, OUT_DIR, "flows"), { recursive: true });

const index = [
    "# Function index",
    "",
    "Every game function (outside `test/` and `addons/`): line, signature and the `##` on one line.",
    "Generated by `node scripts/audit.mjs`; do not edit.",
];
// Map.groupBy only exists from Node 21 on; the project accepts 18.
const byScript = new Map();
for (const fn of functions) {
    if (!byScript.has(fn.path)) {
        byScript.set(fn.path, []);
    }
    byScript.get(fn.path).push(fn);
}
for (const script of gameScripts) {
    const flows = flowsOfScript.get(script);
    index.push("", `## ${script} (flows: ${flows.length > 0 ? flows.join(", ") : ORPHANS})`);
    for (const fn of byScript.get(script) ?? []) {
        index.push(`- ${fn.line} \`${fn.signature}\` — ${fn.doc || "(no ##)"}`);
    }
}
writeFileSync(join(root, OUT_DIR, "index.md"), `${index.join("\n")}\n`, "utf8");

const summary = [];
for (const [name, flow] of selected) {
    const scripts = flow.scripts;
    const dead = [...deadCandidates.values()].filter((fn) => scripts.includes(fn.path));
    const file = `${OUT_DIR}/flows/${name}.md`;
    const text = [
        `# Flow: ${name}`,
        "",
        `- System note: ${flow.note ? `\`${flow.note}\`` : "none (scripts no note in `docs/systems/` cites)"}`,
        `- Index of every game function: \`${OUT_DIR}/index.md\``,
        "",
        "## Scripts",
        ...(scripts.length > 0
            ? scripts.map((script) => `- \`${script}\` (${readLines(join(root, script)).length} lines, ${(byScript.get(script) ?? []).length} functions)`)
            : ["- No script cited by the note."]),
        "",
        "## Dead code candidates",
        "Count by name in `.gd`, `.tscn` and `.tres`, outside comments; confirm before reporting.",
        ...(dead.length > 0 ? dead.map((fn) => `- \`${fn.path}:${fn.line}\` \`${fn.name}\`: ${fn.reason}`) : ["- None."]),
    ];
    writeFileSync(join(root, file), `${text.join("\n")}\n`, "utf8");
    summary.push(`  ${name}: ${file} (${scripts.length} scripts, ${dead.length} dead code candidates)`);
}

if (selected.size === 0) {
    console.log(mode === "diff" ? "No flow touched by the diff." : "No flow to review.");
} else {
    const label = { diff: "touched by the diff", all: "all", flow: "chosen" }[mode];
    console.log(`Flows to review (${label}, ${selected.size}):`);
    summary.forEach((line) => console.log(line));
}
// Outside --all, only what concerns the chosen flows (the scripts without a note touched by the
// diff are already in the no-system group).
const reportedOrphans = mode === "all" ? orphans : [];
const selectedNotes = new Set([...selected.values()].map((flow) => flow.note));
const reportedBroken = broken.filter((item) => selectedNotes.has(item.note));
if (reportedOrphans.length > 0) {
    console.log(`Scripts no note in ${SYSTEMS_DIR}/ cites (${reportedOrphans.length}):`);
    reportedOrphans.forEach((script) => console.log(`  ${script}`));
}
if (reportedBroken.length > 0) {
    console.log(`Files cited in the notes that do not exist (${reportedBroken.length}):`);
    reportedBroken.forEach((item) => console.log(`  ${item.note}: \`${item.token}\``));
}
console.log(`Index: ${OUT_DIR}/index.md (${functions.length} functions in ${gameScripts.length} scripts).`);
