-- Server-only movement and damage. The arena has no internal walls.
local V=Vector3.new
local Swarm={}
function Swarm.nextWave(r)
	r.wave+=1
	r.enemies={}
	r.pending=3+r.wave*2+2*(#r.players-1)
	r.spawnAt=0
	r.intermission=nil
end
local function spawn(r,t)
	local a=(r.pending*2.4+r.wave)*1.21
	local boss=r.pending==1 and r.wave%5==0
	local elite=r.pending==2 and r.wave%3==0
	local size=if boss then 1.86 elseif elite then 1.33 else 1
	local kind=if boss then "Titan" elseif elite then "Guard" elseif r.wave>=4 and r.pending%4==0 then "Frost" else "Husk"
	r.serial+=1
	local hp=math.floor((37+r.wave*8)*size^2)
	local point=V(math.cos(a)*43,2*size,math.sin(a)*43)
	for i=1,4 do
		local safe=true
		for _,p in r.players do
			if (p.pos-point).Magnitude<14 then safe=false end
		end
		if safe then break end
		point=V(point.Z,point.Y,-point.X)
	end
	table.insert(r.enemies,{id=r.serial,pos=point,size=size,hp=hp,max=hp,kind=kind,attack=t+.75})
	r.pending-=1
	r.spawnAt=t+math.max(.31,1.45-r.wave*.07)
end
function Swarm.step(r,t,dt)
	if r.intermission then
		if t>=r.intermission then
			for _,p in r.players do p.upgrade=false end
			Swarm.nextWave(r)
		end
		return
	end
	if r.pending>0 and #r.enemies<24 and t>=r.spawnAt then spawn(r,t) end
	if #r.enemies==0 and r.pending==0 then
		r.intermission=t+(if r.wave%5==0 then 10 else 3)
		for _,p in r.players do
			if p.hp>0 then p.hp=math.min(p.maxHP,p.hp+14) end
			p.upgrade=r.wave%5==0
		end
		return
	end
	for _,e in r.enemies do
		local d,target=math.huge,nil
		for _,p in r.players do
			local dist=(p.pos-e.pos).Magnitude
			if p.hp>0 and dist<d then d,target=dist,p end
		end
		if target then
			local offset=(target.pos-e.pos)*V(1,0,1)
			if offset.Magnitude>0 then
				e.dir=offset.Unit
				if offset.Magnitude>2.6*e.size then
					e.pos+=e.dir*dt*math.min(14,5+r.wave*.64)/math.sqrt(e.size)
				end
			end
			if d<4.2*e.size and e.attack<=t then
				target.hp=math.max(0,target.hp-math.ceil((8+r.wave*.6)*e.size))
				if e.kind=="Frost" then target.chill=t+2 end
				e.attack=t+1.05
			end
		end
	end
end
function Swarm.attack(r,p,t,blade)
	if t<p.nextHit or r.intermission then return end
	local d,target=if blade then 8 else 61,nil
	for i,e in r.enemies do
		local dist=(e.pos-p.pos).Magnitude
		if dist<d then d,target=dist,i end
	end
	if not target then return end
	p.nextHit=t+(if blade then .55 else .25)
	local e=r.enemies[target]
	local hit=e.pos
	e.hp-=math.floor(p.power*(if blade then 2.7 else 1))
	if e.hp<=0 then
		table.remove(r.enemies,target)
		p.kills+=1
	end
	return hit
end
return Swarm
