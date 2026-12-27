local old=workspace:FindFirstChild("TideCourt")
assert(not old or old:GetAttribute("SandboxPreview"))
local lamp=workspace.Solace
assert(lamp:GetAttribute("SandboxPreview"))
local origin=Vector3.new(0,100,0)
stage:SetAttribute("SandboxPreview",true)
for _,p in stage:GetChildren() do
	if p.Name=="Champagne" or p.Name=="Basalt" then
		p.Material=Enum.Material.Metal
	elseif p.Name=="Lagoon" or p.Name=="Opal" then
		p.Material=Enum.Material.Neon
		p.CastShadow=false
	elseif p.Name=="Tidal" then
		p.Color=Color3.fromRGB(12,162,175)
		p.Material=Enum.Material.SmoothPlastic
		p.Reflectance=.075
	elseif p.Name=="Spray" then
		p.Material=Enum.Material.Neon
		p.Transparency=.43
		p.CastShadow=false
	elseif p.Name=="Glazing" then
		p.Transparency=.52
		p.CastShadow=false
	elseif p.Name=="Cirrus" then
		p.CastShadow=false
		p.Color=Color3.fromRGB(227,238,255)
		p.Material=Enum.Material.SmoothPlastic
	elseif p.Name:match("^Leaf") or p.Name:match("^Bloom") then
		p.DoubleSided=true
	end
end
local function proxy(cf,size)
	local p=Instance.new("Part")
	p.Name="WalkSurface"
	p.Size=size
	p.CFrame=cf
	p.Transparency=1
	p.Anchored=true
	p.CastShadow=false
	p.CanTouch=false
	p.Parent=stage
end
for i=0,11 do
	local yaw=CFrame.Angles(0,math.pi*i/12,0)
	proxy(yaw*CFrame.new(0,-.5,0),Vector3.new(51.6,1,6.76))
	proxy(yaw*CFrame.new(0,-.05,0),Vector3.new(18.85,1,2.46))
end
-- Collision follows the annular beds, gallery screen and glazing. No mesh hulls.
local function barrier(a,b,r,depth,height)
	local steps=math.ceil((b-a)*r/5)
	local span=(b-a)/steps
	for i=1,steps do
		local yaw=CFrame.Angles(0,a+(i-.5)*span,0)
		proxy(yaw*CFrame.new(r*math.cos(span/2),height/2,0),
			Vector3.new(depth,height,2*r*math.sin(span/2)+.12))
	end
end
barrier(0,2*math.pi,25.7,.52,2.7)
barrier(2.01,3.34,24.4,1,11)
for _,bed in {{-.37,1.22,16.4},{1.79,3.47,18.9},{3.79,4.32,14},{5.09,5.72,16.2}} do
	barrier(bed[1],bed[2],bed[3]-.7,1.65,1.5)
	barrier(bed[1],bed[2],bed[3]+1.3,2,3.6)
end
proxy(CFrame.new(0,.76,0),Vector3.new(3.4,1.52,3.4))
local spawn=Instance.new("SpawnLocation")
spawn.Name="ReviewStart"
spawn.Anchored=true
spawn.CanCollide=false
spawn.Transparency=1
spawn.Duration=0
spawn.Size=Vector3.new(2,.1,2)
spawn.Position=Vector3.new(0,.1,15)
spawn.Parent=stage
stage.WorldPivot=CFrame.identity
stage:PivotTo(CFrame.new(origin))
for i,pose in {{6.3,9.7,0},{-11.4,3.6,0},{6,-10.4,2.4},{-10.1,-7.2,1}} do
	local instance=if i==1 then lamp else lamp:Clone()
	instance:PivotTo(CFrame.new(origin+Vector3.new(pose[1],0,pose[2]))*CFrame.Angles(0,pose[3],0))
	instance.Opal.PointLight.Brightness=.68
	instance.Parent=stage
end
if old then old:Destroy() end
stage.Name="TideCourt"
stage.Parent=workspace
local lighting=game.Lighting
lighting.LightingStyle=Enum.LightingStyle.Realistic
lighting.ClockTime=8.1
lighting.GeographicLatitude=24
lighting.Brightness=2.55
lighting.ExposureCompensation=-.43
lighting.GlobalShadows=true
lighting.OutdoorAmbient=Color3.fromRGB(100,125,155)
lighting.Ambient=Color3.fromRGB(75,90,129)
lighting.EnvironmentDiffuseScale=.4
lighting.EnvironmentSpecularScale=.6
local function effect(kind)
	local e=lighting:FindFirstChild("Tide"..kind) or Instance.new(kind)
	e.Name="Tide"..kind
	e.Parent=lighting
	return e
end
local air=effect("Atmosphere")
air.Density=.31
air.Offset=.1
air.Color=Color3.fromRGB(195,229,255)
air.Decay=Color3.fromRGB(183,197,226)
air.Haze=1
air.Glare=.3
local bloom=effect("BloomEffect")
bloom.Threshold=1.22
bloom.Intensity=.27
bloom.Size=22
local cam=workspace.CurrentCamera
cam.FieldOfView=55
cam.Focus=CFrame.new(-1,104,-2)
cam.CFrame=CFrame.lookAt(Vector3.new(1,107.7,23),cam.Focus.Position)
return "OK "..#stage:GetDescendants().." instances"
