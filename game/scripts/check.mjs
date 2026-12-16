// Verification pipeline: Godot version, contribution rules, gdtoolkit, formatting, lint,
// documentation, parse and tests. Stops at the first step that fails and exits with code 1.
//
// Usage (from the project root, on Windows or Linux):
//   node scripts/check.mjs               full: before finishing a task
//   node scripts/check.mjs --fix --fast  formats and runs the fast check (test/unit only)
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { chunks, isWindows, listGdFiles, loadEnv, paint, projectRoot as root, run } from "./lib/common.mjs";
import { checkCollaboration } from "./lib/collab.mjs";
import { checkDocReview, checkDocs } from "./lib/docs.mjs";
import { checkGodotVersion } from "./lib/godot-version.mjs";

const args = new Set(process.argv.slice(2));
for (const arg of args) {
    if (arg !== "--fast" && arg !== "--fix") {
        console.log(`Unknown argument: ${arg}. Use --fast and/or --fix.`);
        process.exit(1);
    }
}
const fast = args.has("--fast");
const fix = args.has("--fix");

/** Runs a step: `action` returns true (passed) or false (failed, which ends the check). */
function step(name, action) {
    console.log(paint("cyan", `\n== ${name} ==`));
    if (!action()) {
        console.log(paint("red", `FAILED: ${name}`));
        process.exit(1);
    }
    console.log(paint("green", `OK: ${name}`));
}

/** Runs a program, showing its output only when it fails. */
function quiet(command, commandArgs) {
    const { status, output, error } = run(command, commandArgs);
    if (error || status !== 0) {
        console.log(output.trim() || String(error));
        return false;
    }
    return true;
}

loadEnv();
const gdFiles = listGdFiles(root);
const config = JSON.parse(readFileSync(join(root, "scripts", "check.config.json"), "utf8"));

// 1. Godot version (also validates GODOT_PATH)
step("Godot version", () => {
    const { ok, message } = checkGodotVersion(root);
    console.log(message);
    return ok;
});

// 1b. Contribution rules: on a contributor's machine, the branch follows the mission
//     (docs/decisions/*-contribution-by-fork.md). On the owner's, it only reports the role.
step("Contribution (branch and mission)", () => {
    const { ok, lines } = checkCollaboration(root);
    lines.forEach((line) => console.log(line));
    return ok;
});

// 2. gdtoolkit installed. The version is pinned in requirements.txt because different gdformat
//    versions can format differently, and contributors would reformat each other's code.
step("gdtoolkit (gdformat and gdlint)", () => {
    const pinned = readFileSync(join(root, "requirements.txt"), "utf8").match(/gdtoolkit==([\d.]+)/)?.[1];
    for (const tool of ["gdformat", "gdlint"]) {
        const { status, output, error } = run(tool, ["--version"]);
        if (error || status !== 0) {
            console.log(paint("yellow", `${tool} not found. Install it with: pip install -r requirements.txt (and check that Python's scripts folder is on the PATH).`));
            return false;
        }
        const installed = output.match(/(\d+\.\d+\.\d+)/)?.[1];
        if (pinned && installed !== pinned) {
            console.log(paint("yellow", `WARNING: ${tool} ${installed} is installed, but the project pins ${pinned}. Run pip install -r requirements.txt.`));
        }
    }
    return true;
});

// 3. Formatting and 4. lint
if (gdFiles.length > 0) {
    if (fix) {
        step("Apply formatting (gdformat)", () => chunks(gdFiles).every((files) => quiet("gdformat", files)));
    }
    step("Formatting (gdformat --check)", () => chunks(gdFiles).every((files) => quiet("gdformat", ["--check", ...files])));
    step("Lint (gdlint)", () => chunks(gdFiles).every((files) => quiet("gdlint", files)));
} else {
    console.log(paint("gray", "\n(no project .gd scripts: formatting and lint skipped)"));
}

// 5. Every game function with a ## right above, reviewed when the function changed
//    (docs/decisions/*-docs-on-every-function.md). A project that has not yet migrated its
//    existing functions turns the step off in scripts/check.config.json.
if (config.functionDocs) {
    step("Function documentation", () => {
        const { ok, lines } = checkDocs(root);
        lines.forEach((line) => console.log(line));
        return ok;
    });
    step("Review of the ## of changed functions", () => {
        const { ok, lines } = checkDocReview(root);
        lines.forEach((line) => console.log(line));
        return ok;
    });
} else {
    console.log(paint("gray", "\n(function documentation turned off in scripts/check.config.json)"));
}

// 6. Parse of every script (docs/decisions/*-single-parse-with-autoloads.md).
//    --import only updates the cache and .uid files: it does not compile scripts no scene uses.
//    That is why scripts/parse_check.gd compiles each script in a headless run.
//    It is not --check-only: in that mode Godot does not register the autoloads and every
//    script that uses one would fail with "Identifier not found".
//    The text search covers Godot versions that do not signal the error in the exit code.
//    Do not widen the regex to a generic "ERROR": there is known noise (Remote Debugger).
step("Script parse (headless Godot)", () => {
    const godot = process.env.GODOT_PATH;
    const imported = run(godot, ["--headless", "--path", root, "--import"]);
    if (imported.output.trim() === "") {
        console.log(paint("yellow", "Empty output: Godot returned nothing to the terminal."));
        return false;
    }
    // scripts/ has a .gdignore: what is in it is not res:// and is not parsed.
    const resPaths = gdFiles.filter((path) => !path.startsWith("scripts/")).map((path) => `res://${path}`);
    const parser = join(root, "scripts", "parse_check.gd");
    for (const batch of chunks(resPaths, 250)) {
        const { status, output } = run(godot, ["--headless", "--path", root, "--script", parser, "--", ...batch]);
        if (status !== 0 || /SCRIPT ERROR|Parse Error|Failed to load script/.test(output)) {
            console.log(output);
            return false;
        }
        output.split(/\r?\n/).filter((line) => line.startsWith("Scripts compiled")).forEach((line) => console.log(line));
    }
    return true;
});

// 7. Tests (gdUnit4). The addon's runners read Godot from GODOT_BIN and run from the project
//    root. runtest.sh is not tracked as executable, hence through bash.
const testDir = fast ? "test/unit" : "test";
if (!existsSync(join(root, testDir))) {
    console.log(paint("red", `\nFAILED: folder ${testDir} does not exist`));
    process.exit(1);
}
step(`gdUnit4 tests (${testDir})`, () => {
    const env = { ...process.env, GODOT_BIN: process.env.GODOT_PATH };
    const testArgs = ["-a", `res://${testDir}`];
    if (isWindows) {
        return run("addons\\gdUnit4\\runtest.cmd", testArgs, { env, shell: true, inherit: true }).status === 0;
    }
    // The runner opens Godot with a window, without --headless, because without a display
    // Godot delivers no input events and the scene tests with interaction fail. Without a
    // display (CI, SSH), it uses a virtual display (Xvfb).
    const runner = ["bash", "addons/gdUnit4/runtest.sh", ...testArgs];
    if (hasLinuxDisplay()) {
        return run(runner[0], runner.slice(1), { env, inherit: true }).status === 0;
    }
    if (run("sh", ["-c", "command -v xvfb-run"]).status === 0) {
        console.log(paint("gray", "(no display: tests on a virtual display, through xvfb-run)"));
        return run("xvfb-run", ["-a", ...runner], { env, inherit: true }).status === 0;
    }
    console.log(paint("yellow", "No graphical display for the gdUnit4 tests. Run in a graphical session or install Xvfb (Debian/Ubuntu: sudo apt install xvfb)."));
    return false;
});

/** Tells whether there is a usable X11 or Wayland display (the variable alone is not enough: the socket may be gone). */
function hasLinuxDisplay() {
    const display = process.env.DISPLAY?.match(/^[^:]*:(\d+)/)?.[1];
    if (display !== undefined && (existsSync(`/tmp/.X11-unix/X${display}`) || !process.env.DISPLAY.startsWith(":"))) {
        return true;
    }
    const wayland = process.env.WAYLAND_DISPLAY;
    if (wayland) {
        const socket = wayland.startsWith("/") ? wayland : join(process.env.XDG_RUNTIME_DIR ?? "", wayland);
        return existsSync(socket);
    }
    return false;
}

console.log(paint("green", "\nCHECK OK"));
process.exit(0);
