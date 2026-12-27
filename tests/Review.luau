-- Run in Studio's Client during solo Play after the terrace preview loads.
local m=workspace.TideCourt
local seen={}
local meshes,unique,instances,lamps=0,0,0,0
for _,p in m:GetDescendants() do
	if p:IsA("MeshPart") then
		local mesh=assert(p.MeshContent.Object,p.Name)
		local faces=p:GetAttribute("Triangles")
		assert(mesh.FixedSize and #mesh:GetFaces()==faces and p.Anchored and not p.CanCollide)
		meshes+=1
		instances+=faces
		if not seen[mesh] then
			unique+=faces
			seen[mesh]=true
		end
	elseif p.Name=="Solace" then
		assert(math.abs(p:GetExtentsSize().Y-9.525)<.01 and p.Opal.PointLight.Enabled)
		lamps+=1
	end
end
assert(lamps==4)
for i=1,36 do
	local a=math.rad(10*i)
	local hit=workspace:Raycast(Vector3.new(12*math.cos(a),104,12*math.sin(a)),Vector3.new(0,-6,0))
	assert(hit and hit.Instance.Name=="WalkSurface" and math.abs(hit.Position.Y-100)<.05,i)
end
local camera=workspace.CurrentCamera
local sample={}
local elapsed=0
for i=1,180 do
	local dt=game:GetService("RunService").RenderStepped:Wait()
	sample[i]=dt*1000
	elapsed+=dt
end
table.sort(sample)
return {meshParts=meshes,lamps=lamps,uniqueTriangles=unique,instancedTriangles=instances,
	fps=180/elapsed,p95ms=sample[171],viewport=tostring(camera.ViewportSize)}
