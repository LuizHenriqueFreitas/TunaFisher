// Builds the release exports for Windows, Linux and macOS and packs a .zip of each one.
// Usage: node scripts/build.mjs [windows] [linux] [macos]   (no arguments: all three)
// Output: ../dist/release/TerrorMonthGame-<platform>.zip (dist/ is ignored by git).
// Needs Godot's export templates installed (Editor > Manage Export Templates).
import { copyFileSync, existsSync, mkdirSync, readdirSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { isWindows, loadEnv, paint, projectRoot, run } from "./lib/common.mjs";
import { checkGodotVersion } from "./lib/godot-version.mjs";

const gameName = "TerrorMonthGame";
const distRoot = resolve(projectRoot, "..", "dist");
const stagingRoot = join(distRoot, "build");
const deliveryDir = join(distRoot, "release");

/**
 * Each target: preset in export_presets.cfg, exported file (inside the staging folder) and how
 * to pack it. `folder` is the folder that goes inside the zip; macOS already comes out of Godot
 * as a zip with the .app, so it is only copied.
 */
const targets = {
    windows: { preset: "Windows Desktop", file: `${gameName}.exe`, folder: gameName },
    linux: { preset: "Linux", file: `${gameName}.x86_64`, folder: gameName },
    macos: { preset: "macOS", file: `${gameName}.zip`, folder: null },
};

/** Compresses the content of `source` (the staging folder) into `zipPath`, with `folder` at the zip's root. */
function zipFolder(source, folder, zipPath) {
    // Windows 10+ tar (bsdtar) writes .zip with -a; on Linux and macOS zip is used, which keeps
    // the binary's execute permission.
    // Explicit path: Git Bash's tar (GNU) mistakes "C:" for a remote host.
    const winTar = join(process.env.SystemRoot ?? "C:\Windows", "System32", "tar.exe");
    const result = isWindows
        ? run(winTar, ["-a", "-c", "-f", zipPath, "-C", source, folder])
        : run("zip", ["-r", "-q", zipPath, folder], { cwd: source });
    return result.status === 0 ? null : (result.output || String(result.error ?? "compression failed"));
}

/** Exports and packs a target. Returns the error message, or null if it worked. */
function buildTarget(name) {
    const target = targets[name];
    const stage = join(stagingRoot, name);
    const content = target.folder ? join(stage, target.folder) : stage;
    rmSync(stage, { recursive: true, force: true });
    mkdirSync(content, { recursive: true });

    const exported = join(content, target.file);
    const result = run(process.env.GODOT_PATH, ["--headless", "--path", projectRoot, "--export-release", target.preset, exported]);
    // Godot sometimes exits with 0 even without exporting; the file is the proof.
    if (result.status !== 0 || !existsSync(exported)) {
        return `export failed (code ${result.status}):\n${result.output.split("\n").filter((l) => /error|erro|fail/i.test(l)).join("\n") || result.output}`;
    }

    mkdirSync(deliveryDir, { recursive: true });
    const zipPath = join(deliveryDir, `${gameName}-${name}.zip`);
    rmSync(zipPath, { force: true });
    if (target.folder === null) {
        copyFileSync(exported, zipPath);
        return null;
    }
    // Windows: exe and pck side by side; the whole folder's content goes into the zip.
    if (readdirSync(content).length === 0) {
        return "empty export folder";
    }
    return zipFolder(stage, target.folder, zipPath);
}

loadEnv();
const version = checkGodotVersion();
if (!version.ok) {
    console.error(version.message);
    process.exit(1);
}

const requested = process.argv.slice(2).map((a) => a.toLowerCase());
const unknown = requested.filter((a) => !(a in targets));
if (unknown.length > 0) {
    console.error(`Unknown target: ${unknown.join(", ")}. Use: ${Object.keys(targets).join(", ")}.`);
    process.exit(1);
}
const names = requested.length > 0 ? requested : Object.keys(targets);

// Makes sure the import cache exists, otherwise the export comes out without resources.
run(process.env.GODOT_PATH, ["--headless", "--path", projectRoot, "--import"]);

let failed = 0;
for (const name of names) {
    console.log(`Exporting ${name}...`);
    const error = buildTarget(name);
    if (error) {
        failed += 1;
        console.log(paint("red", `FAILED ${name}: ${error}`));
    } else {
        console.log(paint("green", `OK ${name}: ${join(deliveryDir, `${gameName}-${name}.zip`)}`));
    }
}
rmSync(stagingRoot, { recursive: true, force: true });
process.exit(failed === 0 ? 0 : 1);
