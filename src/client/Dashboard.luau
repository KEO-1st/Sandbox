local Players=game:GetService("Players")
local me=Players.LocalPlayer
local Shared=game.ReplicatedStorage.Shared
local A=require(Shared.Activities)
local Collection=require(Shared.Collection)
local K=require(script.Parent.Kit)
local Looks=require(script.Parent.Looks)
local box,text,title=K.box,K.text,K.title
local ink,white,mint,pink,dim,deep,gold=K.ink,K.white,K.mint,K.pink,K.dim,K.deep,K.gold
local nav={{"all","Discover"},{"locker","Locker"},{"market","Shop"},{"missions","Goals"},{"crew","Party"},{"studio","Create"},{"catalog","Community"},{"settings","Settings"}}
local tint={mint,pink,gold,"B79CFF"}
local art={{"RUN","SOLO","156987","163255","➚"},{"SURVIVE","1–3","9C3252","42244B","✦"},{"DEDUCE","3+","B1532A","522944","?"},{"BLEND IN","2+","704CBB","382161","◎"}}
local board={scores={}}
local slot,inspect=1,nil
local function button(p,name,x,y,w,h,label,c,fn)
	return box(p,name,x,y,w,h,c,label,14,if c==deep or c==K.line then white else ink,fn)
end
local function list(panel)
	local sc=Instance.new("ScrollingFrame")
	sc.Position=UDim2.fromOffset(182,105)
	sc.Size=UDim2.fromOffset(654,343)
	sc.BackgroundTransparency=1
	sc.ScrollBarThickness=4
	sc.AutomaticCanvasSize=Enum.AutomaticSize.Y
	sc.CanvasSize=UDim2.new()
	sc.Parent=panel
	return sc
end
function board.show(p,key,data,boards,crew,offer,catalog,go,send,close,result)
	K.clear(p)
	local modes=require(Shared.Content).modes
	local attr=A[key]
	local function btn(id,x,y,w,h,label,c,fn) return button(p,id,x,y,w,h,label,c,fn) end
	local function info(x,y,str,color) return text(p,x,y,612,26,str,14,color or dim) end
	local function progress(x,y,w,name,n,goal,c)
		text(p,x,y,w-70,24,name,15,white)
		text(p,x+w-62,y,72,24,math.min(n,goal).." / "..goal,14,c)
		K.meter(p,x,y+31,w,n/goal,c)
	end
	local rail=box(p,"Rail",0,0,161,466,white)
	K.gradient(rail,"283766","201A43",85)
	title(rail,17,19,146,"SKYBURST",21,mint)
	text(rail,18,47,130,19,"RELAY    /    01",12,dim)
	for i,v in nav do
		local active=v[1]==key or (v[1]=="all" and modes[key])
		btn(v[1],11,79+(i-1)*44,139,37,v[2],if active then mint else deep,function() go(v[1]) end)
	end
	btn("Close",793,16,43,36,"×",K.line,close)
	local xp=data.xp or 0
	title(p,184,17,282,if attr then attr.title elseif key=="all" then "Find your next round" else ({locker="Locker",missions="Goals",crew="Crew",settings="Settings",catalog="Community",charts="Leaderboard",result="Round report"})[key] or "Relay",22)
	text(p,480,15,184,23,me.DisplayName.."    LV "..Collection.level(xp),13,white)
	K.meter(p,480,44,172,xp%100/100,mint)
	box(p,"Wallet",669,17,111,35,deep,(data.coins or 0).."   ◆",17,gold)
	if not data.items then info(185,125,"Loading profile…") return end
	if key=="all" then
		info(184,62,"OFFICIAL PLAYLISTS      /      "..math.max(1,#crew).." in party",dim)
		for i=1,4 do
			local id=A.order[i]
			local row=A[id]
			local style=art[i]
			local x,y=184+(i-1)%2*328,98+math.floor((i-1)/2)*151
			local tile=box(p,id,x,y,315,139,white,"",16,white,function() go(id) end)
			K.gradient(tile,style[3],style[4],38)
			for j=1,4 do
				local dash=box(tile,"Slash",186+j*23,22,13,92,white)
				dash.Rotation=21
				dash.BackgroundTransparency=.91
			end
			box(tile,"Flag",13,13,91,22,tint[i],style[1],11,ink)
			title(tile,15,42,246,row.title,29)
			text(tile,16,84,210,20,modes[id].displayName,15,tint[i])
			text(tile,16,111,230,19,style[2].."    /    "..#row.maps.." maps",12,white)
			local mark=box(tile,"Badge",235,36,57,57,ink,({"»","+","?","!"})[i],34,tint[i])
			mark.Rotation=10
			local edge=Instance.new("UIStroke",mark)
			edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			edge.Thickness=3
			edge.Color=Color3.fromHex(tint[i])
		end
		info(184,406,if offer then "Party request from "..offer.name.."   •   Open Party" else "Daily   •   Finish three rounds for +30 coins    /    "..(me:GetAttribute("Saving") or "Loading"),gold)
	elseif modes[key] then
		info(184,58,attr.info,dim).Size=UDim2.fromOffset(638,48)
		for i,name in attr.maps do
			local y=118+(i-1)*103
			local id=key..i
			local unit=if key=="parkour" then "s" elseif key=="zombie_survival" then " waves" else " wins"
			local best=data.records[id]
			local lead=boards[id] and boards[id][1]
			local row=box(p,id,183,y,646,93,deep)
			local c=tint[i]
			button(row,"Number",10,11,53,69,"0"..i.."\nRanks",c,function() send("charts",key,i) end)
			title(row,78,9,285,name,20)
			text(row,78,39,351,20,if key=="parkour" then ({"Easy","Advanced","Expert   •   avoid red pulses"})[i] else attr.min.."–"..attr.max.." players",13,c)
			text(row,78,61,368,21,"Best  "..(if best then best..unit else "—").."    /    Server  "..(if lead then lead[1].." "..lead[2]..unit else "—"),12,dim)
			local party=attr.max>1
			button(row,"Play"..i,443,20,if party then 86 else 183,54,if attr.min>1 then "Queue" else "Solo",c,function() send("join",key,i) end)
			if party then button(row,"Team",535,20,96,54,"Team",K.line,function() send("join",key,i,true) end) end
		end
	elseif key=="charts" then
		title(p,185,90,619,board.course.."    /    "..board.source,22,mint)
		if #board.scores==0 then info(185,153,"No records yet. Set the first score.") end
		for i=1,math.min(6,#board.scores) do
			local row=board.scores[i]
			box(p,"Rank"..i,185,100+i*44,630,40,deep,i.."     /     "..row[1].."          "..row[2],16,if i==1 then gold else white)
		end
		btn("Back",185,391,236,44,"Return to playlists",mint,function() go("all") end)
	elseif key=="locker" then
		local card=box(p,"Look",182,78,245,326,white)
		K.gradient(card,"4C519B","172C52",80)
		Looks.preview(card,me,0,0,245,312)
		text(p,189,412,239,26,me.DisplayName,18,mint)
		for i,k in Collection.slots do
			btn(k,442+(i-1)%3*130,79+math.floor((i-1)/3)*39,123,34,k:upper(),if i==slot then mint else deep,function() slot=i go(key) end)
		end
		local j=0
		for i,row in ipairs(Collection) do
			if row[1]~=Collection.slots[slot] then continue end
			local y=167+j*82
			j+=1
			local item=box(p,"Look"..i,443,y,383,74,deep)
			box(item,"Swatch",10,10,46,54,row[3],tostring(i),18,ink)
			title(item,70,11,181,row[2],17)
			text(item,70,39,180,20,row[5],13,dim)
			local status=if data.wear[row[1]]==i then "Remove" elseif data.items[tostring(i)] or row[4]==0 then "Equip" else row[4].." ◆"
			button(item,"Equip",260,15,111,43,status,row[3],function() send("equip",i) end)
		end
		info(445,417,"Weapons appear in combat or on your back.",dim).Size=UDim2.fromOffset(385,24)
	elseif key=="market" then
		info(184,69,"TRAILS     /     Permanent unlocks with earned coins")
		for i,row in A.trails do
			local y=109+(i-1)*59
			box(p,"Color",184,y,10,47,row[2])
			title(p,208,y+7,235,row[1],19)
			btn("Trail"..i,628,y,201,47,if data.trail==i then "Remove" elseif data.owned[tostring(i)] then "Equip" else row[3].." coins",row[2],function() send("shop",i) end)
		end
		title(p,183,358,397,"Festival capsule",21,gold)
		info(183,391,"One unowned locker item, equal chances.",dim)
		btn("Crate",630,363,198,54,"Open    /    35 ◆",gold,function() send("crate") end)
	elseif key=="missions" then
		local day=math.floor(os.time()/86400)
		local n=0
		for _ in data.stamps do n+=1 end
		progress(184,81,298,"Daily   +30 ◆",if day==data.day then data.quest else 0,3,mint)
		progress(509,81,310,"Week   /   Modes   +80 ◆",if data.week==math.floor((day+3)/7) then #data.weekModes else 0,4,gold)
		progress(184,146,298,"Festival stamps",n,5,pink)
		progress(509,146,310,"Next level   +15 ◆",xp%100,100,K.blue)
		info(185,207,data.rounds.." rounds   /   "..data.streak.." day streak   /   "..data.stats.kills.." KOs   /   "..data.stats.revives.." rescues",mint)
		title(p,184,246,400,"Recent rounds",17)
		if #data.history==0 then info(185,290,"Finish a round to start your history.") end
		for i=1,math.min(#data.history,5) do
			local h=data.history[i]
			info(185,255+i*30,A[h.mode].title.."     /     "..h.title.."     + "..h.xp.." XP     + "..h.coins.." coins")
		end
	elseif key=="crew" then
		local player=Players:GetPlayerByUserId(inspect or me.UserId) or me
		Looks.preview(p,player,181,78,207,237)
		title(p,186,319,216,player.DisplayName,18)
		text(p,185,345,211,25,"LV "..(player:GetAttribute("Level") or 1).."    /    "..(player:GetAttribute("Rounds") or 0).." rounds",13,mint)
		if player~=me then
			btn("Invite",183,380,101,43,"Invite",mint,function() send("invite",player.UserId) end)
			btn("Swap",289,380,102,43,"Swap look",gold,function() send("swap",player.UserId) end)
		else
			btn("Friends",184,378,202,45,"Invite Roblox friends",mint,function()
				local social=game:GetService("SocialService")
				local ok,can=pcall(social.CanSendGameInviteAsync,social,me)
				if ok and can then social:PromptGameInvite(me) else go("crew","Invites unavailable in this session") end
			end)
		end
		if offer then btn("Accept",407,72,415,40,"Accept "..offer.kind.." from "..offer.name,mint,function() send("accept",offer.id) end)
		else text(p,407,74,413,34,"This server   •   Select a player to inspect",14,dim) end
		local sc=list(p)
		sc.Position=UDim2.fromOffset(407,120)
		sc.Size=UDim2.fromOffset(421,200)
		for i,v in Players:GetPlayers() do
			button(sc,"Member"..i,0,(i-1)*46,407,40,v.DisplayName..(if table.find(crew,v.UserId) then "   •   party" else ""),deep,function() inspect=v.UserId go(key) end)
		end
		btn("LeaveCrew",407,335,198,42,"Leave party",K.line,function() send("disband") end)
		btn("Wave",615,335,207,42,"Wave",K.line,function()
			local h=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
			if h then pcall(function() h:PlayEmote("wave") end) end
		end)
		text(p,408,387,415,52,"Look swaps are temporary. Ownership never changes. Team starts with the party leader.",13,dim)
	elseif key=="studio" then
		title(p,184,86,600,"Build above the clouds",31,mint)
		info(185,142,"One private draft   /   20 pieces   /   four rule sets")
		local design=data.design
		local card=box(p,"Draft",184,193,641,122,white)
		K.gradient(card,"214875","542E79",10)
		title(card,20,17,514,if design then A[design.mode].title else "New map",24)
		text(card,21,64,458,28,(if design then #design.objects else 0).." / 64 placed    •    "..(me:GetAttribute("Saving") or ""),15,mint)
		btn("Build",183,347,305,57,"Open editor",mint,function() send("build") end)
		btn("Browse",501,347,323,57,"Browse server maps",deep,function() go("catalog") end)
	elseif key=="catalog" then
		info(185,65,"SERVER MAPS    /    Visit solo or bring your party    •    Unranked")
		local sc=list(p)
		if #catalog==0 then text(sc,2,32,598,40,"No approved maps yet. Submit a draft from Creator Yard.",16,dim) end
		for i,item in catalog do
			local y=(i-1)*104
			local row=box(sc,"Map"..i,0,y,640,97,deep)
			local thumb=box(row,"Plan",8,8,80,80,ink)
			for j,piece in item.plan do
				local x,z,w,d=table.unpack(piece)
				box(thumb,"Tile"..j,40+(x-48-w/2)*.68,40+(z-48-d/2)*.68,math.max(2,w*.68),math.max(2,d*.68),if j%2==1 then mint else gold)
			end
			title(row,102,4,315,A[item.mode].title.."   /   "..item.author..(if item.review then "   •  in review" else ""),17)
			text(row,416,5,220,27,item.count.." pieces   "..item.plays.." plays   "..item.likes.." votes",13,dim)
			local options=if item.review then {"inspect","approve","remove"} else {"visit","favorite","like","dislike","report"}
			if item.moderator and not item.review then table.insert(options,"remove") end
			for n,cmd in options do
				button(row,cmd,102+(n-1)*89,44,84,39,if cmd=="favorite" then (if item.favorite then "Starred" else "Star") else cmd,if n==1 then mint elseif cmd=="favorite" and item.favorite then gold else K.line,function() send(cmd,item.id) end)
			end
		end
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
		info(184,395,"Master music awaits Roblox audio permission. Effects and ambience are live.")
	elseif key=="result" then
		title(p,185,101,638,result.title,32,mint)
		info(186,157,A[result.mode].title.."    /    "..result.kills.." KOs    /    "..result.damage.." damage    /    "..result.revives.." rescues")
		title(p,185,209,570,"+"..result.coins.." ◆     +"..result.xp.." XP",28,gold)
		progress(185,275,614,"Level "..Collection.level(xp),xp%100,100,mint)
		btn("Again",185,355,307,58,"Play again",mint,function() go(result.mode) end)
		btn("Home",506,355,313,58,"Back to the plaza",deep,close)
	end
end
return board
