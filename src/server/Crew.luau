-- Ephemeral same-server parties. Barter swaps wearable looks for this session only.
local C=require(game.ReplicatedStorage.Shared.Collection)
return function(users,send)
	local S={}
	local function sync(u)
		local crew=u.crew or {u}
		local rows={}
		for _,v in crew do table.insert(rows,v.player.UserId) end
		for _,v in crew do send(v,"crew",rows) end
	end
	function S.drop(u)
		local party=u.crew
		if not party then return end
		table.remove(party,table.find(party,u))
		u.crew=nil
		if #party>0 then sync(party[1]) end
		sync(u)
	end
	function S.request(u,cmd,id)
		if cmd=="disband" then S.drop(u) return end
		if type(id)~="number" then return end
		local v
		for p,x in users do if p.UserId==id then v=x end end
		if not v or v==u or v.queue or v.round then return end
		local t=os.clock()
		if cmd=="invite" or cmd=="swap" then
			if t<(u.inviteAt or 0) then return end
			u.inviteAt=t+3
			if cmd=="invite" and u.crew and u.crew[1]~=u then return end
			v.offer={from=u,untilTime=t+25,kind=cmd}
			send(v,"offer",u.player.UserId,cmd,u.player.Name)
			send(u,"toast","Offer sent to "..v.player.Name)
		elseif cmd=="accept" then
			local o=u.offer
			if not o or o.from~=v or o.untilTime<t then return end
			u.offer=nil
			if o.kind=="swap" then
				for _,slot in C.slots do
					local a,b=u.player:GetAttribute("Fit_"..slot),v.player:GetAttribute("Fit_"..slot)
					u.player:SetAttribute("Fit_"..slot,b)
					v.player:SetAttribute("Fit_"..slot,a)
				end
				for _,member in {u,v} do send(member,"toast","Looks swapped until re-equip or round end") end
			else
				if v.crew and (v.crew[1]~=v or #v.crew>=3) then return end
				S.drop(u)
				v.crew=v.crew or {v}
				table.insert(v.crew,u)
				u.crew=v.crew
				sync(u)
			end
		end
	end
	return S
end
