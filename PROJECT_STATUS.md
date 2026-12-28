# Sandbox | Skyburst

Play generates the shared layout twice. Server builds spawn and collision. Clients build
fixed-size mesh art, signage and local lighting. No gameplay or matchmaking is enabled.
Run `node tools/skyburst.mjs` in Sandbox Edit with Rojo connected to refresh the preview.
It moves the tagged Tide Court review into ServerStorage and replaces only Skyburst's
generated model. The Rojo build does not depend on this step. Screens in review/skyburst/.

Skyburst v1 is ready for visual review. Generate a separate local play copy with
`rojo build -o Skyburst.rbxlx`, then press Play in Studio. Geometry is generated at runtime.
SkyLight reads local time every 20 seconds. The lamp and palms use low-detail
adaptations of Solace and Tide Court. Original Blender sources remain under art/.
During solo Play run tests/Skyburst.luau on the client, then tests/Traverse.luau.
The latter resets the R15 rig between 12 walks. Read LocalPlayer's SkyburstWalk
attribute until DONE. Screenshots use fixed Edit hours except solo.jpg and scale.jpg.
Next check real client mesh budgets and published experience permissions.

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
