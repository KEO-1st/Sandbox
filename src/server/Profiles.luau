-- Studio stays offline. A failed or locked live load must never overwrite saved progress.
local Run=game:GetService("RunService")
local store
if game.GameId~=0 and not Run:IsStudio() then
	store=game:GetService("DataStoreService"):GetDataStore("SkyburstProfiles_v1")
end
local P={}
local records={}
local function write(player,loading,release)
	local r=records[player]
	if not store or not r or r.offline then return end
	while r.saving do task.wait(.1) end
	if records[player]~=r or r.closing then return end
	r.saving=true
	r.closing=release
	local ok,result=pcall(function()
		return store:UpdateAsync("p_"..player.UserId,function(old)
			if old and old.job~=game.JobId then
				if not loading or (old.untilTime or 0)>os.time() then return nil end
			end
			local data=if loading and old then old.data else r.data
			return {data=data,job=if release then "" else game.JobId,untilTime=if release then 0 else os.time()+180}
		end)
	end)
	r.saving=false
	if ok and result then
		if loading then r.data=result.data end
		player:SetAttribute("Saving","Cloud")
	else
		if loading or ok then r.offline=true end
		player:SetAttribute("Saving",if r.offline then "Session only" else "Save pending")
		warn("Skyburst profile unavailable",player.UserId)
	end
end
function P.load(p)
	local r={data={coins=0,rounds=0,owned={},trail=0,records={},draft={},quest=0,day=0}}
	records[p]=r
	p:SetAttribute("Saving","Session only")
	write(p,true,false)
	return r.data
end
function P.release(p)
	write(p,false,true)
	records[p]=nil
end
function P.award(data,key,amount,score,low)
	local day=math.floor(os.time()/86400)
	if data.day~=day then data.day=day data.quest=0 end
	data.rounds+=1
	data.quest+=1
	if data.quest==3 then amount+=30 end
	data.coins+=amount
	local best=data.records[key]
	if score and (not best or (low and score<best) or (not low and score>best)) then data.records[key]=score end
	return amount
end
if store then
	task.spawn(function()
		while task.wait(60) do
			for p in records do task.spawn(write,p,false,false) end
		end
	end)
	game:BindToClose(function()
		local count=0
		for p in records do
			count+=1
			task.spawn(function() P.release(p) count-=1 end)
		end
		while count>0 do task.wait(.1) end
	end)
end
return P
