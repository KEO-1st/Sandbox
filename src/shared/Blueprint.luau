-- Only these pieces can cross the network. Dimensions are in studs.
local B={}
B.parts={
	{"Deck",12,1,12},{"Brick wall",12,9,1},{"Low cover",8,3,2},{"Ramp",8,1,12},
	{"Column",3,11,3},{"Steps",8,5,10},{"Bench",6,2,2},{"Planter",4,3,4},
	{"Beacon",2,7,2},{"Cargo",4,4,4},{"Arch",12,10,2},{"Race pad",9,1,9},
	{"Med station",5,1,5},{"Booth",10,8,6},{"Bridge",7,1,18},{"Hedge",10,5,3},
	{"Palm",4,10,4},{"Table",5,3,5},{"Runway",16,1,8},{"Spinner",3,5,3},
}
B.groups={"All","Buildings","Walls","Floors","Stairs","Ramps","Decorations","Furniture","Lighting","Vegetation","Barriers","Interactive","Gameplay"}
local groups={4,3,11,6,7,5,8,10,9,7,2,13,12,2,4,10,10,8,4,7}
for i,a in B.parts do a[5]=groups[i] end
for _,row in {
	{"House",20,14,18,2},{"Hall",32,20,26,2},{"Tower",16,33,16,2},{"Shelter",16,9,14,2},
	{"Window",12,9,1,3},{"Doorway",12,9,1,3},{"Tall wall",16,16,1,3},{"Fence",12,4,1,11},
	{"Tile",6,1,6,4},{"Platform",24,1,24,4},{"Path",6,1,18,4},{"Landing",10,1,7,4},
	{"Wide stairs",16,6,12,5},{"Short steps",6,3,6,5},{"Long stairs",9,10,20,5},
	{"Wide ramp",16,1,12,6},{"Long ramp",8,1,20,6},{"Small ramp",6,1,6,6},
	{"Rail",12,3,1,11},{"Blockade",7,4,2,11},{"Gate",18,12,2,2},
	{"Chair",3,3,3,8},{"Sofa",8,3,4,8},{"Desk",6,3,3,8},{"Shelf",5,6,2,8},
	{"Street lamp",2,10,2,9},{"Floor light",2,1,2,9},{"Lantern",2,3,2,9},
	{"Tree",7,14,7,10},{"Bush",5,4,5,10},{"Flower bed",8,2,3,10},
	{"Barrel",3,4,3,7},{"Fountain",9,4,9,7},{"Bollard",1,3,1,11},
	{"Start pad",9,1,9,13},{"Finish pad",9,1,9,13},{"Tall cover",5,7,3,11},
} do table.insert(B.parts,row) end
B.colors={"pink","gold","sky","mint","violet","orange","white","coal"}
B.materials={"Paint","Brick","Glass","Neon"}
local F,V,R=CFrame.new,Vector3.new,CFrame.Angles
local function integer(n,max)
	return type(n)=="number" and n%1==0 and n>=0 and n<=max
end
local function coordinate(n) return type(n)=="number" and integer(n+96,288) end
function B.valid(a)
	return type(a)=="table" and #a==7 and integer(a[1],#B.parts) and a[1]>0
		and coordinate(a[2]) and integer(a[3],96) and coordinate(a[4])
		and integer(a[5],3) and integer(a[6],8) and a[6]>0 and integer(a[7],4) and a[7]>0
end
function B.point(a) return V(a[2]-48,a[3],a[4]-48) end
function B.cf(a) return F(B.point(a))*R(0,a[5]*math.pi/2,0) end
function B.draw(g,a)
	local k=a[1]
	local _,w,h,d=table.unpack(B.parts[k])
	local paint=B.colors[a[6]]
	local c=({paint,"plum","glass","!"..paint})[a[7]]
	local function box(f,x,y,z,color)
		g:box(f,x,y,z,color,.4)
		g:hit(f,x,y,z)
	end
	local group=B.parts[k][5]
	if group==6 then
		box(F(0,d/4,0)*R(math.atan(.5),0,0),w,1,d*math.sqrt(1.25),c)
	elseif group==5 then
		for i=1,h do box(F(0,i*.5,d/2+1-i*2),w,i,2,if i%2==0 then c else "slate") end
	elseif k>=21 and k<=24 then
		for _,s in {-1,1} do
			box(F(s*(w/2-.6),h/2,0),1.2,h,d,c)
			box(F(s*w*.35,h/2,d/2),w*.3,h,1,c)
		end
		box(F(0,h/2,-d/2),w,h,1,c)
		box(F(0,h,0),w+2,1.3,d+2,"ink")
		for y=7,h,7 do
			g:box(F(0,y,d/2+.68),w+.45,.6,1.3,"!"..paint)
			for _,s in {-1,1} do g:box(F(s*w*.35,y-3,d/2+.58),w*.22,4,.25,"glass") end
		end
	elseif k==25 or k==26 or k==41 or k==11 then
		for _,s in {-1,1} do box(F(s*(w/2-1),h/2,0),2,h,d,c) end
		box(F(0,h-1,0),w,2,d,c)
		if k==25 then box(F(0,1.5,0),w,3,d,c) end
		g:box(F(0,8,0),9,.3,2.1,"!gold")
	elseif k>=42 and k<=45 then
		for _,x in {-1,1} do for _,z in {-1,1} do box(F(x*w*.4,h*.24,z*d*.4),.34,h*.48,.34,"ink") end end
		box(F(0,h*.5,0),w,.48,d,c)
		if k~=44 then box(F(0,h*.72,-d*.45),w,h*.56,.48,c) end
		if k==45 then box(F(0,h,0),w,.46,d,c) end
	elseif k>=46 and k<=48 then
		box(F(0,h*.45,0),.44,h*.9,.44,"coal")
		g:disc(F(0,h,0),1,1.6,"!"..paint,8,.75)
		g:disc(F(0,h+.82,0),1.15,.26,c,8)
		g:light(F(0,h,0),paint,15,1)
	elseif k>=49 and k<=51 then
		box(F(0,h*.3,0),if k==49 then 1.3 else w,h*.6,if k==49 then 1.3 else d,"bark")
		for i=-1,1 do g:ball(F(i*w*.24,h*.78-math.abs(i)*.42,0),w*.33,h*.3,d*.48,if i==0 then "lime" else "leaf",7) end
		if k==51 then for i=-3,3 do g:ball(F(i,h+.12,0),.42,.5,.45,c,6) end end
	elseif k>=52 and k<=54 then
		g:disc(F(0,h/2,0),w/2,h,c,12)
		g:hit(F(0,h/2,0),w,h,d)
		for _,y in {.18,.82} do g:ring(F(0,y*h,0),w*.43,w*.53,.28,"ink",12) end
		if k==53 then g:disc(F(0,h,0),4,.29,"sea",16) g:disc(F(0,h+1,0),.6,2,"glass",10) end
	elseif k==17 then
		box(F(0,4,0),1,8,1,"bark")
		for j=1,7 do
			local f=R(0,j*math.pi*2/7,0)*F(0,8,0)
			g:face("leaf",f.Position,f*V(1.7,2,3),f*V(0,-.6,7),f*V(-1.7,2,3))
		end
	else
		box(F(0,h/2,0),w,h,d,c)
		g:box(F(0,h-.24,0),w+.07,.28,d+.07,"ink",.39)
		if k==7 then box(F(0,2.8,-1),6,1.7,.45,c)
		elseif k==8 or k==16 then
			for i=-1,1 do g:ball(F(i*w*.28,h,0),w*.29,1.45,d*.61,"leaf",6) end
		elseif k==9 then g:ball(F(0,7,0),1.52,1.52,1.52,"!"..paint)
		elseif k==13 then
			for j=0,1 do g:box(F(0,1.04,0)*R(0,j*math.pi/2,0),3,.06,1,"!mint") end
		elseif k==14 then
			g:box(F(0,4,3),8,4,.4,"glass")
			g:box(F(0,7,3),11,.5,5,"gold")
		elseif k==55 or k==56 then g:label(F(0,2,0),9,2,if k==55 then "START" else "FINISH","white")
		elseif k==19 then g:box(F(0,1.05,0),14,.1,1,"!gold")
		elseif k==20 then g:ring(F(0,5,0),2,3,.4,"!pink",12) end
	end
end
function B.scene(world,spec)
	local base=F(spec.origin)
	if spec.mode=="studio" or spec.mode~="parkour" then
		world:place("Studio floor",base,function(g)
			local size=304
			g:box(F(0,-2,0),size,4,size,"slate",2)
			g:hit(F(0,-2,0),size,4,size)
			for tier=1,5 do
				local width=size-tier*29
				g:box(F(0,-tier*9,0),width,11,width,if tier%2==1 then "rock" else "shade",26)
				g:box(F(0,-tier*9+3,0),width+.2,.6,width+.2,"!cyan",26)
			end
			for j=1,4 do
				local f=R(0,j*math.pi/2,0)
				g:box(f*F(0,0,size/2),size,.35,.6,"!cyan")
				if spec.mode~="studio" then
					g:box(f*F(0,2,size/2),size,4,1,"ink")
					g:hit(f*F(0,2,size/2),size,4,1)
				end
			end
			if spec.mode=="studio" then
				for j=-144,144,4 do
					g:box(F(j,.045,0),.10,.05,288,"!cyan")
					g:box(F(0,.045,j),288,.05,.10,"!cyan")
				end
			end
		end)
	end
	for _,a in spec.objects do
		world:place(("Kit_%d_%d_%d"):format(a[1],a[6],a[7]),base*B.cf(a),function(g) B.draw(g,a) end)
	end
end
function B.route(objects)
	local nodes={}
	for _,a in objects do if a[1]==12 or a[1]==55 or a[1]==56 then table.insert(nodes,B.point(a)+Vector3.yAxis) end end
	return nodes
end
return B
