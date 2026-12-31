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
	local id=p:GetAttribute("Fit_outfit")
	if not id or not C[id] then return end
	local function dress(name,key,offset)
		local mount=ch:FindFirstChild(name)
		if not mount then return end
		local m=library[key]:Clone()
		L.tint(m,id)
		if key=="Sleeve" or key=="Leg" or key=="Boot" then
			m:ScaleTo(math.clamp(mount.Size.X,.72,1.15))
		end
		m.Name="Outfit"
		m:PivotTo(mount.CFrame*offset)
		m.Parent=ch
		table.insert(entries,{item=m,mount=mount,offset=offset})
	end
	dress("Head",if id==8 then "crown" else "visor",R(0,math.pi,0))
	dress("UpperTorso","jacket",R(0,math.pi,0))
	dress("LowerTorso","Belt",F())
	for _,side in {"Left","Right"} do
		for _,seg in {"Upper","Lower"} do
			dress(side..seg.."Arm","Sleeve",F())
			dress(side..seg.."Leg","Leg",F())
		end
		dress(side.."Foot","Boot",F())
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
function L.build(model)
	for _,v in {{"Sleeve",1.07,1.11,1.09},{"Leg",1.09,1.05,1.09},{"Boot",1.12,.56,1.43},{"Belt",2.09,.43,1.12}} do
		model(v[1],function(g)
			local name,w,h,d=table.unpack(v)
			local boot=name=="Boot"
			local f=F(0,0,if boot then -.12 else 0)
			g:box(f,w,h,d,if name=="Leg" then "coal" else "white",.19)
			g:box(f*F(0,-h*.36,0),w+.052,.14,d+.052,"ink",.12)
			g:box(f*F(0,-h*.21,0),w+.06,.065,d+.06,"!white",.1)
			g:box(f*F(0,.06,-d/2),w*.54,h*.31,.09,"slate",.06)
		end)
	end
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
