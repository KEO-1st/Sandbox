# Sandbox | Skyburst

Build with rojo build -o SkyburstRelay.rbxlx. Press Play, then M or the bottom dock.
F auto-targets, click aims, Q uses a blade or changes prop, R reloads or resets, E
stuns, T rescues. Parties and map listings are server-local. A leader can take the party into an approved map. Temporary swaps exchange
appearances only. Studio keeps session data. Cloud saves and mesh budgets need live tests.

Creator Yard has one draft per player. Click the grid, adjust Y, place copies or select
with Prev/Next, then Move or Delete. WASD flies, Q/E adjusts altitude. Place race pads
in route order. Submit creates a separate snapshot. Owner moderation is available
for user-owned experiences, or positive user IDs in Studio. Listings expire with the server.
Run node tools/check.mjs in Edit plus tests/Arcade.luau, Relay.luau and Multiplayer.luau.
The last test starts three Studio clients and accepts invites. Global chart writes require a live server. See review/relay. No paid purchases enabled.

The Blender generator art/encore.py writes encore.blend and EncoreData.luau.
Mix uses local Roblox sounds. Upload art/audio/Relay.mp3 with experience permission
before configuring Mix.tracks.lobby. The WAV and continuation stay local.

Switchback and the advanced course have moving pads. Ghosts replay qualifying
personal bests recorded this session. From wave 2 leave the marked center or
ring when it flashes amber. Community stars follow the author's current listing.
Next test a private published server with saves, rankings and low-memory devices.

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

## Art workflow

Edit art/solace.blend directly. Select only the three numbered geometry collections.
Export selected meshes to art/solace.glb with modifiers applied, normals and +Y up.
Use one Blender unit per stud, ground pivot, applied transforms, solid named materials.
Keep the render rig out. The optional factory-startup generator art/solace.py overwrites
the original blend, GLB and portrait. Never rerun over hand edits.

Run node tools/preview.mjs in Sandbox Edit mode. This local importer reads indexed
GLB triangles and normals, groups by material, applies art/solace.luau and checks size.
It replaces its own preview and adjusts the camera and lighting. Use a fresh generated
place for review. Object-backed meshes are session previews, not a published asset.
Keep availability disabled with localModel and localThumbnail until a private Roblox
import and thumbnail are approved. Replace both local fields with real asset IDs then.
Cost 10 is provisional. Parkour remains first playable.

## Tide Court

Run `node tools/preview.mjs --terrace` from this folder with Sandbox.rbxlx in Edit.
This builds the full review scene from both GLBs. Use solo Play after import.
The generated Studio-only SandboxReview script reconstructs fixed-size client
meshes because local EditableMesh content does not replicate. Review data is
outside src. Discard the generated place changes after review and reimport next time.
Run tests/Review.luau on the Studio client for geometry, walkway and timing checks.
Rebuild the section GLB with Blender in factory startup using -b -P art/terrace.py.
Fountain and clouds are static. Tide Court is archived. Use a separate review session for it.
