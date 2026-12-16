// Diagnosis and setup of this machine to work on the project (setup workflow).
//
// Usage (from the project root):
//   node scripts/setup.mjs                      diagnosis: what is OK and what is missing
//   node scripts/setup.mjs --godot <path>       writes GODOT_PATH to .env (created from .env.example)
//   node scripts/setup.mjs --role <owner|contributor>
//   node scripts/setup.mjs --upstream <url>     remote of the original repository (contributor)
// Installing programs (Godot, Node, Python) is not done here: the agent shows the command and asks.
import { copyFileSync, existsSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { isWindows, loadEnv, projectRoot as root, run } from "./lib/common.mjs";
import { currentRole, git } from "./lib/collab.mjs";
import { checkGodotVersion } from "./lib/godot-version.mjs";

const args = process.argv.slice(2);
const option = (name) => {
    const index = args.indexOf(name);
    return index >= 0 ? args[index + 1] : undefined;
};

function setEnvValue(key, value) {
    const envFile = join(root, ".env");
    if (!existsSync(envFile)) {
        copyFileSync(join(root, ".env.example"), envFile);
    }
    const text = readFileSync(envFile, "utf8");
    const line = `${key}=${value}`;
    const pattern = new RegExp(`^${key}=.*$`, "m");
    writeFileSync(envFile, pattern.test(text) ? text.replace(pattern, () => line) : `${text.trimEnd()}\n${line}\n`, "utf8");
}

if (option("--godot") !== undefined) {
    setEnvValue("GODOT_PATH", option("--godot"));
    console.log(`OK: GODOT_PATH written to .env`);
}
if (option("--role") !== undefined) {
    const role = option("--role");
    if (role !== "owner" && role !== "contributor") {
        console.log("ERROR: the role must be owner or contributor.");
        process.exit(1);
    }
    git(["config", "project.role", role]);
    console.log(`OK: this machine's role: ${role} (git config project.role, outside the repository)`);
}
if (option("--upstream") !== undefined) {
    const url = option("--upstream");
    const hasUpstream = git(["remote"]).split(/\s+/).includes("upstream");
    run("git", ["remote", hasUpstream ? "set-url" : "add", "upstream", url]);
    console.log(`OK: upstream remote -> ${url}`);
}
if (args.length > 0) {
    process.exit(0);
}

// Diagnosis
loadEnv();
const results = [];
const report = (status, item, detail) => results.push({ status, item, detail });

const nodeMajor = Number(process.versions.node.split(".")[0]);
report(nodeMajor >= 18 ? "OK" : "MISSING", "Node 18+", `found ${process.versions.node}`);

const gitVersion = run("git", ["--version"]);
report(gitVersion.status === 0 ? "OK" : "MISSING", "Git", gitVersion.output.trim() || "not found");
const userName = git(["config", "user.name"]);
const userEmail = git(["config", "user.email"]);
report(userName && userEmail ? "OK" : "MISSING", "Git identity", userName && userEmail ? `${userName} <${userEmail}>` : "set git config --global user.name and user.email");

const pinned = readFileSync(join(root, "requirements.txt"), "utf8").match(/gdtoolkit==([\d.]+)/)?.[1];
const gdformat = run("gdformat", ["--version"]);
const installed = gdformat.output.match(/(\d+\.\d+\.\d+)/)?.[1];
if (gdformat.status !== 0 || !installed) {
    const command = isWindows ? "pip install -r requirements.txt" : `pipx install "$(grep '^gdtoolkit==' requirements.txt)" (or: pip3 install --user --break-system-packages -r requirements.txt)`;
    report("MISSING", "gdtoolkit", `install it with: ${command}`);
} else {
    report(installed === pinned ? "OK" : "WARNING", "gdtoolkit", installed === pinned ? installed : `${installed} installed; the project pins ${pinned}`);
}

if (!existsSync(join(root, ".env"))) {
    report("MISSING", ".env", "create it with: node scripts/setup.mjs --godot <path to the Godot executable>");
}
const version = checkGodotVersion(root);
report(version.ok ? "OK" : "MISSING", "Godot 4.7.x in GODOT_PATH", version.message.replace(/^(OK|ERROR|WARNING): /, ""));
if (!version.ok) {
    const candidates = godotCandidates();
    if (candidates.length > 0) {
        report("INFO", "Godot executables found", candidates.join(" | "));
    }
}

const role = currentRole(root);
report(role ? "OK" : "MISSING", "This machine's role", role || "set it with: node scripts/setup.mjs --role <owner|contributor>");

const remotes = git(["remote"]).split(/\s+/).filter(Boolean);
const origin = git(["remote", "get-url", "origin"]);
report(origin ? "OK" : "MISSING", "origin remote", origin || "no origin: clone the repository (owner) or your fork (contributor)");
if (role === "contributor") {
    const upstream = git(["remote", "get-url", "upstream"]);
    if (!remotes.includes("upstream")) {
        report("MISSING", "upstream remote (original repository)", "set it with: node scripts/setup.mjs --upstream <url of the original repository>");
    } else if (upstream === origin) {
        report("MISSING", "upstream remote (original repository)", "upstream and origin point to the same place; origin must be your fork");
    } else {
        report("OK", "upstream remote (original repository)", upstream);
    }
}

for (const { status, item, detail } of results) {
    console.log(`${status}: ${item} — ${detail}`);
}
const missing = results.filter((result) => result.status === "MISSING").length;
console.log(missing === 0 ? "\nMachine ready." : `\n${missing} item(s) missing.`);
process.exit(missing === 0 ? 0 : 1);

/** Godot 4.7 executables in common places, to suggest a GODOT_PATH. */
function godotCandidates() {
    const found = [];
    const look = (dir, test) => {
        try {
            for (const name of readdirSync(dir)) {
                if (test(name)) {
                    found.push(join(dir, name));
                }
            }
        } catch {
            // Folder does not exist: nothing to suggest from it.
        }
    };
    if (isWindows) {
        look("C:\\Program Files (x86)\\Steam\\steamapps\\common\\Godot Engine", (name) => /^godot\.windows\..*\.exe$/i.test(name) && !/console/i.test(name));
        look(join(homedir(), "Downloads"), (name) => /^Godot_v4\.7.*\.exe$/i.test(name) && !/console/i.test(name));
        look("C:\\Godot", (name) => /^Godot_v4\.7.*\.exe$/i.test(name) && !/console/i.test(name));
    } else {
        for (const dir of [join(homedir(), "godot"), join(homedir(), "Downloads"), join(homedir(), ".local", "bin"), "/opt/godot"]) {
            look(dir, (name) => /^Godot_v4\.7.*(x86_64|arm64)$/.test(name));
        }
        look(join(homedir(), ".steam", "steam", "steamapps", "common", "Godot Engine"), (name) => /^godot\.(linuxbsd|x11)\./.test(name));
    }
    return found;
}
