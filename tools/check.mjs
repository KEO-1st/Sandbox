// Run from the Sandbox root with Studio in Edit mode and Rojo connected.
import { execFileSync, spawn } from "node:child_process";
import { readFileSync, mkdtempSync, rmSync } from "node:fs";
import { createInterface } from "node:readline";
import { join } from "node:path";
import { once } from "node:events";

const dir = mkdtempSync(".check-");
try {
  execFileSync("rojo", ["build", "-o", join(dir, "check.rbxlx")], { stdio: "inherit" });
} finally {
  rmSync(dir, { recursive: true });
}

// Verify each mapped script before testing so stale Studio content cannot pass.
const tree = JSON.parse(execFileSync("rojo", ["sourcemap"], { encoding: "utf8" }));
const checks = [];
function visit(node, parent) {
  const path = parent + "[" + JSON.stringify(node.name) + "]";
  const file = node.filePaths?.find(f => /\.lua(u)?$/.test(f));
  if (file) {
    const source = readFileSync(file, "utf8").replaceAll("\r\n", "\n");
    checks.push(`assert(${path}.ClassName == "${node.className}" and ${path}.Source:gsub("\\r\\n", "\\n") == ${JSON.stringify(source)}, ${JSON.stringify("Out of sync: " + file)})`);
  }
  node.children?.forEach(child => visit(child, path));
}
tree.children.forEach(child => visit(child, "game"));
if (!checks.length) throw Error("Missing Rojo scripts");

const launcher = join(process.env.LOCALAPPDATA, "Roblox", "mcp.bat");
const proc = spawn("cmd.exe", ["/c", launcher], { windowsHide: true, stdio: ["pipe", "pipe", "inherit"] });
const lines = createInterface({ input: proc.stdout });
const timeout = setTimeout(() => { console.error("Studio MCP timeout"); process.exit(1); }, 30000);
let sequence = 0;
async function request(method, params) {
  const id = ++sequence;
  proc.stdin.write(JSON.stringify({ jsonrpc: "2.0", id, method, params }) + "\n");
  for (;;) {
    const [line] = await once(lines, "line");
    if (!line.startsWith("{")) continue;
    const message = JSON.parse(line);
    if (message.id !== id) continue;
    if (message.error) throw Error(message.error.message);
    return message.result;
  }
}
async function tool(name, args = {}) {
  const response = await request("tools/call", { name, arguments: args });
  const text = response.content[0].text;
  if (response.isError) throw Error(text);
  return text;
}
try {
  await request("initialize", { protocolVersion: "2024-11-05", capabilities: {},
    clientInfo: { name: "SandboxCheck", version: "1" } });
  proc.stdin.write('{"jsonrpc":"2.0","method":"notifications/initialized","params":{}}\n');
  const { studios } = JSON.parse(await tool("list_roblox_studios"));
  const matches = studios.filter(s => s.file === "Sandbox.rbxlx" && s.mode === "Edit" && !s.persistedToCloud);
  if (matches.length !== 1) throw Error("Open exactly one local Sandbox.rbxlx in Edit mode");
  const result = await tool("execute_luau", {
    studio_id: matches[0].id, datamodel_type: "Edit",
    code: [...checks, readFileSync("tests/Foundation.luau", "utf8")].join("\n"),
  });
  if (!/^PASS: \d+ foundation checks$/.test(result.trim())) throw Error(result);
  console.log(`${checks.length} synced scripts. ${result}`);
} finally {
  clearTimeout(timeout);
  proc.stdin.end();
}
