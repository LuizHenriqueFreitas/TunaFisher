// Functions shared by the verification scripts. Only built-in Node modules (minimum: 18), so they
// run the same on Windows and Linux without npm install.
import { spawnSync } from "node:child_process";
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { dirname, join, relative, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";

/** Godot project folder (the one with project.godot). */
export const projectRoot = resolve(dirname(fileURLToPath(import.meta.url)), "..", "..");

export const isWindows = process.platform === "win32";

/**
 * Loads the .env at the project root. A variable already set in the environment wins over the
 * .env, for those who prefer to set it in the system.
 */
export function loadEnv(root = projectRoot) {
    const file = join(root, ".env");
    if (!existsSync(file)) {
        return;
    }
    for (const raw of readFileSync(file, "utf8").split(/\r?\n/)) {
        const line = raw.trim();
        if (line === "" || line.startsWith("#")) {
            continue;
        }
        const equals = line.indexOf("=");
        if (equals < 1) {
            continue;
        }
        const key = line.slice(0, equals).trim();
        let value = line.slice(equals + 1).trim();
        const quoted = value.length >= 2 && (value[0] === '"' || value[0] === "'") && value.at(-1) === value[0];
        if (quoted) {
            value = value.slice(1, -1);
        }
        if (!process.env[key]) {
            process.env[key] = value;
        }
    }
}

/** Reads a text file as lines, without BOM, accepting LF or CRLF. */
export function readLines(path) {
    const text = readFileSync(path, "utf8").replace(/^﻿/, "");
    const lines = text.split(/\r?\n/);
    // A file that ends in a line break has no real empty last line.
    if (lines.length > 0 && lines.at(-1) === "") {
        lines.pop();
    }
    return lines;
}

/** Path relative to the root, always with "/" (the same format as git and res://). */
export function toProjectPath(absolutePath, root = projectRoot) {
    return relative(root, absolutePath).split(sep).join("/");
}

/**
 * The project's .gd scripts, as relative paths with "/". Skips third-party addons and hidden
 * folders (.godot, .git...). `exclude` takes extra prefixes to skip (e.g. "test/").
 */
export function listGdFiles(root = projectRoot, exclude = []) {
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
            } else if (entry.name.endsWith(".gd")) {
                const path = toProjectPath(full, root);
                if (!exclude.some((prefix) => path.startsWith(prefix))) {
                    result.push(path);
                }
            }
        }
    };
    walk(root);
    return result.sort();
}

/**
 * Runs a program and returns { status, output }. `shell` is only needed on Windows for
 * .cmd files (e.g. npx), which Node does not run directly.
 */
export function run(command, args, options = {}) {
    const result = spawnSync(command, args, {
        cwd: options.cwd ?? projectRoot,
        encoding: "utf8",
        env: options.env ?? process.env,
        shell: options.shell ?? false,
        stdio: options.inherit ? "inherit" : "pipe",
        maxBuffer: 64 * 1024 * 1024,
    });
    if (result.error) {
        return { status: null, output: "", error: result.error };
    }
    const output = options.inherit ? "" : `${result.stdout ?? ""}${result.stderr ?? ""}`;
    return { status: result.status, output };
}

/** Splits a list into chunks, to stay under the Windows command line length limit. */
export function chunks(items, size = 100) {
    const result = [];
    for (let i = 0; i < items.length; i += size) {
        result.push(items.slice(i, i + size));
    }
    return result;
}

const colors = { red: 31, green: 32, yellow: 33, cyan: 36, gray: 90 };

/** Colored text in the terminal (ignored when the output is not a terminal). */
export function paint(color, text) {
    if (!process.stdout.isTTY) {
        return text;
    }
    return `\u001b[${colors[color]}m${text}\u001b[0m`;
}
