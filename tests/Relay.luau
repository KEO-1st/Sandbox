-- Edit only. All records below are in fresh module tables.
assert(game:GetService("RunService"):IsStudio())
local server=game.ServerScriptService.Server:Clone()
local shared=game.ReplicatedStorage.Shared:Clone()
shared.Parent=server
for _,name in {"Workshop","Progress","Swarm"} do
	server[name].Source=server[name].Source:gsub("game%.ReplicatedStorage%.Shared","script.Parent.Shared")
end
local B=require(shared.Blueprint)
local W=require(server.Workshop)
local P=require(server.Progress)
local S=require(server.Swarm)
local A=require(shared.Arena)
local checkCount=0
local function check(ok,label)
	assert(ok,label)
	checkCount+=1
end
local function test()
	local p={UserId=888,Name="Test",SetAttribute=function(self,k,v) self[k]=v end}
	local u={player=p,data={coins=120,rounds=0},kills=2,damage=63,revives=1}
	local d=u.data
	P.init(d)
	check(P.buy(d,7)=="Track jacket equipped" and d.coins==120,"free")
	P.buy(d,8) P.buy(d,8)
	check(d.coins==85 and not d.wear.outfit,"single charge")
	P.crate(d) P.crate(d)
	local count=0
	for _ in d.items do count+=1 end
	check(count==3 and d.coins==15,"duplicate protection")
	P.crate(d)
	check(d.coins==15,"overspend")
	for _,mode in {"parkour","murder_mystery","hide_seek","zombie_survival"} do P.round(u,mode,"Victory",10) end
	check(d.xp==nil and d.level==1 and d.coins==15 and d.stats.damage==252,"no invented rewards")
	local draft=W.start(u)
	check(not W.test(u),"empty map")
	for _,a in {{1,0,0,0,0,1,8},{12,48,0,97,0,1,1},{-1,2,3,4,2,1,1},{1,0/0,0,0,0,1,1}} do
		check(not B.valid(a),"invalid piece")
	end
	for j=1,3 do W.change(u,"place",{12,48,j,60-j*12,0,2,1}) end
	W.change(u,"undo")
	check(#draft.objects==2,"undo")
	W.change(u,"redo")
	check(#B.route(draft.objects)==3,"redo")
	check(W.submit(u)=="Submitted for server review","submit")
	W.change(u,"delete",nil,2)
	local listing=W.list(p)[1]
	check(listing.review and listing.count==3 and #draft.objects==2,"snapshot isolation")
	check(not W.action({player={UserId=-33}},"approve",listing.id) and W.list(p)[1].review,"moderator only")
	W.action(u,"approve",listing.id)
	check(#W.action(u,"visit",listing.id).objects==3,"visit")
	W.action(u,"like",listing.id) W.action(u,"like",listing.id)
	W.action(u,"favorite",listing.id)
	local starred=W.list(p,d.favorites)[1]
	check(starred.favorite and #starred.plan==3,"star and preview")
	W.action(u,"favorite",listing.id)
	check(not W.list(p,d.favorites)[1].favorite,"unstar")
	check(W.list(p)[1].likes==1,"single vote")
	W.change(u,"undo")
	for _,mode in {"parkour","murder_mystery","hide_seek","zombie_survival"} do
		W.change(u,"rules",mode,90)
		local data=W.test(u)
		local model=A.build({origin=Vector3.zero,objects=data.objects,mode=mode},false)
		check(#model:GetChildren()>=3 and data.duration==90 and data.mode==mode,mode)
		model:Destroy()
	end
	for i=1,61 do W.change(u,"place",{2,48,1,20,0,1,1}) end
	check(W.change(u,"place",{3,48,1,20,0,1,1})~=nil and #draft.objects==64,"piece cap")
	local fighter={pos=Vector3.zero,hp=100,maxHP=100,chill=0,kills=0,nextHit=0,power=20}
	S.load(fighter)
	local e={pos=Vector3.new(0,0,-9),size=1,hp=400,attack=0,kind="Electric"}
	local r={enemies={e},players={fighter},wave=1,pending=1,spawnAt=99}
	S.attack(r,fighter,2,false,Vector3.xAxis)
	check(e.hp==400,"aim miss")
	S.attack(r,fighter,3,false,-Vector3.zAxis)
	check(e.hp<400 and fighter.ammo==15,"hit")
	S.reload(fighter,4)
	check(not S.attack(r,fighter,5,false),"reload lock")
	S.step(r,6,.05)
	check(fighter.ammo==16,"reload")
	check(S.pulse(r,fighter,7) and e.stun==10 and not S.pulse(r,fighter,8),"pulse cooldown")
	r.wave,r.started,r.spec=2,0,{map=1}
	e.stun=40
	S.step(r,15,.05)
	check(r.storm=="Charging" and fighter.hp==100,"warn before damage")
	S.step(r,17,.05)
	check(r.storm=="Live" and fighter.hp==82,"core hit")
	r.spec.map=2
	S.step(r,27,.05)
	check(r.storm=="Live" and fighter.hp==82,"outer ring safe center")
	fighter.pos=Vector3.new(28,0,0)
	S.step(r,41,.05)
	check(fighter.hp==64,"outer ring hit")
end
local ok,msg=pcall(test)
server:Destroy()
assert(ok,tostring(msg))
return "PASS "..checkCount.." relay checks"
