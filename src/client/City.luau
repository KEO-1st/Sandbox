local Players=game:GetService("Players")
local C=require(game.ReplicatedStorage.Shared.Collection)
local Run=game:GetService("RunService")
local Mix=require(script.Parent.Mix)
local K=require(script.Parent.Kit)
local City={}
local stars={}
local function particles(pos,water)
	local a=Instance.new("Attachment",workspace.Terrain)
	a.WorldPosition=pos
	local fx=Instance.new("ParticleEmitter",a)
	fx.Rate=if water then 18 else 3
	fx.Speed=if water then NumberRange.new(6,14) else NumberRange.new(2,6)
	fx.Acceleration=if water then Vector3.new(0,-14,0) else Vector3.new(.6,1,0)
	fx.SpreadAngle=Vector2.new(35,35)
	fx.Lifetime=NumberRange.new(1,2.6)
	fx.LightEmission=.85
	fx.Transparency=NumberSequence.new(.15,1)
	fx.Size=NumberSequence.new(if water then .79 else .43,0)
	fx.Color=ColorSequence.new(if water then Color3.fromRGB(88,222,255) else Color3.fromRGB(255,185,56),Color3.fromRGB(255,248,231))
	return fx
end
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
	local effects={particles(Vector3.new(0,5,181),true)}
	for _,s in {-1,1} do
		table.insert(effects,particles(Vector3.new(s*22,2,-24),false))
		table.insert(effects,particles(Vector3.new(s*7,1,181),true))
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
		for _,fx in effects do fx.Enabled=K.motion and (fx.Parent.WorldPosition-pos).Magnitude<90 end
		if K.motion then
			burst:PivotTo(start*CFrame.Angles(0,0,os.clock()*.2))
			for i,v in stars do v.StudsOffset=Vector3.new(0,.42*math.sin(os.clock()*2+i),0) end
		end
	end)

end
return City
