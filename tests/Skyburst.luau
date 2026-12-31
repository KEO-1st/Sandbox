-- Execute on the solo Studio client after the art-ready message.
local scene=workspace.Skyburst
local art=workspace.SkyburstArt
local sky=require(game.ReplicatedStorage.Shared.SkyLight)
local avatar=game.Players.LocalPlayer.Character
assert(avatar.Humanoid.RigType==Enum.HumanoidRigType.R15)
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={scene}
local function floor(x,y,z)
	local hit=workspace:Raycast(Vector3.new(x,y+5,z),Vector3.new(0,-8,0),params)
	assert(hit and hit.Normal.Y>.7,("Missing floor near %d,%d"):format(x,z))
end
for _,name in {"LOCKER","PARKOUR","HIDE & SEEK","MURDER MYSTERY","ZOMBIE SURVIVAL","CREATOR"} do
	local arch=art:FindFirstChild(name)
	assert(arch and arch:FindFirstChild("Shell") and arch.Shell.Size.Z<10,"Blocked entrance "..name)
end
local checks=0
for x=-210,210,5 do
	for z=-190,190,5 do
		if (x/217)^2+(z/196)^2<1 then
			local p=workspace:Raycast(Vector3.new(x,1,z),Vector3.new(0,-4,0),params)
			-- Tall collision may enclose the ray origin. Confirm solid geometry from above.
			if not p then floor(x,0,z) end
			checks+=1
		end
	end
end
for x=-105,105,3 do floor(x,19,-78) end
for _,s in {-1,1} do
	for z=-76,48,2 do floor(s*106,19,z) end
end
local tri,meshes,lights=0,0,0
for _,p in art:GetDescendants() do
	if p:IsA("MeshPart") then
		assert(p.Anchored and not p.CanCollide and p.MeshContent.Object.FixedSize,p:GetFullName())
		tri+=p:GetAttribute("Triangles")
		meshes+=1
	elseif p:IsA("PointLight") then lights+=1 end
end
assert(tri==art:GetAttribute("PlacedTriangles"))
local function sampleFrame()
	local list={}
	local elapsed=0
	for j=1,180 do
		local dt=game:GetService("RunService").RenderStepped:Wait()
		elapsed+=dt
		list[j]=dt*1000
	end
	table.sort(list)
	return {fps=180/elapsed,p95ms=list[171]}
end
local delta=math.abs(sky.localHour()-game.Lighting.ClockTime)
assert(math.min(delta,24-delta)<.03,"Local clock drift")
return {groundSamples=checks,upperSamples=197,lights=lights,meshParts=meshes,triangles=tri,
	unique=art:GetAttribute("UniqueTriangles"),viewport=tostring(workspace.CurrentCamera.ViewportSize),
	performance=sampleFrame()}
