// Function documentation rules (docs/decisions/*-docs-on-every-function.md):
// - checkDocs: every game function has a ## right above it;
// - checkDocReview: a function changed against HEAD has its ## changed or confirmed.
import { createHash } from "node:crypto";
import { existsSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { listGdFiles, projectRoot, readLines, run } from "./common.mjs";

const FUNC_PATTERN = /^(\s*)(?:static\s+)?func\s+(\w+)/;
const DOC_PATTERN = /^\s*##/;
const HUNK_PATTERN = /^@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@/;
// Folders outside the rule: tests already describe themselves by the name test_<behavior>.
const EXCLUDED = /^(addons|\.godot|test)\//;
const REVIEW_FILE = ".doc-review";

/** Returns { ok, lines } with the functions without a ## right above, outside test/ and addons/. */
export function checkDocs(root = projectRoot) {
    const missing = [];
    for (const path of listGdFiles(root, ["test/"])) {
        const lines = readLines(join(root, path));
        lines.forEach((line, i) => {
            if (FUNC_PATTERN.test(line) && (i === 0 || !DOC_PATTERN.test(lines[i - 1]))) {
                missing.push(`  ${path}:${i + 1}: ${line.trim()}`);
            }
        });
    }
    if (missing.length > 0) {
        return { ok: false, lines: [`Functions without a ## right above (${missing.length}):`, ...missing] };
    }
    return { ok: true, lines: ["Every game function has a ##."] };
}

const indentOf = (line) => line.length - line.trimStart().length;
const countOf = (line, char) => line.split(char).length - 1;

/**
 * Lines of the current file (1 = first) touched by the diff against HEAD. A removal marks the
 * line right before it, so it counts as a change to the function where it happened.
 */
function changedLines(root, path) {
    const changed = new Set();
    const { output } = run("git", ["-c", "core.quotepath=off", "diff", "-U0", "HEAD", "--", path], { cwd: root });
    for (const line of output.split(/\r?\n/)) {
        const match = line.match(HUNK_PATTERN);
        if (!match) {
            continue;
        }
        const start = Number(match[1]);
        const count = match[2] === undefined ? 1 : Number(match[2]);
        if (count === 0) {
            changed.add(Math.max(start, 1));
            continue;
        }
        for (let n = start; n < start + count; n++) {
            changed.add(n);
        }
    }
    return changed;
}

const bodyHash = (lines) =>
    createHash("sha256").update(lines.join("\n"), "utf8").digest("hex").toUpperCase();

/** Functions of a tracked file whose signature or body changed and whose ## did not. */
function pendingFunctions(root, path) {
    const result = [];
    const changed = changedLines(root, path);
    if (changed.size === 0) {
        return result;
    }
    const lines = readLines(join(root, path));
    for (let i = 0; i < lines.length; i++) {
        const match = lines[i].match(FUNC_PATTERN);
        if (!match) {
            continue;
        }
        const indent = indentOf(lines[i]);
        // The signature can span several lines: the final `) -> T:` has the `func` indentation
        // and, without skipping to it, the body would be read as empty.
        let signatureEnd = i;
        let depth = 0;
        for (let j = i; j < lines.length; j++) {
            depth += countOf(lines[j], "(") - countOf(lines[j], ")");
            signatureEnd = j;
            if (depth <= 0) {
                break;
            }
        }
        // The body runs until the next non-empty line with equal or smaller indentation.
        let bodyEnd = signatureEnd;
        for (let j = signatureEnd + 1; j < lines.length; j++) {
            if (lines[j].trim() === "") {
                continue;
            }
            if (indentOf(lines[j]) <= indent) {
                break;
            }
            bodyEnd = j;
        }
        let docStart = i;
        while (docStart > 0 && DOC_PATTERN.test(lines[docStart - 1])) {
            docStart--;
        }
        let functionChanged = false;
        for (let n = i + 1; n <= bodyEnd + 1; n++) {
            functionChanged ||= changed.has(n);
        }
        let docChanged = false;
        for (let n = docStart + 1; n <= i; n++) {
            docChanged ||= changed.has(n);
        }
        if (functionChanged && !docChanged) {
            result.push({
                key: `${path}::${match[2]}`,
                line: i + 1,
                hash: bodyHash(lines.slice(i, bodyEnd + 1)),
                doc: lines.slice(docStart, i),
            });
        }
    }
    return result;
}

/**
 * Returns { ok, lines }. `reviewed` are "<file>::<function>" keys whose ## was reviewed and is
 * still correct: the hash of the current body goes to .doc-review (ignored by git), and touching
 * the function again voids the confirmation. New files are left out: checkDocs already requires
 * their ##.
 */
export function checkDocReview(root = projectRoot, reviewed = []) {
    const keys = reviewed
        .flatMap((item) => item.split(","))
        .map((item) => item.trim().replaceAll("\\", "/"))
        .filter((item) => item !== "");
    const reviewFile = join(root, REVIEW_FILE);

    const { output } = run("git", ["-c", "core.quotepath=off", "diff", "--name-only", "--relative", "HEAD", "--", "*.gd"], { cwd: root });
    const paths = output
        .split(/\r?\n/)
        .map((path) => path.trim())
        .filter((path) => path !== "" && !EXCLUDED.test(path) && existsSync(join(root, path)));
    const pending = paths.flatMap((path) => pendingFunctions(root, path));

    const confirmed = new Set();
    if (existsSync(reviewFile)) {
        for (const entry of readLines(reviewFile)) {
            if (entry.trim() !== "") {
                confirmed.add(entry.trim());
            }
        }
    }

    const invalid = [];
    for (const key of keys) {
        const matching = pending.filter((fn) => fn.key === key);
        if (matching.length === 0) {
            invalid.push(key);
        }
        for (const fn of matching) {
            confirmed.add(`${fn.key} ${fn.hash}`);
        }
    }

    // Only the confirmations that still hold for the current diff are kept.
    const stillValid = [];
    const unreviewed = [];
    const reviewedNow = [];
    for (const fn of pending) {
        const entry = `${fn.key} ${fn.hash}`;
        if (confirmed.has(entry)) {
            stillValid.push(entry);
            reviewedNow.push(fn.key);
        } else {
            unreviewed.push(fn);
        }
    }
    if (stillValid.length > 0) {
        writeFileSync(reviewFile, `${[...new Set(stillValid)].sort().join("\n")}\n`, "utf8");
    } else if (existsSync(reviewFile)) {
        rmSync(reviewFile);
    }

    const lines = [];
    if (invalid.length > 0) {
        lines.push(`Not changed functions with a pending ##: ${invalid.join(", ")}`);
    }
    if (unreviewed.length > 0) {
        lines.push(`Changed functions with an unreviewed ## (${unreviewed.length}):`);
        for (const fn of unreviewed) {
            lines.push(`  ${fn.key} (line ${fn.line})`);
            for (const docLine of fn.doc) {
                lines.push(`      ${docLine.trim()}`);
            }
        }
        lines.push("Update the ## or, if it is still correct, confirm it with:");
        const pendingKeys = [...new Set(unreviewed.map((fn) => fn.key))].sort().join(",");
        lines.push(`  node scripts/check-doc-review.mjs --reviewed "${pendingKeys}"`);
    }
    if (lines.length > 0) {
        return { ok: false, lines };
    }
    if (reviewedNow.length > 0) {
        lines.push(`## confirmed unchanged: ${[...new Set(reviewedNow)].sort().join(", ")}`);
    }
    lines.push("Every changed function has its ## reviewed.");
    return { ok: true, lines };
}
