-- Studio Edit. Exercise progression, map construction and all five initial waves.
local modules=game.ServerScriptService.Server:Clone()
local shared=game.ReplicatedStorage.Shared:Clone()
local function run()
	local A=require(shared.Activities)
	local arena=require(shared.Arena)
	local P=require(modules.Profiles)
	local swarm=require(modules.Swarm)
	local d={rounds=0,coins=0,day=0,records={}}
	assert(P.award(d,"parkour1",20,11,true)==0)
	assert(P.award(d,"parkour1",20,12,true)==0 and d.records.parkour1==11)
	assert(P.award(d,"zombie_survival2",15,4)==0 and d.coins==0)
	assert(P.award(d,"zombie_survival2",10,3)==0 and d.records.zombie_survival2==4)
	for _,mode in {"parkour","hide_seek","murder_mystery","zombie_survival"} do
		for index=1,(if mode=="parkour" then 3 else 2) do
			local spec={origin=Vector3.zero,mode=mode,map=index}
			if mode=="parkour" then spec.steps=A.courses[index] end
			local scene=arena.build(spec,false)
			local hits=0
			for _,o in scene:GetDescendants() do
				if o:IsA("Part") then
					assert(o.Anchored and o.CanCollide)
					hits+=1
				end
			end
			if mode=="zombie_survival" then assert(hits>70 and scene:FindFirstChild("Door4")) else assert(hits==(if spec.steps then #spec.steps+1 else 13)) end
			scene:Destroy()
		end
	end
	local p={hp=100,maxHP=100,pos=Vector3.new(0,3,0),nextHit=0,power=24,kills=0}
	local r={players={p},serial=0,wave=0}
	swarm.nextWave(r)
	local kinds={}
	for i=1,3000 do
		local t=i*.05
		swarm.step(r,t,.05)
		for _,e in r.enemies do kinds[e.kind]=true if e.mutation then kinds[e.mutation]=true end end
		swarm.attack(r,p,t,false)
		assert(not swarm.attack(r,p,t,false))
		if r.wave==5 and r.intermission then break end
	end
	assert(r.wave==5 and p.upgrade and p.kills==45)
	assert(kinds.Zombie and kinds["Mini-boss"] and kinds.Ice and kinds.Fire and kinds.Boss)
	swarm.step(r,r.intermission+.1,.05)
	assert(r.wave==6 and not p.upgrade)
	return "PASS 9 arena collision layouts, record direction, no automatic rewards, waves 1-5, upgrade and cooldown"
end
local ok,result=pcall(run)
modules:Destroy()
shared:Destroy()
assert(ok,result)
return result
