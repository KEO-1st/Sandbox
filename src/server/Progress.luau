local C=require(game.ReplicatedStorage.Shared.Collection)
local P={}
function P.init(d)
	d.level=d.level or 1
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
	p:SetAttribute("Level",d.level)
	p:SetAttribute("Rounds",d.rounds)
end
function P.buy(d,i)
	if type(i)~="number" or type(C[i])~="table" then return "Unknown item" end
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
	for i=7,18 do
		local row=C[i]
		if not row then continue end
		if row[4]>0 and not d.items[tostring(i)] then table.insert(pool,i) end
	end
	if #pool==0 then return "Collection complete" end
	if d.coins<35 then return "A crate costs 35 coins" end
	d.coins-=35
	local i=pool[math.random(#pool)]
	d.items[tostring(i)]=true
	return "Unlocked "..C[i][2]
end
function P.round(u,mode,text)
	local d=u.data
	d.stats.kills+=u.kills
	d.stats.damage+=u.damage
	d.stats.revives+=u.revives
	local result={mode=mode,title=text,kills=u.kills,damage=u.damage,revives=u.revives}
	table.insert(d.history,1,result)
	if #d.history>8 then table.remove(d.history) end
	P.equip(u.player,d)
	return result
end
return P
