// Compares the Godot version in GODOT_PATH with the one recorded in project.godot (decision 0002).
import { existsSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import { projectRoot, run } from "./common.mjs";

/**
 * Returns { ok, message }. ok is false when GODOT_PATH is missing, does not point to a file or
 * the major version differs from the project's (e.g. 4.8 in a 4.7 project).
 */
export function checkGodotVersion(root = projectRoot) {
    const godot = process.env.GODOT_PATH;
    if (!godot) {
        return {
            ok: false,
            message: "ERROR: GODOT_PATH is not set. Copy .env.example to .env and fill in the path to the Godot executable.",
        };
    }
    if (!existsSync(godot) || !statSync(godot).isFile()) {
        return {
            ok: false,
            message: `ERROR: GODOT_PATH ('${godot}') is not a file. It must point to the Godot executable, not to its folder.`,
        };
    }

    const project = readFileSync(join(root, "project.godot"), "utf8");
    const match = project.match(/config\/features=PackedStringArray\("(\d+\.\d+)"/);
    if (!match) {
        return { ok: true, message: "WARNING: Godot version not found in project.godot." };
    }
    const expected = match[1];

    const { output, error } = run(godot, ["--version"], { cwd: root });
    const actual = output.trim().split(/\r?\n/).at(-1)?.trim() ?? "";   // e.g. 4.7.2.stable.steam.abc123
    if (error || actual === "") {
        return { ok: false, message: `ERROR: '${godot} --version' returned nothing.` };
    }
    if (actual.startsWith(`${expected}.`)) {
        return { ok: true, message: `OK: Godot ${actual} (project: ${expected})` };
    }
    return {
        ok: false,
        message: `ERROR: the installed Godot is ${actual}, but the project uses ${expected}. Do not open or edit the project before fixing it.`,
    };
}
