local Players=game:GetService("Players")
local C=require(game.ReplicatedStorage.Shared.Collection)
local Run=game:GetService("RunService")
local Mix=require(script.Parent.Mix)
local K=require(script.Parent.Kit)
local City={}
local stars={}
local stage
function City.refresh(data)
	for i,v in stars do v.Enabled=not data.stamps[tostring(i)] end
end
function City.start(art)
	for i,b in C.beacons do
		local a=Instance.new("Attachment",workspace.Terrain)
		a.WorldPosition=Vector3.new(b[1],(b[4] or 0)+5,b[2])
		local gui=Instance.new("BillboardGui",a)
		gui.Size=UDim2.fromOffset(66,54)
		gui.MaxDistance=75
		gui.Adornee=a
		K.box(gui,"Stamp",12,4,42,42,K.ink,"★",29,K.gold)
		stars[i]=gui
	end
	local burst=art:FindFirstChild("Burst")
	local start=burst:GetPivot()
	local t=0
	Run.Heartbeat:Connect(function(dt)
		t+=dt
		if t<.075 then return end
		t=0
		local p=Players.LocalPlayer.Character
		if not p or not p.PrimaryPart then return end
		local pos=p.PrimaryPart.Position
		if pos.X>900 then return end
		Mix.zone(if pos.Z>145 then "gardens" elseif pos.X< -100 then "murder_mystery" elseif pos.X>100 then "parkour" else "lobby")
		if K.motion then
			burst:PivotTo(start*CFrame.Angles(0,0,os.clock()*.2))
			for i,v in stars do v.StudsOffset=Vector3.new(0,.42*math.sin(os.clock()*2+i),0) end
		end
	end)
	for _,v in art:GetChildren() do
		if v.Name=="Crown" and v:GetPivot().Y< -120 then
			v:ScaleTo(2.1+math.sin(v:GetPivot().X)*.6)
		end
	end
end
return City
