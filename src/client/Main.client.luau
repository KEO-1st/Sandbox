--!strict
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
require(shared:WaitForChild("Content"))
print("[Sandbox] Client content ready")

local clock=require(shared:WaitForChild("SkyLight"))
clock.start()
local player=game:GetService("Players").LocalPlayer
local camera=workspace.CurrentCamera
camera.FieldOfView=76
local build=require(shared:WaitForChild("Skyburst"))
local art=build(true,false)
art.Parent=workspace
print("[Skyburst] Art ready",art:GetAttribute("PlacedTriangles"))
