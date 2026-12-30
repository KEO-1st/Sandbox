local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Shared=RS.Shared
local A=require(Shared.Activities)
local Arena=require(Shared.Arena)
local modes=require(Shared.Content).modes
local Profiles=require(script.Parent.Profiles)
local Swarm=require(script.Parent.Swarm)
local V,F=Vector3.new,CFrame.new
local remote=Instance.new("RemoteEvent")
remote.Name="Festival"
local users,rounds,queues={},{},{}
local function send(u,...)
	remote:FireClient(u.player,...)
end
local function boards()
	local byMap={}
	for p,u in users do
		for key,score in u.data.records do
			byMap[key]=byMap[key] or {}
			table.insert(byMap[key],{p.Name,score})
		end
	end
	for key,rows in byMap do
		table.sort(rows,function(a,b)
			if key:find("parkour") then return a[2]<b[2] end
			return a[2]>b[2]
		end)
	end
	return byMap
end
local function profile(u,message)
	send(u,"profile",u.data,boards(),message)
end
local function rig(u)
	local char=u.player.Character
	local root=char and char:FindFirstChild("HumanoidRootPart")
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	if root and hum and hum.Health>0 then return root,hum end
end
local function teleport(u,pos)
	local root=rig(u)
	if not root then return end
	root.AssemblyLinearVelocity=Vector3.zero
	root.AssemblyAngularVelocity=Vector3.zero
	root.CFrame=F(pos)
	u.last=pos
	u.grace=os.clock()+.6
end
local function trail(u)
	local root=rig(u)
	if not root then return end
	local old=root:FindFirstChild("SkyTrail")
	if old then old:Destroy() end
	local row=A.trails[u.data.trail]
	if not row or (u.round and u.round.spec.mode=="hide_seek") then return end
	local tr=Instance.new("Trail")
	tr.Name="SkyTrail"
	tr.Color=ColorSequence.new(Color3.fromHex(row[2]),Color3.fromRGB(255,248,216))
	tr.Transparency=NumberSequence.new(.12,1)
	tr.Lifetime=.49
	tr.LightEmission=.85
	for i=0,1 do
		local name="Ribbon"..i
		local a=root:FindFirstChild(name) or Instance.new("Attachment")
		a.Name=name
		a.Position=V(0,i*1.45-1,.85)
		a.Parent=root
		tr["Attachment"..i]=a
	end
	tr.Parent=root
end
local function unqueue(u)
	if not u.queue then return end
	local q=queues[u.queue]
	table.remove(q.players,table.find(q.players,u))
	if #q.players==0 then queues[u.queue]=nil end
	u.queue=nil
	send(u,"queue")
end
local function leave(u,message)
	unqueue(u)
	local r=u.round
	if r then
		table.remove(r.players,table.find(r.players,u))
		if #r.players==0 then
			rounds[r.slot]=nil
			r.model:Destroy()
		end
		u.round=nil
		local _,hum=rig(u)
		if hum then hum.WalkSpeed=16 u.player.Character.HumanoidRootPart.Anchored=false end
		teleport(u,V(0,4,32))
		trail(u)
	end
	send(u,"home")
	profile(u,message)
end
local function reward(u,text,amount,score)
	local r=u.round
	if r.spec.practice or r.spec.mode=="studio" then leave(u,text) return end
	local n=Profiles.award(u.data,r.key,amount,score,r.spec.mode=="parkour")
	leave(u,text.."   +"..n.." coins")
end
local function begin(list,mode,index,practice)
	local slot=1
	while rounds[slot] do slot+=1 end
	local key=mode..index
	local spec={origin=V(1200+slot*760,200,0),mode=mode,map=index,practice=practice}
	if mode=="studio" or practice then spec.steps=table.clone(list[1].data.draft)
	elseif mode=="parkour" then spec.steps=A.courses[index] end
	local r={spec=spec,players=list,key=key,slot=slot,serial=0,wave=0,started=os.clock(),enemies={}}
	r.model=Arena.build(spec,false)
	r.model.Parent=workspace
	if spec.steps then r.path=A.route(spec.steps) end
	if mode=="zombie_survival" then Swarm.nextWave(r) end
	rounds[slot]=r
	local secret=math.random(#list)
	local sheriff=(secret-1+math.random(1,math.max(1,#list-1)))%#list+1
	for i,u in list do
		u.queue=nil
		u.round=r
		u.role=""
		if mode=="murder_mystery" then u.role=if i==secret then "Murderer" elseif i==sheriff then "Sheriff" else "Innocent" end
		if mode=="hide_seek" then u.role=if i==secret then "Seeker" else "Hider" end
		u.hp,u.maxHP,u.power,u.kills,u.nextHit,u.chill=100,100,24,0,0,0
		u.upgrade=false
		u.prop=if u.role=="Hider" then 1 else 0
		u.step,u.save,u.began,u.checkTime=1,1,nil,0
		local angle=2*math.pi*i/#list+.45
		u.pos=if spec.steps or u.role=="Seeker" then V(0,4,0) else V(math.sin(angle)*39,4,math.cos(angle)*39)
		if mode=="zombie_survival" then u.pos=V((i-1)*5,4,0) end
		teleport(u,spec.origin+u.pos)
		trail(u)
		send(u,"begin",spec,u.role)
	end
end
local function queue(u,mode,index,team)
	if type(mode)~="string" or not modes[mode] or not modes[mode].enabled then return end
	local row=A[mode]
	if index~=1 and index~=2 then return end
	if row.min==1 and team~=true then begin({u},mode,index) return end
	if row.max==1 then return end
	local key=mode..index
	local q=queues[key] or {mode=mode,index=index,players={}}
	queues[key]=q
	u.queue=key
	table.insert(q.players,u)
end
local function tickQueues(t)
	for k,q in queues do
		local row=A[q.mode]
		local min=math.max(2,row.min)
		if #q.players>=min then q.at=q.at or t+5 else q.at=nil end
		if q.at and (q.at<=t or #q.players>=row.max) then
			queues[k]=nil
			local group={}
			for i=1,math.min(#q.players,row.max) do table.insert(group,table.remove(q.players,1)) end
			if #q.players>0 then q.at=nil queues[k]=q end
			begin(group,q.mode,q.index)
		else
			for _,u in q.players do
				send(u,"queue",row.maps[q.index],#q.players,min,if q.at then math.ceil(q.at-t) else nil)
			end
		end
	end
end
local function reset(u)
	local r=u.round
	u.step=u.save
	u.checkTime=os.clock()
	u.pos=r.path[u.save]+V(0,4,0)
	teleport(u,r.spec.origin+u.pos)
end
local function race(r,u,t)
	local path=r.path
	if u.pos.Y<path[u.step].Y-8 or (u.pos-path[u.step]).Magnitude>25 then reset(u) return end
	if not u.began then
		if (u.pos*V(1,0,1)).Magnitude<3 then return end
		u.began=t
		u.checkTime=t
	end
	local goal=path[u.step+1]
	if not goal then return end
	local d=u.pos-goal
	local _,hum=rig(u)
	if math.abs(d.X)<4.3 and math.abs(d.Z)<4.3 and d.Y>1 and d.Y<4.8
		and hum and hum.FloorMaterial~=Enum.Material.Air and t-u.checkTime>.33 then
		u.checkTime=t
		u.step+=1
		if u.step%4==1 then u.save=u.step end
		if u.step==#path then
			local elapsed=math.ceil((t-u.began)*100)/100
			reward(u,("Finish  %.2f s"):format(elapsed),if r.spec.map==2 then 30 else 20,elapsed)
		end
	end
end
local function resolve(r,t)
	local mode=r.spec.mode
	local elapsed=t-r.started
	local one,others=0,0
	for _,u in r.players do
		if u.hp>0 then
			if u.role=="Murderer" or u.role=="Seeker" then one+=1 else others+=1 end
		end
	end
	if mode=="zombie_survival" then
		if others==0 then
			for _,u in table.clone(r.players) do
				local cleared=if r.intermission then r.wave else r.wave-1
				reward(u,"Waves cleared  "..cleared,math.min(250,cleared*6+u.kills),cleared)
			end
		end
	elseif mode=="hide_seek" or mode=="murder_mystery" then
		if one==0 or others==0 or elapsed>=r.duration then
			local soloWins=others==0 and one>0
			for _,u in table.clone(r.players) do
				local won=soloWins==(u.role=="Murderer" or u.role=="Seeker")
				local score=(u.data.records[r.key] or 0)+(if won then 1 else 0)
				if elapsed<8 then leave(u,"Match cancelled")
				else reward(u,if won then "Victory" else "Round over",if won then 25 else 6,score) end
			end
		end
	end
end
local function attack(u,t,blade)
	local r=u.round
	if not r or r.spec.steps or u.hp<=0 or u.nextHit>t or not u.pos then return end
	local hit
	if r.spec.mode=="zombie_survival" then
		hit=Swarm.attack(r,u,t,blade)
	else
		local seeker=u.role=="Seeker"
		local gun=u.role=="Sheriff"
		if not (gun or seeker or u.role=="Murderer") or t-r.started<(if seeker then 15 else 5) then return end
		local params=RaycastParams.new()
		params.FilterType=Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances={r.model}
		local d,target=if gun then 65 else 7,nil
		for _,v in r.players do
			local delta=v.pos-u.pos
			if v~=u and v.hp>0 and delta.Magnitude<d and not workspace:Raycast(u.pos+r.spec.origin,delta,params) then
				d,target=delta.Magnitude,v
			end
		end
		u.nextHit=t+(if seeker then 2 else 1.25)
		if target then
			hit=target.pos
			if gun and target.role~="Murderer" then u.hp=0 else target.hp=0 end
		end
	end
	if hit then
		for _,v in r.players do send(v,"hit",u.player.UserId,hit,blade or u.role=="Murderer") end
	end
end
local function update(r,t,dt)
	local mode=r.spec.mode
	local elapsed=t-r.started
	r.duration=if mode=="hide_seek" then 105 else 135
	for _,u in table.clone(r.players) do
		local root,hum=rig(u)
		if not root then leave(u,"Run ended") continue end
		local delta=root.Position-u.last
		local flat=(delta*V(1,0,1)).Magnitude
		if (t>u.grace and (flat>math.max(9,dt*44) or delta.Y>10)) or (t<=u.grace and flat>12) then
			teleport(u,u.last)
		else
			u.last=root.Position
			u.pos=root.Position-r.spec.origin
		end
		if mode=="parkour" then race(r,u,t)
		elseif mode=="studio" then
			if u.pos.Magnitude>12 then teleport(u,r.spec.origin+V(0,4,0)) end
		else
			if u.hp>0 and (math.max(math.abs(u.pos.X),math.abs(u.pos.Z))>50 or math.abs(u.pos.Y)>17) then
				teleport(u,r.spec.origin+V(0,4,0))
			end
			local held=u.hp<=0 or (u.role=="Seeker" and elapsed<15)
			hum.WalkSpeed=if held then 0 elseif t<u.chill or u.role=="Hider" then 11 else 16
			if u.hp<=0 and not root.Anchored then
				root.Anchored=true
				teleport(u,r.spec.origin+V(0,64,0))
			end
		end
	end
	if #r.players==0 then return end
	if mode=="zombie_survival" then Swarm.step(r,t,dt) end
	resolve(r,t)
	if t<(r.sent or 0) then return end
	r.sent=t+.105
	local people={}
	for _,u in r.players do
		table.insert(people,{id=u.player.UserId,prop=u.prop,alive=u.hp>0})
	end
	for _,u in r.players do
		send(u,"state",{seconds=if mode=="parkour" then (if u.began then t-u.began else 0) else elapsed,
			remaining=math.ceil(r.duration-elapsed),wave=r.wave,enemies=r.enemies,hp=u.hp,maxHP=u.maxHP,
			kills=u.kills,step=u.step,people=people,upgrade=u.upgrade,rest=r.intermission and math.ceil(r.intermission-t)})
	end
end
local function edit(u,cmd,i)
	local draft=u.data.draft
	if cmd=="test" and #draft>0 then
		leave(u)
		begin({u},"parkour",1,true)
		return
	elseif cmd=="undo" then table.remove(draft)
	elseif cmd=="add" and type(i)=="number" and A.steps[i] and #draft<24 then table.insert(draft,i)
	else return end
	local r=u.round
	r.spec.steps=table.clone(draft)
	r.model:Destroy()
	r.model=Arena.build(r.spec,false)
	r.model.Parent=workspace
	send(u,"begin",r.spec,"")
end
local function request(player,cmd,i,j,k)
	local u=users[player]
	if not u or type(cmd)~="string" then return end
	local t=os.clock()
	if t<(u.allow or 0) then return end
	u.allow=t+.085
	if cmd=="ready" then profile(u) return end
	if cmd=="leave" then leave(u,"Back at The Pulse") return end
	if u.queue or not rig(u) then return end
	local r=u.round
	if r then
		if r.spec.mode=="studio" then u.allow=t+.18 edit(u,cmd,i)
		elseif cmd=="retry" and r.path then reset(u)
		elseif cmd=="fire" then attack(u,t,i==true)
		elseif cmd=="prop" and u.role=="Hider" then u.prop=u.prop%3+1
		elseif cmd=="boost" and u.upgrade and r.intermission then
			if i==1 then u.power+=12 elseif i==2 then u.maxHP+=45 u.hp=u.maxHP else return end
			u.upgrade=false
		end
		return
	end
	if cmd=="join" then queue(u,i,j,k)
	elseif cmd=="build" then begin({u},"studio",1)
	elseif cmd=="shop" and type(i)=="number" and A.trails[i] then
		local d=u.data
		local key=tostring(i)
		local price=A.trails[i][3]
		if not d.owned[key] then
			if d.coins<price then profile(u,"Earn "..(price-d.coins).." more coins") return end
			d.coins-=price
			d.owned[key]=true
		end
		d.trail=if d.trail==i then 0 else i
		trail(u)
		profile(u,if d.trail==0 then "Trail removed" else A.trails[i][1].." equipped")
	end
end
return function()
	local function add(player)
		local data=Profiles.load(player)
		if not player.Parent then Profiles.release(player) return end
		local u={data=data,player=player}
		users[player]=u
		player.CharacterAdded:Connect(function(char)
			if u.round or u.queue then leave(u,"Character reset") end
			char:WaitForChild("HumanoidRootPart",10)
			trail(u)
		end)
		trail(u)
		profile(u)
	end
	Players.PlayerAdded:Connect(add)
	for _,player in Players:GetPlayers() do task.spawn(add,player) end
	Players.PlayerRemoving:Connect(function(player)
		local u=users[player]
		if u then
			leave(u)
			users[player]=nil
			Profiles.release(player)
		end
	end)
	remote.OnServerEvent:Connect(request)
	remote.Parent=RS
	local last=os.clock()
	local nextQueue=0
	game:GetService("RunService").Heartbeat:Connect(function()
		local t=os.clock()
		if t-last<.045 then return end
		local dt=math.min(t-last,.2)
		last=t
		if t>nextQueue then tickQueues(t) nextQueue=t+.45 end
		for _,r in rounds do update(r,t,dt) end
	end)
end
