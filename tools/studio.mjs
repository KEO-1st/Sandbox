import {spawn} from 'node:child_process';
import {join} from 'node:path';
import {once} from 'node:events';
import {createInterface} from 'node:readline';

export async function withStudio(action) {
  const launcher = join(process.env.LOCALAPPDATA, "Roblox", "mcp.bat");
  const proc = spawn("cmd.exe", ["/c", launcher], { windowsHide: true, stdio: ["pipe", "pipe", "inherit"] });
  const lines = createInterface({ input: proc.stdout });
  const timeout = setTimeout(() => { console.error("Studio MCP timeout"); process.exit(1); }, 120000);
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
    return await action(code => tool('execute_luau', {studio_id: matches[0].id, datamodel_type: 'Edit', code}));
  } finally {
    clearTimeout(timeout);
    proc.stdin.end();
  }
}
