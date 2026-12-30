-- Server-only movement and damage. Use the session collision filter for cover.
local V=Vector3.new
local Storm=require(game.ReplicatedStorage.Shared.Storm)
local Swarm={}
function Swarm.load(p)
	p.mag,p.ammo,p.reload,p.speed,p.delay=16,16,0,16,1.55
	p.burn,p.poison,p.shock,p.crit,p.regen=0,0,0,.12,0
	p.nextHeal,p.nextPulse,p.med,p.combo=0,0,0,0
	p.damage,p.revives,p.down,p.bleed=0,0,false,nil
end
function Swarm.reload(p,t)
	if p.reload==0 and p.ammo<p.mag then p.reload=t+p.delay end
end
function Swarm.pulse(r,p,t)
	if p.hp<=0 or t<p.nextPulse then return end
	p.nextPulse=t+14
	for _,e in r.enemies do
		if (e.pos-p.pos).Magnitude<22 then
			e.stun=t+3
			e.hp=math.max(1,e.hp-24)
		end
	end
	return true
end
function Swarm.upgrade(p,i)
	if not p.upgrade then return end
	if i==1 then p.power+=12
	elseif i==2 then p.maxHP+=45 p.hp=p.maxHP
	elseif i==3 then p.crit=math.min(.8,p.crit+.19) p.mag+=6
	elseif i==4 then p.speed=math.min(24,p.speed+2) p.delay=math.max(.45,p.delay*.75) p.regen+=1
	else return end
	p.upgrade=false
end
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
	if kind=="Husk" and r.wave>=2 and r.pending%3==0 then
		kind=({"Fire","Toxic","Electric"})[(r.wave+math.floor(r.pending/3))%3+1]
	end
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
	r.storm,r.warning=nil,nil
	if r.spec and not r.spec.objects and not r.intermission then
		local phase,left=Storm.phase(t-r.started,r.wave,r.spec.map)
		r.storm=phase
		if phase~="Safe" then
			r.warning=(if r.spec.map==1 then "Exit center" else "Avoid ring").."  "..(if phase=="Live" then "NOW" else tostring(left))
		end
	end
	for _,p in r.players do
		if not p.mag then Swarm.load(p) end
		if p.reload>0 and t>=p.reload then p.ammo=p.mag p.reload=0 end
		if p.hp>0 and t>=p.nextHeal then
			p.nextHeal=t+1
			local dmg=(if t<p.burn then 4 else 0)+(if t<p.poison then 3 else 0)
			if r.storm=="Live" and Storm.inZone(p.pos,r.spec.map) then dmg+=18 end
			p.hp=math.clamp(p.hp+(if dmg>0 then -dmg else p.regen),0,p.maxHP)
			if r.spec and t>p.med then
				for _,v in r.medkits or {} do
					if (p.pos-v).Magnitude<6 and p.hp>0 and p.hp<p.maxHP then
						p.hp=math.min(p.maxHP,p.hp+38)
						p.med=t+18
						break
					end
				end
			end
		end
	end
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
			p.upgrade=p.hp>0 and r.wave%5==0
		end
		return
	end
	for _,e in r.enemies do
		local d,target=math.huge,nil
		for _,p in r.players do
			local dist=(p.pos-e.pos).Magnitude
			if p.hp>0 and dist<d then d,target=dist,p end
		end
		if target and t>=(e.stun or 0) then
			local offset=(target.pos-e.pos)*V(1,0,1)
			if offset.Magnitude>0 then
				e.dir=offset.Unit
				if offset.Magnitude>2.6*e.size then
					local dir=e.dir
					if r.params and workspace:Raycast(r.spec.origin+e.pos,dir*3,r.params) then
						dir=Vector3.new(dir.Z,0,-dir.X)
						if workspace:Raycast(r.spec.origin+e.pos,dir*2,r.params) then dir=-dir end
					end
					e.pos+=dir*dt*math.min(15,5+r.wave*.64+(if e.kind=="Electric" then 4 else 0))/math.sqrt(e.size)
				end
			end
			if d<(if e.kind=="Toxic" then 10 else 4.2*e.size) and e.attack<=t and (not r.params or not workspace:Raycast(r.spec.origin+e.pos,target.pos-e.pos,r.params)) then
				target.hp=math.max(0,target.hp-math.ceil((8+r.wave*.6)*e.size))
				if e.kind=="Frost" then target.chill=t+2
				elseif e.kind=="Fire" then target.burn=t+4
				elseif e.kind=="Toxic" then target.poison=t+5
				elseif e.kind=="Electric" then target.shock=t+.42
				elseif e.kind=="Titan" then
					for _,other in r.players do
						if other~=target and (other.pos-e.pos).Magnitude<13 then other.hp=math.max(0,other.hp-14) end
					end
				end
				e.attack=t+1.05
			end
		end
	end
end
function Swarm.attack(r,p,t,blade,aim)
	if not p.mag then Swarm.load(p) end
	if p.hp<=0 or t<p.shock or (not blade and (p.reload>0 or p.ammo==0)) then return end
	if t<p.nextHit or r.intermission then return end
	local d,target=if blade then 8 else 61,nil
	local best,head=math.huge,false
	for i,e in r.enemies do
		local dist=(e.pos-p.pos).Magnitude
		local score=dist
		local high=false
		if aim and not blade then
			local delta=e.pos-p.pos
			local depth=aim:Dot(delta)
			local miss=aim*depth-delta
			if depth<0 or miss.Magnitude>2.6*e.size then continue end
			score=dist*.03+miss.Magnitude
			high=miss.Y>.55*e.size
		end
		if dist<d and score<best and (not r.params or not workspace:Raycast(r.spec.origin+p.pos,e.pos-p.pos,r.params)) then
			best,target,head=score,i,high
		end
	end
	if not target then return end
	p.nextHit=t+(if blade then .55 else .25)
	local e=r.enemies[target]
	local hit=e.pos
	if not blade then
		p.ammo-=1
		if p.ammo==0 then Swarm.reload(p,t) end
	end
	local crit=math.random()<p.crit
	local dmg=math.floor(p.power*(if blade then 2.7 elseif head then 2 else 1)*(if crit then 1.65 else 1))
	p.damage+=math.min(dmg,e.hp)
	e.hp-=dmg
	if e.hp<=0 then
		table.remove(r.enemies,target)
		p.kills+=1
	end
	return hit,if head then "HEADSHOT" elseif crit then "CRITICAL" elseif e.hp<=0 then "KO" else nil
end
return Swarm
