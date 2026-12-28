local F,A,V=CFrame.new,CFrame.Angles,Vector3.new
local pi,sin,cos=math.pi,math.sin,math.cos

-- Adapted from Tide Court's swept fronds. One mesh is shared across all copies.
local function palm(g,tall)
	local h=if tall then 25 else 17
	local tip=V(3,h,0)
	for i=1,7 do
		local function trunk(t) return V(3*t*t,h*t,0) end
		local p,q=trunk((i-1)/7),trunk(i/7)
		g:beam(p,q,2.3-i*.15,if i%2==1 then "bark" else "sand")
	end
	for j=1,14 do
		local dir=A(0,j*2.4,0)
		local c=(if tall then {"teal","leaf","lime","mint"} else {"grape","pink","rose","orange"})[j%4+1]
		local function leaf(t) return tip+dir*V(t*(14-j*.46),t*(10+j*.57)-15*t*t,0) end
		for k=0,5 do
			local a,b=k/6,(k+1)/6
			for _,s in {-1,1} do
				local function side(t) return leaf(t)+dir*V(1,-1,3*s*sin(t*pi)) end
				g:face(c,leaf(a),side(a),side(b),leaf(b))
			end
		end
	end
	for i=1,3 do g:ball(F(tip+V(1.1*cos(2*i),-.85,1.1*sin(2*i))),1.2,1.5,1.2,"gold",6) end
end
local function bed(g)
	g:box(F(0,1,0),17,2,9,"coal",2)
	g:box(F(0,1.85,0),17.4,.6,9.4,"cyan",2)
	g:box(F(0,2.2,0),16,.6,8,"moss",2)
	g:hit(F(0,1.45,0),16,2.9,8.6)
	for i=1,7 do
		local f=F(i*2-8,2.2,2*cos(i*2))
		g:ball(f,2.9,1.8+(i%3)*.6,2.4,({"leaf","teal","lime"})[i%3+1],6)
		for j=1,5 do
			local cf=f*A(0,j*1.26,0)
			g:face(if j%2==0 then "mint" else "leaf",cf*V(0,0,0),cf*V(-1.3,3,1.3),cf*V(0,5,2.2),cf*V(1.3,3,1.3))
		end
		local center=f*V(0,4,2.2)
		for k=0,4 do
			local cf=F(center)*A(0,0,k*pi*.4)
			g:face(if i%2==0 then "orange" else "pink",center,cf*V(-.63,1,.3),cf*V(0,1.57,0),cf*V(.63,1,.3))
		end
		g:disc(F(center)*A(pi/2,0,0),.45,.74,"!lemon",6)
	end
end
local function bench(g)
	for i=-2,2 do
		g:box(F(0,1.5,i*.62),12,.36,.55,"orange",.16)
	end
	for _,x in {-4.8,4.8} do g:box(F(x,.7,0),1,1.4,3,"coal",.45) end
	g:box(F(0,2.5,-1.56)*A(-.18,0,0),12,2,.54,"gold",.24)
	g:hit(F(0,.8,0),12,1.65,3)
end
-- Low detail instance of Solace for long sight lines. Same S curve and tilted diffuser.
local function lamp(g)
	g:disc(F(0,.28,0),1.15,.56,"ink",12,1)
	g:disc(F(0,.65,0),.96,.23,"!cyan",12)
	local function path(t) return V(-.08-3.9*t*t+2.68*t^3+.25*sin(2*pi*t),.5+9.9*t,0) end
	for j=1,9 do
		local p,q=path((j-1)/9),path(j/9)
		g:beam(p,q,.62,"coal")
		g:beam(p+V(.25,0,.32),q+V(.25,0,.32),.115,"!cyan")
	end
	local c=F(.33,10.56,0)*A(0,0,.23)
	g:ring(c,1.15,1.93,.65,"grape",17)
	g:ring(c*F(0,-.31,0),1.05,1.86,.25,"!lemon",17)
	g:ring(c*F(0,.34,0),1.1,1.8,.12,"gold",17)
end
local function fountain(g)
	g:disc(F(0,.5,0),14,1,"white",36)
	g:disc(F(0,1.12,0),13,.36,"sea",36)
	g:ring(F(0,1.29,0),12.7,13.3,.24,"!cyan",36)
	g:disc(F(0,2.4,0),3,3,"blue",14,1.75)
	g:disc(F(0,4.2,0),4,.65,"gold",20)
	g:disc(F(0,4.62,0),3.7,.33,"sea",20)
	g:hit(F(0,1,0),6,5,6)
	for i=1,12 do
		local cf=A(0,i*pi/6,0)
		local function water(t) return cf*V(.6+8*t,4.6+14*t-17.25*t*t,0) end
		for k=1,8 do g:beam(water((k-1)/8),water(k/8),.24,if i%2==1 then "!cyan" else "sky") end
		g:ring(F(water(1)),.85,1,.08,"!mint",9)
	end
	g:light(F(0,6,0),"cyan",30,2)
end
return function(w)
	local function plant(x,z,y,tall)
		local cf=F(x,0,z)*A(0,y,0)
		w:place("Hibiscus",cf,bed)
		if tall~=nil then w:place(if tall then "Palm" else "Sorbet",cf,function(g) palm(g,tall) end) end
	end
	for _,s in {-1,1} do
		for _,v in {{32,30,.68,nil},{49,28,.3,true},{36,-18,-.25,true},{72,13,0,true},{72,25,0,nil},
			{83,-8,.65,false},{88,-56,.3,true},{37,-62,.9,true},{15,-62,0,false},
			{19,91,1.57,nil},{20,145,1.57,false},{58,66,1.57,true},{61,126,0,nil},
			{90,124,1.57,false},{123,18,1.57,true},{126,54,1.57,false},{127,-48,1.57,true},
			{161,-120,.1,nil},{87,-151,0,true},{49,-172,.6,false},{72,167,.4,true},
			{160,-50,1.57,false},{160,57,1.57,true},{182,1,0,true},{198,-31,0,false},
			{45,171,.7,true},{38,189,.5,false},{26,201,.1,true},{9,208,.1,nil}} do
			plant(v[1]*s,v[2],v[3]*s,v[4])
		end
		for _,v in {{23,29},{31,-11},{60,5},{26,47},{18,65},{18,114},{116,-4},{117,97},{119,-99},{34,-109},{25,167},{18,196}} do
			w:place("Solace",F(s*v[1],0,v[2])*A(0,if s>0 then pi else 0,0),lamp)
		end
		for _,v in {{31,24,-2.4},{63,18,0},{26,180,-1.57},{16,201,pi},{81,112,.5}} do
			w:place("Lounger",F(s*v[1],0,v[2])*A(0,v[3]*s,0),bench)
		end
	end
	for i=0,43 do
		local t=i*pi/22
		local cf=F(213*cos(t),0,191*sin(t))*A(0,-t-pi/2,0)
		local track=math.sqrt((cf.X-119)^2+(cf.Z-5)^2)
		if math.abs(cf.X)>60 and math.abs(cf.Z)<163 and (cf.X<0 or math.abs(track-110)>28) then
			plant(cf.X,cf.Z,-t-pi/2,i%3~=0)
		end
	end
	w:place("Tide Fountain",F(0,0,181),fountain)
end
