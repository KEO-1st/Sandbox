local base=Vector3.new(0,100,0)
local old=workspace:FindFirstChild("Solace")
assert(not old or old:GetAttribute("SandboxPreview"))
stage:SetAttribute("SandboxPreview",true)
for _,part in stage:GetChildren() do
	if part.Name=="Opal" or part.Name=="Lagoon" then
		part.Material=Enum.Material.Neon
		part.CastShadow=false
	elseif part.Name=="Champagne" or part.Name=="Basalt" then
		part.Material=Enum.Material.Metal
	end
end
local lamp=stage.Opal
local light=Instance.new("PointLight")
light.Color=Color3.fromRGB(255,224,173)
light.Brightness=1.65
light.Range=13
light.Parent=lamp
stage.WorldPivot=CFrame.identity
stage:PivotTo(CFrame.new(base))
local size=stage:GetExtentsSize()
assert(math.abs(size.Y-9.525)<.01 and math.abs(size.X-3.591)<.01,tostring(size))
if old then old:Destroy() end
stage.Name="Solace"
stage.Parent=workspace
local cam=workspace.CurrentCamera
cam.FieldOfView=35
cam.Focus=CFrame.new(base+Vector3.new(0,4.95,0))
game.Lighting.ClockTime=16
game.Lighting.ExposureCompensation=-.65
cam.CFrame=CFrame.lookAt(base+Vector3.new(6,2,17),base+Vector3.new(0,4.95,0))
return "OK "..tostring(size)
