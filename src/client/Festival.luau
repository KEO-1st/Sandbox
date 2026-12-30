local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local A=require(RS.Shared.Activities)
local modes=require(RS.Shared.Content).modes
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
local function box(parent,name,x,y,w,h,bg,text,size,fg,fn)
	local o=Instance.new(if fn then "TextButton" elseif text then "TextLabel" else "Frame")
	o.Name=name
	o.Position=UDim2.fromOffset(x,y)
	o.Size=UDim2.fromOffset(w,h)
	o.BorderSizePixel=0
	if bg then
		o.BackgroundColor3=C(bg)
		local corner=Instance.new("UICorner")
		corner.CornerRadius=UDim.new(0,11)
		corner.Parent=o
	else o.BackgroundTransparency=1 end
	if text then
		o.Text=text
		o.Font=Enum.Font.GothamBold
		o.TextColor3=C(fg or cream)
		o.TextSize=size or 15
		o.TextWrapped=true
	end
	if fn then o.Activated:Connect(fn) end
	o.Parent=parent
	return o
end
local function pin(o,x,y,dx,dy)
	o.AnchorPoint=Vector2.new(x,y)
	o.Position=UDim2.new(x,dx,y,dy)
end
local scales={}
local function scale(o)
	table.insert(scales,Instance.new("UIScale",o))
end
local function send(...) remote:FireServer(...) end
local profile,boards={},{}
local mode,active,packet,queued,role,menu
local function toggle() end
local bar=box(gui,"Bar",15,10,165,46,ink)
pin(bar,.5,1,0,-19)
scale(bar)
box(bar,"Go",5,5,82,36,mint,"PLAY",16,ink,function() toggle("all") end)
local coins=box(bar,"Coins",89,4,72,38,nil,"–",16,gold,function() toggle("market") end)
local hud=box(gui,"Race",0,0,370,64,ink)
pin(hud,.5,0,0,9)
scale(hud)
local title=box(hud,"Title",5,6,360,24,nil,"",17,mint)
local caption=box(hud,"Info",4,32,362,24,nil,"",14)
local quit=box(gui,"Leave",0,0,87,38,pink,"EXIT",14,ink,function() send("leave") end)
pin(quit,1,0,-12,10)
scale(quit)
local controls=box(gui,"Actions",0,0,355,53,ink)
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
local panel=box(gui,"Browser",0,0,444,410,ink)
pin(panel,.5,.5,0,0)
scale(panel)
local function resize()
	local view=workspace.CurrentCamera.ViewportSize
	local factor=math.clamp(math.min(view.X/470,view.Y/470),.53,1)
	for _,v in scales do v.Scale=factor end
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
local function base()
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
	local w=345/math.max(1,#list)
	for i,a in list do
		box(controls,a[2]..i,7+(i-1)*w,6,w-4,41,if i==1 then mint else gold,a[1],14,ink,function() send(a[2],a[3]) end)
	end
end
local function render(key)
	clear(panel)
	panel.Visible=true
	bar.Visible=false
	menu=key
	local row=A[key]
	box(panel,"Heading",18,12,350,44,nil,if row then row.title else "SKYBURST   /   PLAY",25,cream).TextXAlignment=Enum.TextXAlignment.Left
	box(panel,"Close",386,14,43,38,slate,"×",25,cream,base)
	local function text(y,h,str,col)
		return box(panel,"Detail",21,y,402,h,nil,str,15,col or cream)
	end
	local function button(id,x,y,w,h,bg,str,fn)
		return box(panel,id,x,y,w,h,bg,str,16,if bg==slate then cream else ink,fn)
	end
	if key=="all" then
		for i,id in A.order do
			local attr=A[id]
			local x,y=19+(i-1)%2*207,67+math.floor((i-1)/2)*78
			button(id,x,y,199,69,({mint,pink,gold,"CBABFF","91C8FF","FFAA75"})[i],
				attr.title.."\n"..(if modes[id] then modes[id].displayName elseif id=="market" then "Trail shop" else "Build a course"),function() render(id) end)
		end
		local progress=if profile.day==math.floor(os.time()/86400) then math.min(3,profile.quest or 0) else 0
		text(307,38,"Daily   /   Finish 3 rounds     "..progress.." of 3     +30 coins",gold)
		text(350,35,(player:GetAttribute("Saving") or "Loading").."     •     "..(profile.rounds or 0).." rounds",mint)
	else
		button("Back",19,351,405,42,slate,"‹   All activities",function() render("all") end)
		if key=="market" then
			text(56,34,"Trail locker     /     "..(profile.coins or 0).." coins",gold)
			for i,item in A.trails do
				local status=if profile.trail==i then "Remove" elseif profile.owned and profile.owned[tostring(i)] then "Equip" else item[3].." coins"
				button("Trail"..i,19,95+(i-1)*62,405,52,item[2],item[1].."    /    "..status,function() send("shop",i) end)
			end
		elseif key=="studio" then
			text(70,72,row.info)
			text(159,48,"Private draft    /    "..#(profile.draft or {}).." of 24 jumps",mint)
			button("Build",19,234,405,72,gold,"Edit route",function() send("build") end)
		else
			text(52,58,row.info)
			for i,name in row.maps do
				local y=117+(i-1)*112
				local id=key..i
				local record=(profile.records or {})[id]
				local lead=boards[id] and boards[id][1]
				local unit=if key=="parkour" then "s" elseif key=="zombie_survival" then " waves" else " wins"
				local info="Best   "..(if record then record..unit else "—")
				if lead then info..="     •     Server   "..lead[1].."   "..lead[2]..unit end
				text(y,28,info,mint)
				local coop=key=="zombie_survival"
				local label=if row.min>1 then "Queue "..row.min.."+" else "Solo"
				button("Play"..i,19,y+31,if coop then 255 else 405,58,if i==1 then mint else gold,name.."   /   "..label,function() send("join",key,i) end)
				if coop then button("Team"..i,282,y+31,142,58,slate,"Team  2–3",function() send("join",key,i,true) end) end
			end
		end
	end
end
toggle=function(key)
	if active or queued then return end
	if panel.Visible and menu==key then base() else render(key) end
end
local function begin(spec,assignment)
	active,queued,role,mode,packet=spec,nil,assignment,spec.mode,nil
	base()
	notice.Visible=false
	title.Text=A[mode].title
	caption.Text=A[mode].maps[spec.map]
	if mode=="parkour" then
		actions({{"Reset to checkpoint  [R]","retry"}})
	elseif mode=="studio" then
		actions({{"Rise","add",1},{"Left","add",2},{"Right","add",3},{"Drop","add",4},{"Undo","undo"},{"Test","test"}})
	elseif mode=="zombie_survival" then
		actions({{"Fire  [F]","fire",false},{"Slash  [Q]","fire",true}})
	elseif role=="Hider" then actions({{"Change prop  [Q]","prop"}})
	elseif role~="Innocent" then
		actions({{(if role=="Seeker" then "Tag" elseif role=="Sheriff" then "Shoot" else "Strike").." closest  [F]","fire"}})
	end
	Stage.begin(spec,role)
end
local function update(s)
	if not active then return end
	Stage.update(s)
	if mode=="parkour" then
		title.Text=("%s    /    %.2f s"):format(if active.practice then "Test run" else A[mode].maps[active.map],s.seconds)
		caption.Text=if s.seconds==0 then "Move forward to start" else ("Jump  %d / %d    •    Follow the arrows"):format(s.step-1,#active.steps)
	elseif mode=="studio" then
		title.Text="CREATOR YARD    /    "..#active.steps.." of 24"
		caption.Text="Add a jump or test your route"
	elseif mode=="zombie_survival" then
		title.Text="WAVE "..s.wave.."    /    "..s.hp.." HP    /    "..s.kills.." KOs"
		caption.Text=if s.rest then "Next wave in "..s.rest else "Attack the nearest husk"
		if packet and s.upgrade~=packet.upgrade then
			if s.upgrade then actions({{"+12 power","boost",1},{"+45 health","boost",2}})
			else actions({{"Fire  [F]","fire",false},{"Slash  [Q]","fire",true}}) end
		end
	else
		title.Text=role.."    /    "..s.remaining.."s"
		caption.Text=if role=="Hider" then "Blend in with the market" elseif role=="Seeker" then "Find and tag the hidden players"
			elseif role=="Innocent" then "Stay alive until time runs out" elseif s.seconds<5 then "Get ready…" else "Check your target before attacking"
		blackout.Visible=role=="Seeker" and s.seconds<15
		blackout.Text="Seek in  "..math.ceil(15-s.seconds)
	end
	if s.hp<=0 then controls.Visible=false caption.Text="Spectating   /   Exit to return" end
	packet=s
end
return function()
	Stage.prepare()
	remote.OnClientEvent:Connect(function(cmd,a,b,c,d)
		if cmd=="profile" then
			profile,boards=a,b
			coins.Text=a.coins.."  ◆"
			if menu=="market" then render(menu) end
			if c then toast(c) end
		elseif cmd=="queue" then
			queued=a
			base()
			title.Text=a or ""
			caption.Text=if d then "Starting in "..d elseif b then ("Waiting for players   %d / %d"):format(b,c) else ""
		elseif cmd=="begin" then begin(a,b)
		elseif cmd=="state" then update(a)
		elseif cmd=="hit" then Stage.hit(a,b,c)
		elseif cmd=="home" then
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
		if key=="M" then toggle("all") end
		if not active or mode=="studio" or (mode=="parkour" and key~="R") then return end
		if key=="F" or e.UserInputType==Enum.UserInputType.MouseButton1 then send("fire",false)
		elseif key=="Q" then send(if role=="Hider" then "prop" else "fire",true)
		elseif key=="R" then send("retry") end
	end)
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
