# Sandbox | Milestone 1

Work only in this repository on branch `sandbox`. Private origin is KEO-1st/Sandbox.
From this directory, build with `rojo build -o Sandbox.rbxlx` when Studio is closed.
Open the generated place, run `rojo serve` and connect to localhost:34872.

## Content

Both Main scripts load the frozen Shared.Content indexes (`modes[id]`, `assets[id]`).
Edit shared/Modes.luau or shared/Assets.luau under src. Keep IDs stable.
Registry.luau defines the row types and validation. Config.luau lists allowed values.
Asset IDs for models and thumbnails are decimal strings. Upload and verify them separately.
Cost is a positive resource weight. Only creator availability is intended for the editor.
Shared metadata is public. Future gameplay and placement checks belong on the server.

## Verification

Run `node tools/check.mjs` from this directory on Windows with Studio MCP in Edit mode.
It builds, checks mapped script sources and runs tests/Foundation.luau outside gameplay.
For startup changes, also run solo Play and check both Sandbox ready messages.

## Next

Validate one finished Blender asset through Studio import, scale, materials, collision,
performance and catalogue registration. Replace the initial empty-catalogue test then.
Use the asset in one finished island section for visual approval before expanding.
Parkour is the first playable mode. All modes are currently disabled.
