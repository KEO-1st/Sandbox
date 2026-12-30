-- Studio solo client, start on the first platform. Set CourseIndex to 2 for Switchback.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer
local root=p.Character.PrimaryPart
local h=p.Character.Humanoid
local A=require(game.ReplicatedStorage.Shared.Activities)
local path=A.route(A.courses[p:GetAttribute("CourseIndex") or 1])
local origin=Vector3.new(root.Position.X,200,root.Position.Z)
assert(origin.X>1000 and math.abs(origin.Z)<1)
p:SetAttribute("CourseWalk","running")
task.spawn(function()
	for i=2,#path do
		local goal=origin+path[i]
		local function distance() return ((root.Position-goal)*Vector3.new(1,0,1)).Magnitude end
		h:MoveTo(goal)
		local t=os.clock()
		repeat task.wait() until distance()<9.55 or os.clock()-t>1
		h:ChangeState(Enum.HumanoidStateType.Jumping)
		task.wait(.42)
		repeat task.wait() until distance()<1.4 or os.clock()-t>1.35 or root.Position.X<1000
		task.wait(.24)
		if root.Position.X<1000 and i==#path then p:SetAttribute("CourseWalk","FINISHED") return end
		if distance()>3 then p:SetAttribute("CourseWalk","failed on jump "..(i-1)) return end
		p:SetAttribute("CourseWalk","landed "..(i-1))
	end
end)
return "running"
