-- Edit-only preview. Keep the old review scene intact and out of the active world.
local modules=game.ReplicatedStorage.Shared:Clone()
local ok,model=pcall(function() return require(modules.Skyburst)(true,true) end)
require(modules.SkyLight).apply(10)
modules:Destroy()
assert(ok,tostring(model))
local old=workspace:FindFirstChild("Skyburst")
assert(not old or old:GetAttribute("SkyburstGenerated"))
local retired=game.ServerStorage:FindFirstChild("RetiredReviews") or Instance.new("Folder")
retired.Name="RetiredReviews"
retired.Parent=game.ServerStorage
for _,item in {workspace:FindFirstChild("TideCourt"),game.StarterPlayer.StarterPlayerScripts:FindFirstChild("SandboxReview")} do
	if item and item:GetAttribute("SandboxPreview") then item.Parent=retired end
end
if old then old:Destroy() end
model.Parent=workspace
local camera=workspace.CurrentCamera
camera.FieldOfView=76
camera.Focus=CFrame.new(0,17,-24)
camera.CFrame=CFrame.lookAt(Vector3.new(0,6,41),camera.Focus.Position)
return {unique=model:GetAttribute("UniqueTriangles"),total=model:GetAttribute("PlacedTriangles"),instances=#model:GetDescendants()}
