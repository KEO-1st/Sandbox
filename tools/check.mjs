// Run from the Sandbox root with Studio in Edit mode and Rojo connected.
import { execFileSync } from "node:child_process";
import { readFileSync, mkdtempSync, rmSync } from "node:fs";
import { join } from "node:path";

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

import {withStudio} from "./studio.mjs";
await withStudio(async run => {
  const result = await run([...checks, readFileSync("tests/Foundation.luau", "utf8")].join("\n"));
  if (!/^PASS: \d+ foundation checks$/.test(result.trim())) throw Error(result);
  console.log(`${checks.length} synced scripts. ${result}`);
});
