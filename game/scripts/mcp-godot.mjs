// Starts the Godot MCP server (@coding-solo/godot-mcp) with the GODOT_PATH from the .env.
// .mcp.json points to this script because the same file has to work on Windows, where npx is a
// .cmd that needs a shell, and on Linux. The MCP talks over standard input and output, which go
// straight to the child process.
import { spawn } from "node:child_process";
import { isWindows, loadEnv, projectRoot } from "./lib/common.mjs";

loadEnv();
const child = spawn("npx", ["-y", "@coding-solo/godot-mcp@0.1.1"], {
    cwd: projectRoot,
    env: process.env,
    shell: isWindows,
    stdio: "inherit",
});
for (const signal of ["SIGINT", "SIGTERM"]) {
    process.on(signal, () => child.kill(signal));
}
child.on("exit", (code) => process.exit(code ?? 1));
