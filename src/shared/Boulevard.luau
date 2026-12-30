local sculpt=require(script.Parent.Sculpt)
local F,A,V=CFrame.new,CFrame.Angles,Vector3.new
local pi=math.pi
local function arcade(g)
	-- Recessed curtain wall, stepped crown, copper rings and rooftop aerial.
	g:disc(F(0,-.45,0),19,1.4,"coal",24)
	g:disc(F(0,39,0),18,78,"glass",24,16)
	for i=0,10 do
		local r=18.6-i*.19
		local y=7.4*i+3
		g:disc(F(0,y,0),r,1.24,"white",18)
		g:disc(F(0,y-.71,0),r+.1,.35,"gold",18)
	end
	for i=1,12 do
		local f=A(0,i*pi/6,0)
		g:beam(f*V(0,2,18.2),f*V(0,79,16.1),.52,"steel")
		if i%3==0 then
			g:beam(f*V(0,3,19),f*V(0,81,17),2,"sand")
			g:beam(f*V(0,3,20),f*V(0,82,18),.45,"!lemon")
		end
	end
	g:disc(F(0,79,0),18,3,"red",24)
	g:disc(F(0,82,0),14,4,"white",24,12)
	g:ball(F(0,83,0),11,8,11,"teal",20)
	g:disc(F(0,93,0),1.7,16,"gold",10,.26)
	g:ball(F(0,101,0),1.2,1.2,1.2,"!pink")
end
local function spire(g)
	g:box(F(0,52,0),24,106,23,"glass",4)
	g:box(F(0,108,0),19,11,17,"white",2)
	g:disc(F(0,122,0),8,18,"teal",10,1)
	g:disc(F(0,134,0),.81,10,"!pink",6,.34)
	for i=0,3 do
		local f=A(0,i*pi/2,0)
		g:box(f*F(-6,60,12.1),1.3,91,1.5,"white")
		g:box(f*F(6,60,12.1),1.3,94,1.5,"!cyan")
		for j=1,5 do
			g:box(f*F(0,22+j*15,12),14,.88,1,"steel")
		end
	end
end
local function radio(g)
	g:disc(F(0,0,0),12,1.2,"ink",26)
	g:ring(F(0,.6,0),10,12,.58,"!gold",26)
	sculpt(g,"Tempo",F(0,7.6,0)*A(0,0,-.11),3.6)
end
local function board(g)
	g:box(F(),11,24,2,"ink",1)
	g:box(F(0,0,1),10,23,.4,"pink",.5)
	for j=1,10 do
		g:box(F(0,-10+j*1.91,1.26)*A(0,0,.21),9.8,.85,.1,"rose")
		for _,s in {-1,1} do g:disc(F(s*5,j*2.35-13,1.32)*A(pi/2,0,0),.18,.16,"!lemon",6) end
	end
	sculpt(g,"Tempo",F(0,.65,1.65)*A(0,0,.13),1.52)
	g:label(F(0,-5,2),10,3.8,"TEMPO","white")
	g:label(F(0,-8.3,2),9,2.4,"FM  88.6","lemon")
end
return function(w)
	for _,s in {-1,1} do
		for j,p in {{77,-132,2},{18,-126,-4},{73,141,-4},{168,77,-4}} do
			-- Towers sit on the back roofs or the far edge, clear of the roadways.
			w:place("Crown",F(s*p[1],p[3]+24+(if s==1 and j==2 then 6 else 0),p[2]),arcade)
		end
		w:place("Tempo FM",F(s*36,29,-38)*A(0,-s*.45,-s*.08),board)
		w:place("Tempo FM",F(s*26,25,88)*A(0,-s*1.45,.03),board)
	end
	for j=1,38 do
		local a=j*pi/19
		local r=456+89*math.sin(7*a)
		local slender=j%3~=0
		local item=w:place(if slender then "Spire" else "Crown",F(r*math.sin(a),-197,r*math.cos(a))*A(0,a,0),if slender then spire else arcade)
		if item then item:ScaleTo((if slender then 1.33 else 1.96)+math.sin(j*8.3)*.52) end
	end
	w:place("Tempo",F(0,22,-35),radio)
	w:place("Tempo",F(-184,28,24)*A(0,1.45,0),radio)
end
