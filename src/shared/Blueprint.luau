-- Only these pieces can cross the network. Dimensions are in studs.
local B={}
B.parts={
	{"Deck",12,1,12},{"Brick wall",12,9,1},{"Low cover",8,3,2},{"Ramp",8,1,12},
	{"Column",3,11,3},{"Steps",8,5,10},{"Bench",6,2,2},{"Planter",4,3,4},
	{"Beacon",2,7,2},{"Cargo",4,4,4},{"Arch",12,10,2},{"Race pad",9,1,9},
	{"Med station",5,1,5},{"Booth",10,8,6},{"Bridge",7,1,18},{"Hedge",10,5,3},
	{"Palm",4,10,4},{"Table",5,3,5},{"Runway",16,1,8},{"Spinner",3,5,3},
}
B.colors={"pink","gold","sky","mint","violet","orange","white","coal"}
B.materials={"Paint","Brick","Glass","Neon"}
local F,V,R=CFrame.new,Vector3.new,CFrame.Angles
local function integer(n,max)
	return type(n)=="number" and n%1==0 and n>=0 and n<=max
end
function B.valid(a)
	return type(a)=="table" and #a==7 and integer(a[1],#B.parts) and a[1]>0
		and integer(a[2],96) and integer(a[3],32) and integer(a[4],96)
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
	if k==4 then
		box(F(0,3,0)*R(.46,0,0),8,1,13.4,c)
	elseif k==6 then
		for i=1,5 do box(F(0,i*.5,6-i*2),8,i,2,if i%2==0 then c else "slate") end
	elseif k==11 then
		for _,s in {-5,5} do box(F(s,5,0),2,10,2,c) end
		box(F(0,9,0),12,2,2,c)
		g:box(F(0,8,0),9,.3,2.1,"!gold")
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
		elseif k==19 then g:box(F(0,1.05,0),14,.1,1,"!gold")
		elseif k==20 then g:ring(F(0,5,0),2,3,.4,"!pink",12) end
	end
end
function B.scene(world,spec)
	local base=F(spec.origin)
	if spec.mode=="studio" or spec.mode~="parkour" then
		world:place("Studio floor",base,function(g)
			local size=if spec.mode=="studio" then 124 else 100
			g:box(F(0,-2,0),size,4,size,"slate",2)
			g:hit(F(0,-2,0),size,4,size)
			for j=1,4 do
				local f=R(0,j*math.pi/2,0)
				g:box(f*F(0,0,size/2),size,.35,.6,"!cyan")
				if spec.mode~="studio" then
					g:box(f*F(0,2,size/2),size,4,1,"ink")
					g:hit(f*F(0,2,size/2),size,4,1)
				end
			end
			if spec.mode=="studio" then
				for j=-48,48,4 do
					g:box(F(j,.045,0),.14,.05,96,"!cyan")
					g:box(F(0,.045,j),96,.05,.14,"!cyan")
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
	for _,a in objects do if a[1]==12 then table.insert(nodes,B.point(a)+Vector3.yAxis) end end
	return nodes
end
return B
