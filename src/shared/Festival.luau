-- Street graphics, cloud sea and perimeter gardens.
local F,A,V=CFrame.new,CFrame.Angles,Vector3.new
local pi,sin,cos=math.pi,math.sin,math.cos
local function cloud(g)
	local function v(i,j)
		local r=i*40+.05
		local a=j*pi/32
		local x,z=r*cos(a),r*sin(a)
		local h=math.noise(x*.009,z*.009,7)*48+math.noise(x*.021,z*.021,4)*12
		return V(x,-175+h+math.clamp((r-245)*.12,0,54),z)
	end
	for i=0,17 do
		for j=1,64 do
			g:face(if v(i,j).Y< -170 then "9BB7E3" else "B8CEFA",v(i,j),v(i,j+1),v(i+1,j+1),v(i+1,j))
		end
	end
end
local function tableSet(g)
	g:disc(F(0,1.5,0),.55,3,"ink",8)
	g:disc(F(0,3,0),3.8,.46,"white",14)
	g:disc(F(0,6,0),.22,7,"gold",8)
	for j=1,12 do
		local a,b=j*pi/6,(j+1)*pi/6
		local function v(t) return V(7*cos(t),7,7*sin(t)) end
		local c=if j%2==0 then "pink" else "lemon"
		g:face(c,v(a),V(0,10,0),v(b))
		g:face(c,v(a),v(b),v(b)-V(0,1,0),v(a)-V(0,1,0))
	end
	for j=0,3 do
		local cf=A(0,j*pi/2,0)*F(5.5,0,0)
		g:disc(cf*F(0,.7,0),.65,1.4,"ink",8)
		g:disc(cf*F(0,1.5,0),1.58,.6,"orange",9)
	end
	g:hit(F(0,1.5,0),6,3,6)
end
local function pennant(g,c)
	g:box(F(0,11,0),.46,22,.46,"coal")
	g:box(F(3.5,22,0),8,.48,.5,"gold")
	g:box(F(3.7,15,0),6.3,13,.28,c)
	for j=1,3 do
		for _,s in {-1,1} do
			g:box(F(3.7+s*1.06,10+j*2.9,0)*A(0,0,s*.69),.91,3.31,.4,"white")
		end
	end
end
local function marquee(g)
	for _,s in {-1,1} do
		for j=1,4 do
			local cf=F(s*(12.9+j*1.24),12.6,-26.22)
			g:box(cf,.69,2+math.abs(sin(j*1.54))*5,.3,if j%2==0 then "!cyan" else "!pink")
		end
		for i=0,6 do
			local f=F(s*(22+i*1.42),.36,0)
			for _,z in {-1,1} do g:box(f*F(s*2,0,z*1.46)*A(0,-s*z*.45,0),.53,.05,3.26,if i%2==0 then "sky" else "violet") end
		end
	end
	for i=1,24 do
		local a=i*pi/12
		local cf=A(0,a,0)*F(0,.32,28)
		g:box(cf,5,.026,.74,if i%3==0 then "pink" else "steel")
		for j=1,3 do g:box(cf*F(1.45*j-3,0,2.3),.72,.025,1.45,"slate") end
	end
	for j=-3,3 do
		g:box(F(j*2,.33,36),1.1,.035,3,"steel")
	end
	for _,y in {7.5,18.7} do g:box(F(0,y,-26.36),35,.25,.33,"!pink") end
end
local function park(g)
	g:disc(F(0,.11,0),23,.25,"moss",16)
	g:disc(F(0,.26,0),20,.12,"leaf",16)
	g:ring(F(0,.34,0),19,20,.08,"lime",16)
	for i=1,7 do
		local cf=A(0,i*pi/4,0)*F(16,0,0)
		g:ball(cf*F(0,2,0),3.5,2.6,4.5,"moss",6)
		g:ball(cf*F(.3,3,2),2,2,2,"lime",6)
	end
end
return function(w)
	w:place("Cloudbank",F(),cloud)
	w:place("Dance floor",F(),marquee)
	for i,p in {{-92,152},{91,154},{-202,31},{-194,-69},{-128,-132},{76,-130},
		{-72,52},{72,49},{38,177},{-39,176},{-173,91},{158,70}} do
		w:place("Green",F(p[1],0,p[2]),park)
	end
	for i,p in {{-90,157},{90,157},{-69,169},{65,167},{-69,109},{69,109},
		{-120,-89},{75,-54},{-78,-53},{22,-147},{-22,-147},{160,39},{-123,36}} do
		w:place("Juice stand",F(p[1],0,p[2]),tableSet)
	end
	for _,s in {-1,1} do
		for i,p in {{121,-66},{121,38},{121,99},{58,86},{25,157},{43,-91},{89,6},{27,-53}} do
			local c=({"grape","pink","orange","blue"})[i%4+1]
			w:place("Banner"..c,F(p[1]*s,0,p[2])*A(0,-s*.45,0),function(g) pennant(g,c) end)
		end
	end
end
