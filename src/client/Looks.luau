local Players=game:GetService("Players")
local C=require(game.ReplicatedStorage.Shared.Collection)
local F,R=CFrame.new,CFrame.Angles
local L={}
local library
local dressed={}
function L.tint(m,i)
	if not i or not C[i] then return end
	for _,v in m:GetChildren() do
		if v:IsA("MeshPart") then
			v.Color=Color3.fromHex(C[i][3])
			if C[i][5]=="Epic" then v.Material=Enum.Material.Metal v.Reflectance=.14 end
		end
	end
end
local function refresh(p)
	local ch=p.Character
	local old=dressed[p]
	if old then
		for _,entry in old do entry.item:Destroy() end
	end
	local entries={}
	dressed[p]=entries
	if not ch then return end
	for _,key in C.slots do
		local id=p:GetAttribute("Fit_"..key)
		if not id then continue end
		local mount=if key=="crown" or key=="visor" then ch:FindFirstChild("Head") else ch:FindFirstChild("UpperTorso")
		if not mount then continue end
		local m
		local offset=R(0,math.pi,0)
		if key=="aura" then
			m=Instance.new("Sparkles")
			m.SparkleColor=Color3.fromHex(C[id][3])
			m.Parent=mount
		else
			m=library[key]:Clone()
			L.tint(m,id)
			if key=="Comet" then offset=F(1.04,-.43,.47)*R(.8,0,.2) m:ScaleTo(.71)
			elseif key=="Fin" then offset=F(-1,-.29,.7)*R(0,0,.64) m:ScaleTo(.64) end
			m.Parent=ch
		end
		m.Name="RelayWear"
		table.insert(entries,{item=m,mount=mount,offset=offset})
	end
end
local function track(p)
	local function update()
		if p.Character then
			p.Character:WaitForChild("Head",6)
			p.Character:WaitForChild("UpperTorso",6)
			refresh(p)
		end
	end
	p.CharacterAdded:Connect(update)
	for _,slot in C.slots do p:GetAttributeChangedSignal("Fit_"..slot):Connect(function() refresh(p) end) end
	task.spawn(update)
end
function L.start(templates)
	library=templates
	for _,p in Players:GetPlayers() do track(p) end
	Players.PlayerAdded:Connect(track)
	Players.PlayerRemoving:Connect(function(p) dressed[p]=nil end)
	game:GetService("RunService").RenderStepped:Connect(function()
		for _,entries in dressed do
			for _,v in entries do
				if v.item.Parent and v.item:IsA("Model") then v.item:PivotTo(v.mount.CFrame*v.offset) end
			end
		end
	end)
end
function L.preview(panel,p,x,y,w,h)
	if not p or not p.Character then return end
	local view=Instance.new("ViewportFrame")
	view.Size=UDim2.fromOffset(w,h)
	view.Position=UDim2.fromOffset(x,y)
	view.BackgroundTransparency=1
	view.Ambient=Color3.fromRGB(215,206,243)
	view.LightColor=Color3.fromRGB(255,237,212)
	view.Parent=panel
	local char=p.Character
	local prev=char.Archivable
	char.Archivable=true
	local replica=char:Clone()
	char.Archivable=prev
	for _,v in replica:GetDescendants() do
		if v:IsA("LuaSourceContainer") or v:IsA("ParticleEmitter") or v:IsA("Sparkles") then v:Destroy()
		elseif v:IsA("BasePart") then v.Anchored=true v.LocalTransparencyModifier=0 end
	end
	replica:PivotTo(CFrame.identity)
	replica.Parent=view
	local cam=Instance.new("Camera",view)
	cam.FieldOfView=38
	cam.CFrame=CFrame.lookAt(Vector3.new(4,1,-11),Vector3.zero)
	view.CurrentCamera=cam
end
return L
