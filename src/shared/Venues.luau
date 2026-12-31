-- Layered facades and overhead silhouettes outside the combat lanes.
local F,R,V=CFrame.new,CFrame.Angles,Vector3.new
local pi=math.pi
local Venues={}
local function hotel(g,alt)
	local c=if alt then "grape" else "plum"
	g:box(F(0,17,-3),24,24,7,c,1)
	for _,y in {11,19,27} do
		g:box(F(0,y,1),24,.88,4,"ink")
		g:box(F(0,y,3),24,.22,.27,"!gold")
		for x=-8,8,8 do
			g:box(F(x,y-4,.68),5.1,6,.38,"ink")
			g:box(F(x,y-4,1),4.6,5.6,.21,if x==0 then "glass" else "sand")
			g:box(F(x,y-4,1.2),.32,5.7,.21,"coal")
			g:box(F(x,y-3,1.21),4.6,.22,.21,"coal")
		end
	end
	for _,s in {-1,1} do
		g:disc(F(10*s,18,1.15),.76,23,"sand",8)
		g:disc(F(10*s,28,1.15),1.35,1,"gold",8)
	end
	g:box(F(0,30,0),21,5,3,"ink",.8)
	g:label(F(0,30,1.64),20,4,if alt then "BACKSTAGE" else "LATE CHECKOUT","gold")
end
local function reactor(g,alt)
	local c=if alt then "orange" else "cyan"
	g:disc(F(0,16,0),9,28,"coal",12,6.6)
	g:disc(F(0,19,0),7.2,15,"!"..c,12)
	for i=1,8 do
		local f=R(0,i*pi/4,0)
		g:beam(f*V(8,9,0),f*V(7.6,29,0),1.27,"ink")
	end
	for y=11,32,5 do g:ring(F(0,y,0),6,8.4,1.36,"steel",12) end
	g:disc(F(0,32,0),7.8,4,"ink",12,10)
	g:ring(F(0,34,0),8,10,.5,"!"..c,14)
	g:box(F(0,12,8),14,5,2,"ink")
	g:label(F(0,12,9.1),13,4,if alt then "MELTDOWN" else "ION  07",c)
end
local function market(g,alt)
	for i=-4,4 do
		g:box(F(i*2.6,12,1)*R(.29,0,0),2.62,.65,9,if i%2==0 then "white" elseif alt then "pink" else "leaf")
	end
	for i=-2,2 do
		g:ball(F(i*4,8.8,4),1,1.4,1,if i%2==0 then "!lemon" else "!rose",6)
	end
	g:box(F(0,16,-1),21,5,3,"teal",1)
	g:label(F(0,16,.65),20,4,if alt then "NIGHT MARKET" else "FRUIT PARADE","white")
end
function Venues.decorate(world,base,spec)
	if not world.draw or spec.objects or spec.steps then return end
	local zombie=spec.mode=="zombie_survival"
	local mystery=spec.mode=="murder_mystery"
	for j=1,4 do
		local f=base*R(0,j*pi/2,0)
		for _,s in {-1,1} do
			local pos=f*F(s*22,0,-52)
			world:place("District",pos,function(g)
				local make=if zombie then reactor elseif mystery then hotel else market
				make(g,spec.map==2)
			end)
		end
		if not zombie then
			world:place("Festival wire",f,function(g)
				for i=1,10 do
					local x=i*7-38
					local y=19+.006*x*x
					g:beam(V(x-7,19+.006*(x-7)^2,-36),V(x,y,-36),.18,"ink")
					g:disc(F(x,y-1,-36),.75,1.5,if i%2==0 then "!gold" else "!pink",6)
				end
			end)
		end
	end
end
function Venues.booth(g,spec)
	if spec.mode=="murder_mystery" then
		for _,s in {-1,1} do
			local f=R(0,if s>0 then 0 else pi,0)
			g:box(f*F(0,5,2.45),6.8,8,.45,"bark")
			g:box(f*F(0,6,2.8),4,2,.32,"ink")
			g:label(f*F(0,6,3.1),3.8,1.8,if spec.map==1 then "SUITE" else "VIP","gold")
			g:disc(f*F(2,4,3)*R(pi/2,0,0),.38,.45,"gold",8)
		end
	else
		for i=-3,3 do
			g:box(F(i*1.95,8,0),1.98,.68,9,if i%2==0 then "pink" else "white")
		end
		for _,s in {-1,1} do g:box(F(0,2.4,2.3*s),12,.45,1,"gold") end
	end
end
return Venues
