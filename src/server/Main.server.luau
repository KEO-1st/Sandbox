--!strict
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
require(shared:WaitForChild("Content"))
print("[Sandbox] Server content ready")

-- Studio previews contain non-replicating EditableMeshes. Replace only our own generated scene.
local previous=workspace:FindFirstChild("Skyburst")
if previous and previous:GetAttribute("SkyburstGenerated") then previous:Destroy() end
local build=require(shared:WaitForChild("Skyburst"))
local collision=build(false,true)
collision.Parent=workspace
print("[Skyburst] Collision ready")
require(script.Parent:WaitForChild("Sessions"))()
