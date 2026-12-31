local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Shared=game.ReplicatedStorage.Shared
local Geometry=require(Shared.Geometry)
local sculpt=require(Shared.Sculpt)
local Arena=require(Shared.Arena)
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local Horizon=require(script.Parent.Horizon)
local Looks=require(script.Parent.Looks)
local Mix=require(script.Parent.Mix)
local Stage={}
local camera=workspace.CurrentCamera
local library=Instance.new("Folder")
local templates={}
local world=Geometry.new(library,true,false)
local Replay=require(script.Parent.Replay)
local Motion=require(Shared.RouteMotion)
local ghost,movers,stamp
local current,scene,state,hand
local actors,props,hidden={},{},{}
local function model(id,fn)
	templates[id]=world:place(id,F(),fn)
end
function Stage.prepare()
	for _,name in {"Husk","Comet","Fin","visor","crown","jacket"} do
		model(name,function(g) sculpt(g,name,F(),1) end)
	end
	Looks.build(model)
	Looks.start(templates)
	for i=1,4 do model(i.."Prop",function(g) Arena.prop(g,i) end) end
end
local function instance(name)
	local item=templates[name]:Clone()
	item.Parent=scene
	return item
end
local function conceal(char)
	if hidden[char] then return end
	local items={}
	hidden[char]=items
	for _,v in char:GetDescendants() do
		if v:IsA("BasePart") or v:IsA("Decal") then
			items[v]=v.Transparency
			v.Transparency=1
		elseif v:IsA("ParticleEmitter") or v:IsA("Sparkles") or v:IsA("Trail") or v:IsA("Beam")
			or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Light") then
			items[v]=v.Enabled
			v.Enabled=false
			if v:IsA("ParticleEmitter") or v:IsA("Trail") then v:Clear() end
		elseif v:IsA("Humanoid") then
			items[v]=v.DisplayDistanceType
			v.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
		end
	end
end
-- EditableMesh memory is shared across all clones. Release a complete layer at
-- once, then restore only those templates when we come back from a match.
local layers={[3]=require(Shared.Street),[5]=require(Shared.Outskirts)}
local function dispose(model)
	local used={}
	for _,m in model:GetDescendants() do
		if m:IsA("MeshPart") and m.MeshContent.Object then used[m.MeshContent.Object]=true end
	end
	model:Destroy()
	for mesh in used do mesh:Destroy() end
end
local unloaded=false
local function unload()
	if unloaded then return end
	local bin=Instance.new("Folder")
	for _,model in workspace.SkyburstArt:GetChildren() do
		if layers[model:GetAttribute("Layer")] then model.Parent=bin end
	end
	dispose(bin)
	unloaded=true
end
local function restore()
	if not unloaded then return end
	local art=workspace.SkyburstArt
	local g=Geometry.new(art,true,false)
	for i,layer in layers do
		g.layer=i
		layer(g)
	end
	unloaded=false
end
local busy=false
local function schedule(fn)
	task.spawn(function()
		while busy do task.wait() end
		busy=true
		local ok,msg=pcall(fn)
		busy=false
		if not ok then
			warn("Festival art: ",msg)
			if current then game.ReplicatedStorage.Festival:FireServer("leave") end
		end
	end)
end
function Stage.clear(switching)
	current,state,hand=nil,nil,nil
	ghost,movers=nil,nil
	for _,items in hidden do
		for obj,v in items do
			if not obj.Parent then continue end
			if type(v)=="boolean" then obj.Enabled=v
			elseif obj:IsA("Humanoid") then obj.DisplayDistanceType=v
			else obj.Transparency=v end
		end
	end
	actors,props,hidden={},{},{}
	if scene then
		local art=scene:FindFirstChild("Circuit")
		if art then dispose(art) end
		scene:Destroy()
		scene=nil
	end
	if not switching then schedule(function() if not current then restore() end end) end
	camera.CameraType=Enum.CameraType.Custom
end
local function weapon(name)
	if hand then hand:Destroy() end
	hand=instance(name)
	Looks.tint(hand,Players.LocalPlayer:GetAttribute("Fit_"..name))
end
function Stage.begin(spec,role)
	Stage.clear(true)
	current=spec
	scene=Instance.new("Folder")
	scene.Name="FestivalArt"
	scene.Parent=workspace
	local holder=scene
	ghost=Replay.spawn(holder,spec)
	if spec.mode=="studio" then
		camera.CameraType=Enum.CameraType.Scriptable
		local focus=spec.origin
		if Players.LocalPlayer.Character then conceal(Players.LocalPlayer.Character) end
		camera.Focus=F(focus)
		camera.CFrame=CFrame.lookAt(focus+V(0,42,40),focus-V(0,0,-14))
	elseif spec.steps or spec.nodes then
		camera.Focus=F(spec.origin+V(0,3,0))
		camera.CFrame=CFrame.lookAt(spec.origin+V(0,14,16),spec.origin+V(0,2,-6))
	else
		local root=Players.LocalPlayer.Character and Players.LocalPlayer.Character.PrimaryPart
		if root then
			local dir=root.Position-spec.origin
			dir=Vector3.new(dir.X,0,dir.Z)
			dir=if dir.Magnitude<.1 or dir.Magnitude>60 then Vector3.zAxis else dir.Unit
			camera.CFrame=CFrame.lookAt(root.Position+dir*8+V(0,5,0),root.Position-dir*5)
		end
		if spec.mode=="zombie_survival" or role=="Sheriff" then weapon("Comet")
		elseif role=="Murderer" then weapon("Fin") end
	end
	schedule(function()
		if scene~=holder then return end
		unload()
		Horizon(holder,spec)
		local art=Arena.build(spec,true)
		if scene~=holder then dispose(art) return end
		art.Parent=holder
		if spec.steps then movers=Motion.index(art) end
	end)
end
function Stage.rebuild(spec)
	if not current or current.mode~="studio" then return end
	current=spec
	local holder=scene
	schedule(function()
		if scene~=holder or current~=spec then return end
		local old=holder:FindFirstChild("Circuit")
		if old then dispose(old) end
		local art=Arena.build(spec,true)
		if scene~=holder then dispose(art) else art.Parent=holder end
	end)
end
function Stage.hit(id,pos,blade)
	if not current then return end
	local player=Players:GetPlayerByUserId(id)
	local root=player and player.Character and player.Character.PrimaryPart
	if not root then return end
	Mix.fire(blade)
	if player==Players.LocalPlayer and hand then
		local name=if blade then "Fin" else "Comet"
		if hand.Name~=name then weapon(name) end
	end
	local b=current.origin+pos
	local anchor=Instance.new("Attachment")
	anchor.Parent=workspace.Terrain
	anchor.WorldPosition=b
	local muzzle=Instance.new("Attachment")
	muzzle.Parent=root
	muzzle.Position=V(1.25,0,-1)
	local beam=Instance.new("Beam")
	beam.Attachment0=muzzle
	beam.Attachment1=anchor
	beam.Width0=if blade then 1 else .19
	beam.Width1=.06
	beam.FaceCamera=true
	beam.Color=ColorSequence.new(if blade then Color3.fromRGB(88,255,209) else Color3.fromRGB(255,207,79))
	beam.LightEmission=1
	beam.Parent=muzzle
	game.Debris:AddItem(anchor,.13)
	game.Debris:AddItem(muzzle,.12)
end
function Stage.update(packet)
	if not current then return end
	local circuit=scene:FindFirstChild("Circuit")
	local reactor=circuit and circuit:FindFirstChild("Reactor")
	if reactor and packet.storm and reactor:GetAttribute("Phase")~=packet.storm then
		reactor:SetAttribute("Phase",packet.storm)
		for _,part in reactor:GetChildren() do
			if part:IsA("BasePart") then
				part.Color=Color3.fromHex(({Safe="54CAFF",Charging="FFBE26",Live="FF2255"})[packet.storm])
				part.Transparency=if packet.storm=="Safe" then .68 else 0
			end
		end
	end
	state=packet
	stamp=os.clock()
	local live={}
	for _,e in packet.enemies do
		live[e.id]=true
		local item=actors[e.id]
		if not item then
			item=instance("Husk")
			item:ScaleTo(e.size)
			local tint=({Fire="FF703D",Frost="62ECFF",Toxic="AFF346",Electric="F5B2FF",Titan="FF626C"})[e.kind]
			if tint then
				local aura=Instance.new("Highlight",item)
				aura.FillColor=Color3.fromHex(tint)
				aura.OutlineColor=aura.FillColor
				aura.FillTransparency=.66
				aura.DepthMode=Enum.HighlightDepthMode.Occluded
			end
			Mix.growl(e.pos+current.origin)
			actors[e.id]=item
			local tag=Instance.new("BillboardGui")
			tag.Name="Health"
			tag.Adornee=item:FindFirstChildOfClass("MeshPart")
			tag.Size=UDim2.fromOffset(83,18)
			tag.StudsOffsetWorldSpace=V(0,e.size*3.3,0)
			tag.Parent=item
			local label=Instance.new("TextLabel")
			label.Font=Enum.Font.GothamBold
			label.TextColor3=if e.kind=="Frost" then Color3.fromRGB(93,230,255) else Color3.new(1,1,1)
			label.TextSize=12
			label.BackgroundColor3=Color3.fromRGB(42,26,67)
			label.Size=UDim2.fromScale(1,1)
			label.Parent=tag
		end
		item.Health.TextLabel.Text=e.kind.."  "..e.hp
	end
	for id,item in actors do
		if not live[id] then item:Destroy() actors[id]=nil end
	end
	local present={}
	for _,row in packet.people do
		local p=Players:GetPlayerByUserId(row.id)
		local char=p and p.Character
		if char and (row.prop>0 or not row.alive and current.mode~="zombie_survival") then
			present[char]=true
			conceal(char)
			local prop=props[char]
			local key=row.prop.."Prop"
			if prop and (prop.Name~=key or not row.alive) then
				prop:Destroy()
				props[char]=nil
			end
			if row.alive and not props[char] then props[char]=instance(key) end
		end
	end
	for char,item in props do
		if not present[char] then item:Destroy() props[char]=nil end
	end
	if current.mode=="studio" then return end
	if packet.hp<=0 then
		camera.CameraType=Enum.CameraType.Scriptable
		camera.CFrame=CFrame.lookAt(current.origin+V(0,78,38),current.origin)
	elseif camera.CameraType==Enum.CameraType.Scriptable and current.mode=="zombie_survival" then camera.CameraType=Enum.CameraType.Custom
	elseif camera.CameraType==Enum.CameraType.Scriptable and current.mode=="hide_seek"
		and packet.seconds>=15 then camera.CameraType=Enum.CameraType.Custom end
end
Run.RenderStepped:Connect(function(dt)
	if not current then return end
	local char=Players.LocalPlayer.Character
	if char and hand then
		local palm=char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
		if palm then hand:PivotTo(palm.CFrame*R(0,math.pi,0)) end
	end
	for ch,obj in props do
		if ch.Parent and ch.PrimaryPart then obj:PivotTo(ch.PrimaryPart.CFrame) else obj:Destroy() props[ch]=nil end
	end
	if not state then return end
	if movers then Motion.step(movers,current.map,workspace:GetServerTimeNow()) end
	if ghost and state.seconds>0 then Replay.step(ghost,state.seconds+os.clock()-stamp) end
	for _,e in state.enemies do
		local item=actors[e.id]
		local pos=current.origin+e.pos+V(0,math.sin(os.clock()*8+e.id)*.19,0)
		local goal=CFrame.lookAt(pos,pos-(e.dir or Vector3.zAxis))*R(0,0,.09*math.sin(os.clock()*7+e.id))
		local last=item:GetPivot()
		item:PivotTo(if (last.Position-pos).Magnitude>9 then goal else last:Lerp(goal,math.min(1,dt*16)))
	end
end)
return Stage
