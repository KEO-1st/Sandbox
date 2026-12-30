--!strict
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
require(shared:WaitForChild("Content"))
print("[Sandbox] Client content ready")

local clock=require(shared:WaitForChild("SkyLight"))
clock.start()
local camera=workspace.CurrentCamera
camera.FieldOfView=78
-- Aim once at the stage as the default Roblox camera acquires the R15 character.
task.spawn(function()
	local player=game:GetService("Players").LocalPlayer
	local character=player.Character or player.CharacterAdded:Wait()
	local root=character:WaitForChild("HumanoidRootPart")
	local run=game:GetService("RunService")
	repeat run.RenderStepped:Wait() until camera.CameraSubject and camera.CameraType==Enum.CameraType.Custom
	if (root.Position-Vector3.new(0,4,32)).Magnitude<10 then
		local focus=root.Position+Vector3.new(0,1.5,0)
		camera.Focus=CFrame.new(focus)
		camera.CFrame=CFrame.lookAt(focus+Vector3.new(0,-.35,13),focus)
	end
end)
local build=require(shared:WaitForChild("Skyburst"))
local art=build(true,false)
art.Parent=workspace
require(script.Parent:WaitForChild("City")).start(art)
print("[Skyburst] Art ready",art:GetAttribute("PlacedTriangles"))
require(script.Parent:WaitForChild("Festival"))()
