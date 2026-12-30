local C=require(game.ReplicatedStorage.Shared.Collection)
local P={}
function P.init(d)
	d.xp=d.xp or d.rounds*25
	d.items=d.items or {}
	d.wear=d.wear or {}
	d.stats=d.stats or {kills=0,damage=0,revives=0}
	d.history=d.history or {}
	d.stamps=d.stamps or {}
	d.favorites=d.favorites or {}
	d.streak=d.streak or 0
	d.weekModes=d.weekModes or {}
	d.settings=d.settings or {music=60,effects=80,ambient=45,motion=1,contrast=0}
end
function P.equip(p,d)
	for _,slot in C.slots do p:SetAttribute("Fit_"..slot,d.wear[slot]) end
	p:SetAttribute("Level",C.level(d.xp))
	p:SetAttribute("Rounds",d.rounds)
end
function P.buy(d,i)
	if type(i)~="number" or not C[i] then return "Unknown item" end
	local row=C[i]
	local id=tostring(i)
	if not d.items[id] and row[4]>0 then
		if d.coins<row[4] then return "Need "..(row[4]-d.coins).." more coins" end
		d.coins-=row[4]
		d.items[id]=true
	end
	d.wear[row[1]]=if d.wear[row[1]]==i then nil else i
	return if d.wear[row[1]] then row[2].." equipped" else "Unequipped"
end
function P.crate(d)
	local pool={}
	for i,row in ipairs(C) do
		if row[4]>0 and not d.items[tostring(i)] then table.insert(pool,i) end
	end
	if #pool==0 then return "Collection complete" end
	if d.coins<35 then return "A capsule costs 35 coins" end
	d.coins-=35
	local i=pool[math.random(#pool)]
	d.items[tostring(i)]=true
	return "Unlocked "..C[i][2]
end
function P.round(u,mode,text,coins)
	local d=u.data
	local day=math.floor(os.time()/86400)
	local week=math.floor((day+3)/7)
	if d.week~=week then d.week=week d.weekModes={} end
	if day~=d.last then
		d.streak=if d.last==day-1 then d.streak+1 else 1
		d.last=day
	end
	local bonus=0
	if not table.find(d.weekModes,mode) then
		table.insert(d.weekModes,mode)
		if #d.weekModes==4 then bonus+=80 end
	end
	local xp=20+math.min(coins,40)
	if C.level(d.xp)~=C.level(d.xp+xp) then bonus+=15 end
	d.xp+=xp
	d.coins+=bonus
	d.stats.kills+=u.kills
	d.stats.damage+=u.damage
	d.stats.revives+=u.revives
	local result={mode=mode,title=text,coins=coins+bonus,xp=xp,kills=u.kills,damage=u.damage,revives=u.revives}
	table.insert(d.history,1,result)
	if #d.history>8 then table.remove(d.history) end
	P.equip(u.player,d)
	return result
end
function P.explore(u,root)
	for i,a in C.beacons do
		if not u.data.stamps[tostring(i)] and (root.Position-Vector3.new(a[1],a[4] or 0,a[2])).Magnitude<10 then
			u.data.stamps[tostring(i)]=true
			u.data.coins+=8
			u.data.xp+=15
			P.equip(u.player,u.data)
			return a[3].."   +8 coins   +15 XP"
		end
	end
end
return P
