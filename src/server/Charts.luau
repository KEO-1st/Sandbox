-- Server-produced scores only. Studio and unavailable stores fall back to the local board.
local DSS=game:GetService("DataStoreService")
local Players=game:GetService("Players")
local enabled=game.GameId>0 and not game:GetService("RunService"):IsStudio()
local Charts={}
local cache={}
local writes={}
local function store(key)
	return DSS:GetOrderedDataStore("RelayRecord1_"..key)
end
function Charts.record(p,key,score,low)
	if not enabled or not score or score<=0 then return end
	local value=math.floor(score*(if low then 100 else 1)+.5)
	task.spawn(function()
		local ok=pcall(function()
			store(key):UpdateAsync(tostring(p.UserId),function(old)
				if old and (if low then old<=value else old>=value) then return nil end
				return value
			end)
		end)
		if not ok then warn("Global score not saved",key) end
	end)
end
function Charts.get(key,localRows,send)
	if not enabled then send(localRows,"Current server") return end
	local found=cache[key]
	if found and found.untilTime>os.clock() then send(found.rows,"Global") return end
	if writes[key] then send(localRows,"Current server") return end
	writes[key]=true
	task.spawn(function()
		local ok,rows=pcall(function()
			local low=key:find("parkour",1,true)~=nil
			local list={}
			for _,entry in store(key):GetSortedAsync(low,6):GetCurrentPage() do
				local okName,name=pcall(Players.GetNameFromUserIdAsync,Players,tonumber(entry.key))
				table.insert(list,{if okName then name else "Runner",entry.value/(if low then 100 else 1)})
			end
			return list
		end)
		writes[key]=nil
		if ok then cache[key]={rows=rows,untilTime=os.clock()+90} end
		send(if ok then rows else localRows,if ok then "Global" else "Current server")
	end)
end
return Charts
