-- Shared tell for the centre reactor. Its damage window is server-owned.
local Storm={}
function Storm.phase(seconds,wave,map)
	if wave<2 or not map then return "Safe",0 end
	local period=if map==1 then 18 else 14
	local cycle=seconds%period
	if cycle<period-4 then return "Safe",0 end
	return if cycle<period-1.35 then "Charging" else "Live",math.ceil(period-cycle)
end
function Storm.inZone(pos,map)
	local flat=Vector2.new(pos.X,pos.Z)
	if map==1 then return flat.Magnitude<10 end
	return math.abs(flat.Magnitude-28)<3.7
end
return Storm
