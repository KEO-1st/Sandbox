# Sandbox | Skyburst

Build with rojo build -o SandboxReview.rbxlx. M opens Play. Walk to the signs or
choose a mode, select a map and press Play. Invite nearby players in the lobby.
Community submissions need owner approval and expire with the server. Studio uses
session data. Live saves and global boards require published testing. Clean wave
scores use new keys. Previous scores are preserved separately. Player levels are
held pending approved progression rules. No new coins or XP are granted.

Run node tools/check.mjs with synced Studio sources, then tests/Arcade.luau,
Relay.luau and Multiplayer.luau in Edit. See review/corrections for Studio captures.
The existing art/encore.blend and generator supply wearable and weapon meshes.
Original art/audio/Relay.mp3 needs upload and permission for Mix.tracks.lobby.

Survival has two connected layouts. Stand within 12 studs of a gate and click Unlock
or press G. F fires, click aims, Q uses a knife, R reloads, E stuns and T rescues.
One rescue excludes the team from clean rankings. Solo starts immediately. Duo / Trio
uses invited players or a shared same-server queue. No paid revive. Only legacy-owned
and starter outfits and skins can be equipped. Crates consume existing inventory only.
The award policy, level thresholds and any paid revive terms remain undecided.

Creator uses WASD and Q/E for flight, wheel for zoom, Shift-click for selection.
Choose a piece, click the grid and Place copy. Move applies a change to the selection.
The gallery has 57 entries. Use Save and Load for one snapshot alongside the draft.
Place race pads in order. Start and Finish are marked route pads. Owner moderation
is available in user-owned places or with a positive Studio user ID. Community
rankings and listings are local to the current server. Descriptions use map metadata.
No live cloud, mobile, console or high object-count performance verification.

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
