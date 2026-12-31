-- One cell is 88 studs. Both simulation and rendering use the same doors.
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local S={}
local layouts={
	{{0,0},{1,0},{-1,0},{0,-1},{0,1}},
	{{0,0},{1,0},{0,-1},{1,-1},{-1,-1},{1,1}},
}
function S.layout(map)
	local rooms,doors={},{}
	for i,v in layouts[map] do rooms[i]=V(v[1]*88,0,v[2]*88) end
	for i,a in rooms do
		for j,b in rooms do
			if i<j and (a-b).Magnitude==88 then
				table.insert(doors,{a=i,b=j,pos=(a+b)/2})
			end
		end
	end
	return rooms,doors
end
function S.cell(rooms,pos)
	for i,v in rooms do
		if math.abs(pos.X-v.X)<=44.1 and math.abs(pos.Z-v.Z)<=44.1 then return i end
	end
end
function S.init(r)
	r.rooms,r.doors=S.layout(r.spec.map)
	r.open={}
	r.access={[1]=true}
end
function S.near(r,p)
	if not r.doors or p.hp<=0 then return end
	for i,d in r.doors do
		if not r.open[i] and (p.pos-d.pos).Magnitude<12 then return i end
	end
end
function S.unlock(r,p)
	local i=S.near(r,p)
	if not i then return end
	local d=r.doors[i]
	if not (r.access[d.a] or r.access[d.b]) then return end
	r.open[i]=true
	r.access[d.a],r.access[d.b]=true,true
	r.model["Door"..i]:Destroy()
	return true
end
function S.waypoint(r,from,to)
	if not r.rooms then return to end
	local a,b=S.cell(r.rooms,from),S.cell(r.rooms,to)
	if not a or not b or a==b then return to end
	local q,seen={b},{[b]=true}
	local cursor=1
	while q[cursor] do
		local v=q[cursor]
		cursor+=1
		for i,d in r.doors do
			if not r.open[i] or (d.a~=v and d.b~=v) then continue end
			local other=if d.a==v then d.b else d.a
			if other==a then return d.pos+(r.rooms[v]-d.pos).Unit*5 end
			if not seen[other] then seen[other]=true table.insert(q,other) end
		end
	end
	return from
end
function S.build(world,base,spec)
	local rooms,doors=S.layout(spec.map)
	local cold=spec.map==1
	local c=if cold then "cyan" else "orange"
	local wall=if cold then "blue" else "plum"
	local function panel(g)
		g:box(F(0,6,0),32,12,2,wall,.65)
		g:hit(F(0,7,0),32,14,2)
		for j=-1,1 do
			local f=F(j*10,6,0)
			g:box(f,9,7,2.32,"ink",.5)
			g:box(f,8,6,2.46,"glass",.5)
			for y=-2,2,2 do g:box(f*F(0,y,0),8,.24,2.6,"coal") end
			g:box(f*F(0,-5,0),6,.31,2.45,"!"..c)
		end
		g:box(F(0,12,0),32,1.6,4,"ink",.45)
		g:box(F(0,11,0),32,.25,3,"!"..c)
	end
	for i,center in rooms do
		local cf=base*F(center)
		world:place("Floor",cf,function(g)
			g:hit(F(0,-2,0),88,4,88)
			g:box(F(0,-2,0),88,4,88,"slate",1)
			for j=1,4 do
				local f=R(0,j*math.pi/2,0)
				g:box(f*F(0,.03,27),17,.05,34,"road")
				for s=-1,1,2 do g:box(f*F(s*8,.07,27),.23,.05,34,"lemon") end
				for k=1,6 do g:box(f*F(0,.08,8+k*5),.38,.04,2,"white") end
			end
			g:ring(F(0,.06,0),8,8.65,.08,c,24)
		end)
		for j=1,4 do
			local rot=R(0,j*math.pi/2,0)
			local f=cf*rot*F(0,0,44)
			local other=S.cell(rooms,center+rot*V(0,0,88))
			if other and other<i then continue end
			for _,s in {-1,1} do world:place("Windows",f*F(s*28,0,0),panel) end
			if not other then
				world:place("Windows",f,panel)
				world:place("Tower",f*F(0,0,10),function(g)
					g:disc(F(0,14,0),9,32,wall,12,7)
					for k=1,5 do
						g:disc(F(0,10+k*4,0),9,2.4,"glass",12)
						g:ring(F(0,11+k*4,0),8,9.4,.41,"!"..c,12)
					end
					g:ball(F(0,30,0),8,6,8,"steel",10)
					g:disc(F(0,39,0),.22,11,"gold",8)
					g:ball(F(0,45,0),.65,.65,.65,"!red")
				end)
			else
				world:place("Arch",f,function(g)
					for _,s in {-1,1} do
						g:box(F(s*12,8,0),3,16,5,"coal",.9)
						g:box(F(s*12,7,0),1,12,5.2,"!"..c)
						g:hit(F(s*12,8,0),3,16,5)
					end
					g:box(F(0,15,0),30,4,6,"ink",.8)
					g:hit(F(0,15,0),30,4,6)
					for _,s in {-1,1} do g:label(F(0,15,s*3.1)*R(0,if s==1 then 0 else math.pi,0),22,3,spec.mode=="zombie_survival" and "ZOMBIE SURVIVAL" or "","white") end
				end)
			end
		end
		for j=1,4 do
			local f=cf*R(0,j*math.pi/2,0)*F(23,0,23)
			if i==3 or i==5 then
				world:place("Shelter",f,function(g)
					g:box(F(0,11,0),22,1,20,wall,1.5)
					g:hit(F(0,11,0),22,1,20)
					for n=-2,2 do g:box(F(n*4,10.35,0),2,.18,16,if n%2==0 then "!"..c else "ink") end
					for _,x in {-9,9} do
						for _,z in {-8,8} do
							g:disc(F(x,5,z),1,11,"steel",8)
							g:hit(F(x,5,z),2,11,2)
							g:disc(F(x,2,z),1.2,.4,"!gold",8)
						end
					end
				end)
			elseif i==4 or i==6 then
				world:place("Tanks",f,function(g)
					g:hit(F(0,5,0),11,10,11)
					g:disc(F(0,5,0),6,10,"steel",12)
					g:ball(F(0,10,0),6,4,6,"white",12)
					for n=1,3 do g:ring(F(0,3*n,0),5.6,6.3,.47,"!"..c,12) end
					g:beam(V(0,13,0),V(0,19,0),2.5,"coal")
					g:beam(V(0,19,0),V(0,19,-18),2.5,"coal")
					g:beam(V(0,19,-18),V(0,12,-18),2.5,"gold")
				end)
			elseif (j+i+spec.map)%3==0 then
				world:place("Cargo",f,function(g)
					g:hit(F(0,2,0),12,4,6)
					g:box(F(0,2,0),12,4,6,"gold",.6)
					for k=-2,2 do g:box(F(k*2,2,0),.44,4.3,6.3,"coal",.15) end
				end)
			else
				world:place("Pipes",f,function(g)
					g:hit(F(0,5,0),8,10,8)
					g:disc(F(0,5,0),4.6,10,"coal",10)
					for k=1,4 do g:ring(F(0,k*2,0),4,4.78,.42,"!"..c,10) end
					g:disc(F(0,11,0),5,2,"steel",10,3)
					g:disc(F(0,16,0),2.5,8,"ink",10)
					g:disc(F(0,20,0),3,.8,"gold",10)
				end)
			end
		end
		if i>1 then
			world:place("Medic",cf,function(g)
				g:disc(F(0,.15,0),4,.3,"teal",16)
				for k=1,2 do g:box(R(0,k*math.pi/2,0)*F(0,.37,0),5,.15,1.2,"!mint") end
			end)
		end
	end
	for i,d in doors do
		world:place("Door"..i,base*F(d.pos)*R(0,if rooms[d.a].X==rooms[d.b].X then 0 else math.pi/2,0),function(g)
			g:hit(F(0,6.5,0),22,13,1)
			g:box(F(0,6.5,0),22,13,1,"coal")
			for j=1,8 do g:box(F(0,j*1.5,0),21,.85,1.23,"steel",.22) end
			g:box(F(0,6,0),14,3,1.55,"ink",.3)
			for _,s in {-1,1} do g:label(F(0,6,s*.82)*R(0,if s==1 then 0 else math.pi,0),13,2.6,"UNLOCK","lemon") end
		end)
	end
end
return S
