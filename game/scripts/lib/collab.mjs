// Rules for contributing by fork and pull request (docs/decisions/*-contribution-by-fork.md).
//
// The machine's role lives outside git, in `git config project.role` (owner | contributor), and
// can be overridden by environment variables, as in GitHub Actions:
//   PROJECT_ROLE    role (owner | contributor)
//   PROJECT_BRANCH  branch name (in CI the pull request's HEAD is detached)
//   PROJECT_BASE    ref of the original main (default: upstream/main or origin/main)
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { projectRoot, run } from "./common.mjs";

export const BRANCH_PATTERN = /^(feat|fix|refactor|perf|test|docs|assets|chore)\/[a-z0-9]+(-[a-z0-9]+)*$/;
export const MAX_BRANCH_LENGTH = 50;
export const COMMIT_PATTERN = /^(feat|fix|refactor|perf|test|docs|assets|chore|merge)(\([a-z0-9-]+\))?: \S/;

// Mission sections the tools read by their title.
export const MISSION_FOLDERS = "Folders";
export const MISSION_AUTHORIZED = "Authorized protected files";

// Commit types each branch type accepts: its own type, plus tests and docs.
// It is the mechanical barrier of the single purpose: a fix/ branch does not take feat.
export const ALLOWED_COMMITS = {
    feat: ["feat", "test", "docs", "assets"],
    fix: ["fix", "test", "docs"],
    refactor: ["refactor", "test", "docs"],
    perf: ["perf", "test", "docs"],
    test: ["test", "docs"],
    docs: ["docs"],
    assets: ["assets", "docs"],
    chore: ["chore", "docs"],
};

// Files a contributor does not change (paths relative to the project folder): the shared memory
// and instructions, the tools, which run on the integrator's machine, and third-party code. The
// branch can unlock one under "Authorized protected files" in the mission; the integrator reviews
// the request. Outside the project folder, only notes/ is free.
const PROTECTED = [
    /^docs\/status\.md$/,
    /^docs\/decisions\//,
    /^docs\/branches\//,
    /^AGENTS\.md$/,
    /^CLAUDE\.md$/,
    /^GEMINI\.md$/,
    /^\.agents\//,
    /^\.claude\//,
    /^\.gemini\//,
    /^\.mcp\.json$/,
    /^scripts\//,
    /^addons\//,
    /^requirements\.txt$/,
    /^\.gitignore$/,
    /^\.editorconfig$/,
];

// Role key and values used before decision 0030, moved to project.role on first read.
const LEGACY_ROLE_KEY = "projeto.papel";
const LEGACY_ROLES = { dono: "owner", colaborador: "contributor" };

/** Output of a git command (without the final line break), or "" if it fails. */
export function git(args, cwd = projectRoot) {
    const { status, output } = run("git", args, { cwd });
    return status === 0 ? output.trim() : "";
}

/**
 * Moves a role set before decision 0030 (`projeto.papel` = dono | colaborador) to
 * `project.role` (owner | contributor). Returns the new role, or "" if there was none.
 */
function migrateLegacyRole(root) {
    const legacy = git(["config", "--get", LEGACY_ROLE_KEY], root);
    const role = LEGACY_ROLES[legacy] ?? "";
    if (role === "") {
        return "";
    }
    git(["config", "project.role", role], root);
    git(["config", "--unset", LEGACY_ROLE_KEY], root);
    return role;
}

/** This machine's role: "owner", "contributor" or "" (not configured). */
export function currentRole(root = projectRoot) {
    return process.env.PROJECT_ROLE || git(["config", "--get", "project.role"], root) || migrateLegacyRole(root);
}

/** Current branch name ("" with a detached HEAD). */
export function currentBranch(root = projectRoot) {
    return process.env.PROJECT_BRANCH || git(["branch", "--show-current"], root);
}

/** Ref of the original main: upstream/main in a fork, origin/main in the owner's repository. */
export function baseRef(root = projectRoot) {
    if (process.env.PROJECT_BASE) {
        return process.env.PROJECT_BASE;
    }
    return git(["remote"], root).split(/\s+/).includes("upstream") ? "upstream/main" : "origin/main";
}

/** Returns the error message for a branch name, or "" if it is valid. */
export function branchNameError(name) {
    if (name.length > MAX_BRANCH_LENGTH) {
        return `the name has ${name.length} characters; the maximum is ${MAX_BRANCH_LENGTH}.`;
    }
    if (!BRANCH_PATTERN.test(name)) {
        return "use <type>/<description-in-kebab-case>, with type feat, fix, refactor, perf, test, docs, assets or chore and only lowercase unaccented letters, digits and hyphens (e.g. fix/double-jump).";
    }
    return "";
}

/** The branch's folder inside the project: docs/branches/<type>/<description>. */
export const branchDir = (branch) => `docs/branches/${branch}`;

/** List items ("- item") of a "## Title" section of the mission, without backticks. */
export function missionList(text, title) {
    const section = text.split(/\r?\n## /).find((part) => part.startsWith(title));
    if (!section) {
        return [];
    }
    return section
        .split(/\r?\n/)
        .slice(1)
        .filter((line) => /^\s*-\s+\S/.test(line))
        .map((line) => line.replace(/^\s*-\s+/, "").replaceAll("`", "").trim())
        .filter((item) => item !== "" && !item.startsWith("("));
}

/** First line of text of a mission section. */
export function missionFirstLine(text, title) {
    const section = text.split(/\r?\n## /).find((part) => part.startsWith(title));
    return section?.split(/\r?\n/).slice(1).find((line) => line.trim() !== "")?.trim() ?? "";
}

/**
 * Files changed since the base (commits, staged or unstaged changes and new files), with paths
 * relative to the repository root. `prefix` is the project folder in the repository (e.g. game/).
 */
function changedFiles(root, mergeBase) {
    const prefix = git(["rev-parse", "--show-prefix"], root);
    const top = git(["rev-parse", "--show-toplevel"], root);
    const tracked = git(["-c", "core.quotepath=off", "diff", "--name-only", mergeBase], top).split(/\r?\n/);
    const untracked = git(["-c", "core.quotepath=off", "ls-files", "--others", "--exclude-standard", "--full-name"], top).split(/\r?\n/);
    const files = [...new Set([...tracked, ...untracked])].filter((path) => path !== "");
    return { prefix, files };
}

/**
 * Checks a contributor's branch. Returns { ok, lines }: fails with the branch on main, a name
 * outside the pattern, a missing mission, a protected file changed without authorization or a
 * commit type the branch does not accept; only warns about files outside the folders declared
 * in the mission.
 */
export function checkCollaboration(root = projectRoot) {
    const role = currentRole(root);
    if (role === "") {
        return { ok: true, lines: ["WARNING: this machine's role is not configured (run /setup). Contributor rules not checked."] };
    }
    if (role === "owner") {
        return { ok: true, lines: ["Role: owner. Contributor rules do not apply."] };
    }
    if (role !== "contributor") {
        return { ok: false, lines: [`Unknown role: '${role}'. Use owner or contributor (/setup).`] };
    }

    const branch = currentBranch(root);
    if (branch === "" || branch === "main") {
        return { ok: false, lines: ["A contributor does not work on main or with a detached HEAD. Create the task's branch with /contribute."] };
    }
    const nameError = branchNameError(branch);
    if (nameError) {
        return { ok: false, lines: [`Branch '${branch}' outside the pattern: ${nameError}`] };
    }
    const base = baseRef(root);
    const mergeBase = git(["merge-base", "HEAD", base], root);
    if (mergeBase === "") {
        return { ok: false, lines: [`Base '${base}' not found. Run git fetch upstream (or git fetch origin).`] };
    }

    const dir = branchDir(branch);
    const missionPath = join(root, dir, "mission.md");
    if (!existsSync(missionPath)) {
        return { ok: false, lines: [`Branch mission missing: ${dir}/mission.md. /contribute creates it.`] };
    }
    const mission = readFileSync(missionPath, "utf8");
    const folders = missionList(mission, MISSION_FOLDERS);
    const authorized = missionList(mission, MISSION_AUTHORIZED);

    const lines = [`Role: contributor | branch: ${branch} | base: ${base}`];
    const violations = [];
    const outside = [];
    const { prefix, files } = changedFiles(root, mergeBase);
    for (const file of files) {
        if (!file.startsWith(prefix)) {
            // Outside the project folder: only notes/ is free.
            if (!file.startsWith("notes/") && !authorized.includes(`../${file}`)) {
                violations.push(`../${file}`);
            }
            continue;
        }
        const path = file.slice(prefix.length);
        if (path.startsWith(`${dir}/`)) {
            continue;
        }
        if (PROTECTED.some((pattern) => pattern.test(path))) {
            if (!authorized.includes(path)) {
                violations.push(path);
            }
            continue;
        }
        if (folders.length > 0 && !folders.some((folder) => path.startsWith(folder))) {
            outside.push(path);
        }
    }

    const allowed = ALLOWED_COMMITS[branch.split("/")[0]];
    const badCommits = [];
    for (const line of git(["log", "--no-merges", "--format=%h %s", `${mergeBase}..HEAD`], root).split(/\r?\n/).filter(Boolean)) {
        const [hash, ...rest] = line.split(" ");
        const subject = rest.join(" ");
        const type = subject.match(COMMIT_PATTERN)?.[1];
        if (!type) {
            badCommits.push(`${hash} outside the <type>(<scope>): <summary> pattern: ${subject}`);
        } else if (!allowed.includes(type)) {
            badCommits.push(`${hash} type '${type}' does not fit a ${branch.split("/")[0]}/ branch (accepts: ${allowed.join(", ")}): ${subject}`);
        }
    }

    if (violations.length > 0) {
        lines.push(`Protected files changed without authorization in the mission (${violations.length}):`);
        violations.forEach((path) => lines.push(`  ${path}`));
        lines.push(`Undo the change or, if it is part of the mission, list the file under "${MISSION_AUTHORIZED}" in the mission; the integrator reviews the request.`);
    }
    if (badCommits.length > 0) {
        lines.push(`Commits the branch does not accept (${badCommits.length}):`);
        badCommits.forEach((item) => lines.push(`  ${item}`));
        if (badCommits.some((item) => item.includes("does not fit a"))) {
            lines.push("A branch has a single purpose: what does not fit in it goes to another branch.");
        }
        if (badCommits.some((item) => item.includes("outside the <type>"))) {
            lines.push("Messages follow the pattern in the Git section of AGENTS.md; fix the last commit not yet pushed with git commit --amend.");
        }
    }
    if (outside.length > 0) {
        lines.push(`WARNING: files outside the mission's folders (${outside.length}); confirm they are part of it:`);
        outside.forEach((path) => lines.push(`  ${path}`));
    }
    return { ok: violations.length === 0 && badCommits.length === 0, lines };
}
