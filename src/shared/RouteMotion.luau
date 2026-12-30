-- Match visual pads and server collision to the same clock, including late loads.
local M={}
function M.moves(index,map,n)
	return (map or 0)>=2 and index<n and index%4==3
end
function M.offset(i,map,time)
	return Vector3.new(math.sin(time*1.35+i)*(if map==3 then 2.2 else 1.45),0,0)
end
function M.hot(index,map,time)
	return map==3 and index%3==0 and index%4~=1 and math.sin(time*2.4)>.68
end
function M.index(model)
	local movers={}
	for _,item in model:GetChildren() do
		local index=item:GetAttribute("MovingIndex")
		if index then table.insert(movers,{item,index,item:GetPivot()}) end
	end
	return movers
end
function M.step(movers,map,time)
	for _,v in movers do v[1]:PivotTo(v[3]+M.offset(v[2],map,time)) end
end
return M
