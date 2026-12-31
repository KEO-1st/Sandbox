local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local A=require(RS.Shared.Activities)
local Stage=require(script.Parent.Stage)
local remote=RS:WaitForChild("Festival")
local player=Players.LocalPlayer
local C=Color3.fromHex
local ink,cream,mint,pink,slate,gold="211C3B","FFF7E9","69F5DA","FF7196","413A68","FFCB64"
local gui=Instance.new("ScreenGui")
gui.Name="Skyburst"
gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=player.PlayerGui
local K=require(script.Parent.Kit)
local Mix=require(script.Parent.Mix)
local Dashboard=require(script.Parent.Dashboard)
local Atelier=require(script.Parent.Atelier)
local box,pin=K.box,K.pin
ink,cream,mint,pink,slate,gold=K.ink,K.white,K.mint,K.pink,K.line,K.gold
local crew,offer,catalog,result={},nil,{},nil
local scales={}
local function scale(o)
	table.insert(scales,Instance.new("UIScale",o))
end
local function send(...) remote:FireServer(...) end
local profile,boards={},{}
local mode,active,packet,queued,role,menu
local function toggle() end
local bar=box(gui,"Bar",15,10,320,54,ink)
pin(bar,.5,1,0,-19)
scale(bar)
box(bar,"Go",6,6,104,42,mint,"PLAY   M",16,ink,function() toggle("all") end)
local coins=box(bar,"Coins",217,7,94,40,nil,"–",16,gold,function() toggle("locker") end)
local level=box(bar,"Profile",116,6,100,42,K.deep,"LV 1",15,cream,function() toggle("locker") end)
local hud=box(gui,"Race",0,0,370,64,ink)
pin(hud,.5,0,0,9)
scale(hud)
local title=box(hud,"Title",5,6,360,24,nil,"",17,mint)
local caption=box(hud,"Info",4,32,362,24,nil,"",14)
local hp=box(hud,"Gauge",9,58,352,4,mint)
local quit=box(gui,"Leave",0,0,87,38,pink,"EXIT",14,ink,function() send("leave") end)
pin(quit,1,0,-12,10)
scale(quit)
local controls=box(gui,"Actions",0,0,480,53,ink)
pin(controls,.5,1,0,-53)
scale(controls)
local notice=box(gui,"Notice",0,0,365,43,ink,"",16,gold)
pin(notice,.5,0,0,83)
scale(notice)
local blackout=box(gui,"Blind",0,0,1,1,ink,"",27,mint)
blackout.Size=UDim2.fromScale(1,1)
blackout.Visible=false
blackout.ZIndex=4
quit.ZIndex=6
notice.ZIndex=8
local panel=box(gui,"Browser",0,0,851,466,ink)
pin(panel,.5,.5,0,0)
scale(panel)
local function resize()
	local view=workspace.CurrentCamera.ViewportSize
	local factor=math.clamp(math.min(view.X/470,view.Y/470),.53,1)
	for _,v in scales do v.Scale=factor end
	panel.UIScale.Scale=math.clamp(math.min((view.X-20)/851,(view.Y-74)/466),.31,1.19)
	controls.UIScale.Scale=math.min(factor,(view.X-50)/480)
end
resize()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
local function clear(o)
	for _,v in o:GetChildren() do if v:IsA("GuiObject") then v:Destroy() end end
end
local serial=0
local function toast(msg)
	serial+=1
	local stamp=serial
	notice.Text=msg
	notice.Visible=true
	task.delay(3,function() if stamp==serial then notice.Visible=false end end)
end
local chat=game:GetService("TextChatService")
local savedChat={}
local starter=game:GetService("StarterGui")
local function unobstruct(hide)
	if hide then
		if savedChat.core==nil then savedChat.core=starter:GetCoreGuiEnabled(Enum.CoreGuiType.Chat) end
		starter:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)
	elseif savedChat.core~=nil then
		starter:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,savedChat.core)
		savedChat.core=nil
	end
	for _,key in {"ChatWindowConfiguration","ChatInputBarConfiguration"} do
		local option=chat:FindFirstChildOfClass(key)
		if not option then continue end
		if hide then
			if savedChat[key]==nil then savedChat[key]=option.Enabled end
			option.Enabled=false
		elseif savedChat[key]~=nil then option.Enabled=savedChat[key] savedChat[key]=nil end
	end
end
local function base()
	unobstruct(false)
	bar.Visible=not active and not queued
	hud.Visible=not bar.Visible
	quit.Visible=hud.Visible
	panel.Visible=false
	controls.Visible=false
	blackout.Visible=false
	menu=nil
end
base()
notice.Visible=false
local function actions(list)
	clear(controls)
	controls.Visible=#list>0
	local w=470/math.max(1,#list)
	for i,a in list do
		box(controls,a[2]..i,7+(i-1)*w,6,w-4,41,if i==1 then mint else gold,a[1],14,ink,function() send(a[2],a[3]) end)
	end
end
local function render(key,note,refresh)
	if active or queued then return end
	unobstruct(true)
	panel.Visible=true
	bar.Visible=false
	menu=key
	if note then toast(note) end
	if key=="market" then key="locker" menu=key end
	if A[key] and not refresh then send("catalog") end
	Dashboard.show(panel,key,profile,boards,crew,offer,catalog,render,send,base,result)
	if K.motion and not refresh then
		panel.Position=UDim2.new(.5,0,.5,17)
		game.TweenService:Create(panel,TweenInfo.new(.16,Enum.EasingStyle.Quad),{Position=UDim2.fromScale(.5,.5)}):Play()
	end
end
toggle=function(key)
	if active or queued then return end
	if panel.Visible and (menu==key or key=="all") then base() else render(key) end
end
local unlock=box(gui,"Unlock",0,0,180,40,gold,"Unlock   [G]",16,ink,function() send("unlock") end)
pin(unlock,.5,.67,0,0)
unlock.Visible=false
local combat={{"Fire","fire",false},{"Blade","fire",true},{"Load","reload"},{"Pulse","pulse"},{"Rescue","revive"}}
local function begin(spec,assignment)
	active,queued,role,mode,packet=spec,nil,assignment,spec.mode,nil
	base()
	notice.Visible=false
	title.Text=A[mode].title
	caption.Text=A[mode].maps[spec.map]
	if mode=="parkour" then
		actions({{"Reset to checkpoint  [R]","retry"}})
	elseif mode=="studio" then
		unobstruct(true)
		hud.Visible=false
	elseif mode=="zombie_survival" then
		actions(combat)
	elseif role=="Hider" then actions({{"Change prop  [Q]","prop"}})
	elseif role~="Innocent" then
		actions({{(if role=="Seeker" then "Tag" elseif role=="Sheriff" then "Shoot" else "Strike").." closest  [F]","fire"}})
	end
	Stage.begin(spec,role)
	Mix.zone(mode)
	if mode=="studio" then Atelier.open(gui,spec,send) end
end
local function update(s)
	if not active then return end
	Stage.update(s)
	unlock.Visible=s.near~=nil
	hp.Size=UDim2.fromOffset(352*s.hp/s.maxHP,4)
	hp.BackgroundColor3=C(if s.hp<30 then pink else mint)
	if mode=="parkour" then
		title.Text=("%s    /    %.2f s"):format(if active.author then active.author elseif active.practice then "Test run" else A[mode].maps[active.map],s.seconds)
		caption.Text=if s.seconds==0 then (if active.ghost then "Race your mint ghost" else "Move forward to start") else ("Jump  %d / %d    •    Follow the arrows"):format(s.step-1,if active.nodes then #active.nodes-1 else #active.steps)
	elseif mode=="studio" then
		return
	elseif mode=="zombie_survival" then
		if packet and packet.hp>s.hp then Mix.hurt() end
		if packet and packet.wave~=s.wave then Mix.reward(true) end
		if packet and packet.reload==0 and s.reload>0 then Mix.reload() end
		title.Text="WAVE "..s.wave.."    /    "..s.hp.." HP    /    "..s.kills.." KOs"
		local ammo=if s.reload>0 then "Reload "..math.ceil(s.reload) else s.ammo.." / "..s.mag
		caption.Text=if s.rest then "Next wave in "..s.rest else ammo.."   •   Pulse "..(if s.pulse>0 then math.ceil(s.pulse).."s" else "ready").."   "..(s.alert or "")
		if packet and s.upgrade~=packet.upgrade then
			if s.upgrade then actions({{"Damage","boost",1},{"Health","boost",2},{"Crit dmg","boost",3},{"Speed","boost",4},{"Headshot","boost",5}})
			else actions(combat) end
		end
	else
		title.Text=role.."    /    "..s.remaining.."s"
		caption.Text=if role=="Hider" then "Blend in with the market" elseif role=="Seeker" then "Find and tag the hidden players"
			elseif role=="Innocent" then "Stay alive until time runs out" elseif s.seconds<5 then "Get ready…" else "Check your target before attacking"
		blackout.Visible=role=="Seeker" and s.seconds<15
		blackout.Text="Seek in  "..math.ceil(15-s.seconds)
	end
	if s.hazard then caption.Text="PULSE   /   Avoid every third pad" hp.BackgroundColor3=C(pink) end
	if s.hp<=0 then
		controls.Visible=false
		caption.Text=if s.down and s.down>0 then "Downed   /   Rescue window "..math.ceil(s.down).."s" else "Spectating   /   Exit to return"
	elseif packet and packet.hp<=0 and mode=="zombie_survival" then actions(combat) end
	packet=s
end
return function()
	Stage.prepare()
	remote.OnClientEvent:Connect(function(cmd,a,b,c,d)
		if cmd=="profile" then
			profile,boards=a,b
			coins.Text="Locker"
			if not a.settings then return end
			level.Text="LV "..a.level
			K.motion=a.settings.motion==1
			K.contrast=a.settings.contrast==1
			Mix.settings(a.settings)
			if menu then render(menu,nil,true) end
			if c then toast(c) end
		elseif cmd=="result" then
			result=a
			Mix.reward(a.title~="Round over")
			render("result")
		elseif cmd=="toast" then toast(a)
		elseif cmd=="crew" then crew=a offer=nil if menu then render(menu,nil,true) end
		elseif cmd=="offer" then
			offer={id=a,kind=b,name=c}
			toast(c.." invited you. Press M to join.")
			if menu then render(menu,nil,true) end
		elseif cmd=="charts" then Dashboard.scores=a Dashboard.source=b Dashboard.course=c if menu and A[menu] then render(menu,nil,true) end
		elseif cmd=="catalog" then catalog=a if menu and A[menu] then render(menu,nil,true) end
		elseif cmd=="design" and mode=="studio" and active then active=a Stage.rebuild(a) Atelier.update(a)
		elseif cmd=="queue" then
			queued=a
			base()
			title.Text=a or ""
			caption.Text=if d then "Starting in "..d elseif b then ("Waiting for players   %d / %d"):format(b,c) else ""
		elseif cmd=="begin" then begin(a,b)
		elseif cmd=="state" then update(a)
		elseif cmd=="pulse" then Stage.pulse(a)
		elseif cmd=="hit" then Stage.hit(a,b,c)
		elseif cmd=="home" then
			unlock.Visible=false
			Atelier.close()
			Stage.clear()
			queued,active,packet=nil,nil,nil
			base()
		end
	end)
	send("ready")
	local input=game:GetService("UserInputService")
	input.InputBegan:Connect(function(e,used)
		if used then return end
		local key=e.KeyCode.Name
		if key=="M" or key=="ButtonY" then toggle("all") end
		if not active or mode=="studio" or (mode=="parkour" and key~="R") then return end
		if key=="F" or key=="ButtonR2" then send("fire",false)
		elseif e.UserInputType==Enum.UserInputType.MouseButton1 then
			local root=player.Character and player.Character.PrimaryPart
			local ray=player:GetMouse().UnitRay
			local aim
			if root then
				local spot=ray.Origin+ray.Direction*46
				local closest=math.huge
				for _,enemy in (packet and packet.enemies or {}) do
					local v=active.origin+enemy.pos-ray.Origin
					local t=ray.Direction:Dot(v)
					local miss=(v-ray.Direction*t).Magnitude
					if t>0 and miss<closest then spot=ray.Origin+ray.Direction*t closest=miss end
				end
				aim=(spot-root.Position).Unit
			end
			send("fire",false,aim)
		elseif key=="Q" then send(if role=="Hider" then "prop" else "fire",true)
		elseif key=="R" then send(if mode=="parkour" then "retry" else "reload")
		elseif key=="G" then send("unlock")
		elseif key=="E" then send("pulse")
		elseif key=="T" then send("revive") end
	end)
	local function invite(p)
		if p==player then return end
		local function attach(ch)
			local root=ch:WaitForChild("HumanoidRootPart",10)
			if not root then return end
			local prompt=Instance.new("ProximityPrompt")
			prompt.ActionText="Invite to play"
			prompt.ObjectText=p.DisplayName
			prompt.MaxActivationDistance=8
			prompt.HoldDuration=.35
			prompt.Triggered:Connect(function() if not active then send("invite",p.UserId) end end)
			prompt.Parent=root
			while root.Parent do
				prompt.Enabled=not active and not queued and not menu and root.Position.X<900
				task.wait(.4)
			end
		end
		p.CharacterAdded:Connect(attach)
		if p.Character then task.spawn(attach,p.Character) end
	end
	Players.PlayerAdded:Connect(invite)
	for _,p in Players:GetPlayers() do invite(p) end
	local last
	while task.wait(.25) do
		local root=player.Character and player.Character.PrimaryPart
		if active or queued or not root then continue end
		local near
		for _,id in A.order do
			if (root.Position-A[id].gate).Magnitude<9 then near=id break end
		end
		if near and near~=last and not menu then render(near) end
		if not near and last and menu==last then base() end
		last=near
	end
end
