-- Solo client Studio check. Reposition between routes, walk each leg at normal speed.
assert(game:GetService("RunService"):IsStudio())
local player=game.Players.LocalPlayer
local rig=player.Character
local human=rig.Humanoid
assert(human.RigType==Enum.HumanoidRigType.R15)
local cases={
	{"The Pulse",{0,30},{0,0},{0,-15}},
	{"Nightshift",{-6,0},{-37,0},{-49,-9}},
	{"Hideaway",{-131,16},{-152,16},{-164,23}},
	{"Sky Rush",{6,0},{37,0},{49,-9}},
	{"Overdrive",{142,-80},{142,-101},{135,-112}},
	{"Creator Yard",{0,-139},{0,-163}},
	{"Market Street",{0,36},{0,76},{0,115}},
	{"Tide Gardens",{0,121},{0,156},{0,168}},
	{"West ramp",{-106,114},{-106,74,12},{-106,42,19}},
	{"Skybridge",{-103,-78,19},{-48,-78,19},{8,-78,19}},
	{"East descent",{106,-78,19},{106,-119,9},{106,-155}},
	{"Velocity Loop",{130,115},{159,109,9},{184,95,18}},
}
local function pos(p) return Vector3.new(p[1],p[3] or 0,p[2]) end
local result={}
player:SetAttribute("SkyburstWalk","Starting")
task.spawn(function()
	for _,case in cases do
		local start=pos(case[2])
		rig:PivotTo(CFrame.new(start+Vector3.new(0,4,0)))
		rig.PrimaryPart.AssemblyLinearVelocity=Vector3.zero
		task.wait(.35)
		local ok=true
		for i=3,#case do
			local goal=pos(case[i])
			human:MoveTo(goal)
			if not human.MoveToFinished:Wait() or (rig.PrimaryPart.Position-goal).Magnitude>5 then
				ok=false
				break
			end
		end
		table.insert(result,case[1]..if ok then " OK" else " FAIL "..tostring(rig.PrimaryPart.Position))
		player:SetAttribute("SkyburstWalk",table.concat(result," | "))
	end
	player:SetAttribute("SkyburstWalk","DONE "..table.concat(result," | "))
end)
return "started"
