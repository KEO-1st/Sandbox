import {withStudio} from "./studio.mjs";
import {readFileSync} from "node:fs";
await withStudio(async run=>console.log(await run(readFileSync("tools/skyburst.luau","utf8"))));
