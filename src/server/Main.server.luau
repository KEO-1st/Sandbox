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
for _,v in collision:GetChildren() do
	if v.Name=="Lounger" then
		local seat=Instance.new("Seat")
		seat.Anchored=true
		seat.Size=Vector3.new(3,.24,2)
		seat.Transparency=1
		seat.CFrame=v:GetPivot()*CFrame.new(0,1.82,0)*CFrame.Angles(0,math.pi,0)
		seat.Parent=v
	end
end
print("[Skyburst] Collision ready")
require(script.Parent:WaitForChild("Sessions"))()
