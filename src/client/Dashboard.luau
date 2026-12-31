local Players=game:GetService("Players")
local me=Players.LocalPlayer
local Shared=game.ReplicatedStorage.Shared
local A=require(Shared.Activities)
local Collection=require(Shared.Collection)
local K=require(script.Parent.Kit)
local Looks=require(script.Parent.Looks)
local box,text,title=K.box,K.text,K.title
local ink,white,mint,pink,dim,deep,gold=K.ink,K.white,K.mint,K.pink,K.dim,K.deep,K.gold
local nav={{"all","Play"},{"studio","Creator"},{"locker","Locker"},{"settings","Settings"}}
local board={scores={}}
local selected,slot=nil,1
local function button(p,name,x,y,w,h,label,c,fn)
	return box(p,name,x,y,w,h,c,label,14,if c==deep or c==K.line then white else ink,fn)
end
local function list(p,x,y,w,h,count)
	local sc=Instance.new("ScrollingFrame")
	sc.BackgroundTransparency=1
	sc.BorderSizePixel=0
	sc.ScrollBarThickness=4
	sc.Size=UDim2.fromOffset(w,h)
	sc.Position=UDim2.fromOffset(x,y)
	sc.CanvasSize=UDim2.fromOffset(0,count)
	sc.Parent=p
	return sc
end
local function preview(parent,mode,index,user)
	local view=Instance.new("ViewportFrame")
	view.Name="Preview"
	view.Position=UDim2.fromOffset(477,64)
	view.Size=UDim2.fromOffset(352,145)
	view.BackgroundColor3=Color3.fromHex("344C7B")
	view.Ambient=Color3.fromRGB(193,192,223)
	view.LightDirection=Vector3.new(-1,-1,-.2)
	view.Parent=parent
	local cam=Instance.new("Camera",view)
	view.CurrentCamera=cam
	local spec={preview=true,origin=Vector3.zero,mode=mode,map=index}
	if user then spec.objects=user.objects elseif mode=="parkour" then spec.steps=A.courses[index] end
		cam.FieldOfView=47

	do
		local model=require(Shared.Arena).build(spec,true)
		if not view.Parent then model:Destroy() return end
		model.Parent=view
		if user then
			local floor=model:FindFirstChild("Studio floor")
			if floor then floor:Destroy() end
		end
		local center,size=model:GetBoundingBox()
		local focus=center.Position
		local range=math.max(size.X*.65,size.Y,size.Z,14)
		local dir=if mode=="parkour" then Vector3.new(1.05,.7,.15) else Vector3.new(.42,.84,.83)
		cam.CFrame=CFrame.lookAt(focus+dir*range,focus)
	end
end
function board.show(p,key,data,boards,crew,offer,catalog,go,send,close,result)
	K.clear(p)
	local attr=A[key]
	local function btn(id,x,y,w,h,label,c,fn) return button(p,id,x,y,w,h,label,c,fn) end
	local function info(x,y,str,color) return text(p,x,y,620,26,str,14,color or dim) end
	title(p,19,16,156,"Sandbox",23,mint)
	for i,v in nav do
		btn(v[1],14,69+(i-1)*51,139,43,v[2],if key==v[1] then mint else deep,function() selected=nil go(v[1]) end)
	end
	title(p,182,16,495,if attr then attr.title else ({all="Select a game mode",settings="Settings",locker="Locker",result="Round results"})[key] or "",22)
	btn("Close",788,12,42,37,"×",deep,close)
	btn("Friends",14,399,139,43,"Invite friends",K.line,function()
		local service=game:GetService("SocialService")
		local ok,can=pcall(service.CanSendGameInviteAsync,service,me)
		if ok and can then service:PromptGameInvite(me) else go(key,"Roblox invitations unavailable here") end
	end)
	if offer then btn("Join",14,290,139,51,"Join "..offer.name,gold,function() send("accept",offer.id) end)
	elseif #crew>1 then btn("Leave",14,290,139,51,"Leave group ("..#crew..")",deep,function() send("disband") end) end
	if key=="all" then
		for i,id in {"murder_mystery","hide_seek","parkour","zombie_survival"} do
			local x,y=181+(i-1)%2*329,68+math.floor((i-1)/2)*191
			local tile=box(p,id,x,y,317,177,white,"",16,white,function() selected=nil go(id) end)
			K.gradient(tile,({"9B4558","5242A1","116F91","AC4928"})[i],"1C2349",67)
			local c=({pink,"C3B2FF",mint,gold})[i]
			title(tile,19,18,285,A[id].title,24)
			text(tile,20,54,274,68,A[id].info,14,white)
			title(tile,20,132,277,#A[id].maps.." official maps     →",15,c)
		end
	elseif key=="studio" then
		title(p,184,103,620,"Create a map",28)
		info(184,161,"Build, test and submit a map for any of the four game modes.")
		info(184,197,"Your last draft opens automatically. Studio saves for this session only.")
		btn("Build",184,307,350,62,"Open editor",mint,function() send("build") end)
	elseif attr then
		local maps={}
		for i,name in attr.maps do table.insert(maps,{name=name,index=i}) end
		for _,m in catalog do
			if m.mode==key then table.insert(maps,{name=m.author.."  /  "..m.count.." pieces",user=m}) end
		end
		local sc=list(p,181,64,282,382,#maps*76)
		local choice
		for i,v in maps do
			local m=v.user
			local id=if m then "user"..m.id else key..v.index
			local row=button(sc,"Map"..i,0,(i-1)*76,272,69,"",if selected==id then K.line else deep,function()
				selected=id
				board.course=nil
				go(key,nil,true)
				if not m then send("charts",key,v.index) end
			end)
			title(row,15,8,250,v.name,16)
			text(row,15,35,244,24,if not m then "Official" elseif m.review then "In review" else "By "..m.author,13,if m then gold else mint)
			if selected==id then choice=v end
		end
		if not choice then
			title(p,497,193,328,"Select a map",23,mint)
			text(p,498,233,309,55,"See the map, leaderboard and play options here.",15,dim)
			return
		end
		local m=choice.user
		preview(p,key,choice.index or 1,m)
		title(p,477,216,355,choice.name,18)
		text(p,477,244,351,47,if m then m.description else A.descriptions[key][choice.index],13,dim)
		title(p,477,295,352,"Leaderboard   /   "..(if m or board.course~=choice.name then "Current server" else board.source),14,mint)
		local rows=if m then m.scores else if board.course==choice.name then board.scores else boards[key..choice.index..(if key=="zombie_survival" then "_clean" else "")] or {}
		local ranks=list(p,477,322,349,60,math.max(1,#rows)*21)
		if #rows==0 then text(ranks,0,0,345,20,"No recorded runs",13,dim) end
		for i,v in rows do
			text(ranks,0,(i-1)*21,340,21,i..".  "..v[1].."    "..v[2]..(if key=="parkour" then " s" elseif key=="zombie_survival" then " waves" else " wins"),13,white)
		end
		if m then
			btn("Play",477,393,151,50,if m.review then "Inspect" else "Play",mint,function() send(if m.review then "inspect" else "visit",m.id) end)
			if m.review then btn("Approve",634,393,97,50,"Approve",gold,function() send("approve",m.id) end) end
			local action=if m.moderator then "remove" else "report"
			btn(action,736,393,92,50,action,deep,function() send(action,m.id) end)
		else
			local team=attr.max>1
			btn("Play",477,393,if team then 173 else 352,50,if key=="zombie_survival" then "Play solo" else "Play",mint,function() send("join",key,choice.index) end)
			if team then btn("Team",657,393,172,50,if key=="zombie_survival" then "Duo / Trio" else "Play together",gold,function() send("join",key,choice.index,true) end) end
		end
	elseif key=="locker" then
		Looks.preview(p,me,169,71,253,352)
		for i,k in {"Outfits","Guns","Knives"} do
			btn(k,429+(i-1)*135,73,129,40,k,if slot==i then mint else deep,function() slot=i go(key) end)
		end
		for j=0,2 do
			local i=({7,13,16})[slot]+j
			local row=Collection[i]
			local y=132+j*70
			local owned=row[4]==0 or data.items[tostring(i)]
			box(p,"Color",429,y,9,57,row[3])
			title(p,449,y+14,187,row[2],16)
			btn("Equip"..i,642,y,179,56,if data.wear[row[1]]==i then "Unequip" elseif owned then "Equip" else "Locked",if owned then mint else deep,if owned then function() send("equip",i) end else nil)
		end
		title(p,430,372,180,"Crates   "..data.crates,18,gold)
		btn("Crate",596,358,226,57,"Open crate",if data.crates>0 then gold else deep,if data.crates>0 then function() send("crate") end else nil)
	elseif key=="settings" then
		for i,id in {"music","effects","ambient","motion","contrast"} do
			local y=83+(i-1)*60
			local value=data.settings[id]
			title(p,185,y,270,id:upper(),17)
			local function adjust(delta) send("setting",id,if i>3 then 1-value else value+delta) end
			if i<=3 then
				btn(id.."Down",458,y,54,38,"−",deep,function() adjust(-10) end)
				K.meter(p,528,y+15,163,value/100,mint)
				text(p,699,y,57,36,value.."%",15,white)
				btn(id.."Up",765,y,55,38,"+",deep,function() adjust(10) end)
			else btn(id,602,y,218,38,if value==1 then "Enabled" else "Off",if value==1 then mint else deep,function() adjust(0) end) end
		end
		info(184,395,"Music needs an approved Roblox upload. Effects and ambience use local sounds.")
	elseif key=="result" then
		title(p,185,101,638,result.title,32,mint)
		info(186,157,A[result.mode].title.."    /    "..result.kills.." KOs    /    "..result.damage.." damage    /    "..result.revives.." rescues")
		if result.revived then info(185,212,"Revive used. Excluded from clean rankings.",gold) end
		btn("Again",185,355,307,58,"Play again",mint,function() go(result.mode) end)
		btn("Home",506,355,313,58,"Back to the plaza",deep,close)
	end
end
return board
