local F,A,V=CFrame.new,CFrame.Angles,Vector3.new
local pi,sin,cos=math.pi,math.sin,math.cos

-- Walking track. The curve is sampled once for both the ribbon and its ramp colliders.
local function circuit(g)
	local last
	for i=0,36 do
		local t=i/36
		local a=.1+2.95*t
		local height=math.min(1,t*3.3,(1-t)*3.3)*30
		local p=V(119+110*sin(a)+33*t^5,height+.19,111*cos(a)+5)
		local tangent=V(110*cos(a)+165*t^4/2.95,0,-111*sin(a))
		local side=tangent.Unit:Cross(Vector3.yAxis)
		local function pt(x,y) return p+side*x+V(0,y,0) end
		if last then
			for _,strip in {{-9,-8,0,"!cyan"},{-8,-6.5,0,"blue"},{-6.5,6.5,0,"orange"},{6.5,8,0,"blue"},{8,9,0,"!cyan"},{-9,9,-2,"ink"}} do
				local l,r,h,c=table.unpack(strip)
				g:face(c,last.pt(l,h),pt(l,h),pt(r,h),last.pt(r,h))
			end
			local cf=CFrame.lookAt((p+last.p)/2,p)
			local length=(last.p-p).Magnitude
			g:hit(cf*F(0,-1,0),18,2,length+.86)
			for _,s in {-1,1} do
				local a1,b1=last.pt(s*9,0),pt(s*9,0)
				g:face("ink",a1,b1,pt(s*9,-2),last.pt(s*9,-2))
				g:beam(pt(s*8.6,0),pt(s*8.6,2.7),.4,"ink")
				g:beam(last.pt(s*8.6,2.7),pt(s*8.6,2.7),.38,"!lemon")
				g:hit(cf*F(s*8.6,1.3,0),.68,2.6,length+1)
				if i%2==0 then g:box(cf*F(s*1.5,.1,0)*A(0,-s*.5,0),3.6,.14,1,"white") end
			end
		end
		if i%5==0 and height>14 then
			g:disc(F(p-V(0,height/2,0)),3.6,height-2,"blue",9,2.7)
			g:disc(F(p-V(0,4,0)),5,2,"gold",10)
			g:hit(F(p-V(0,height/2,0)),6,height-2,6)
		end
		if i%9==0 then
			local f=CFrame.lookAt(p,p+tangent)
			g:ring(f*A(-pi/2,0,0),10,11.5,2.6,"blue",22,0,pi)
			g:ring(f*A(-pi/2,0,0),9.5,10,2.7,"!lemon",22,0,pi)
		end
		last={p=p,pt=pt}
	end
end
local function hedge(g)
	g:box(F(0,3,0),15,6,4.5,"moss",1.8)
	g:box(F(0,5,0),15.5,3,5,"leaf",1.7)
	g:box(F(0,6.48,0),14.5,.5,4.3,"lime",1.8)
	g:hit(F(0,3,0),15,6.7,5)
	for i=-1,1 do g:ball(F(i*4,5.45,2.36),.65,.65,.54,if i==0 then "pink" else "gold",5) end
end
local function topiary(g)
	for i=1,3 do
		g:disc(F(0,i*1.5,0),10-i,1.65,({"moss","leaf","lime"})[i],12)
	end
	for j=1,5 do
		local cf=A(0,j*1.257,0)*F(0,4,4)*A(.95,0,0)
		g:ball(cf*F(0,1,0),2.4,4.7,1.77,"pink",7)
	end
	g:ball(F(0,6,0),3.4,2.4,3.4,"lemon")
	g:hit(F(0,2,0),12,4,12)
end
local function tank(g)
	g:disc(F(0,11,0),9,22,"coal",12)
	g:disc(F(0,15,0),9.25,6,"teal",12)
	g:disc(F(0,18.5,0),9.4,1,"!lime",12)
	for i=0,11 do
		local cf=A(0,i*pi/6,0)*F(0,6,8.95)
		g:box(cf*A(0,0,.49),2.25,4,.44,"gold")
	end
	g:disc(F(0,23,0),10,2,"steel",12)
	g:disc(F(0,25,0),6.3,2,"ink",12)
	g:hit(F(0,12,0),16,24,16)
	g:label(F(0,15,9.6),12,5,"Z-09","lime")
end
local function blocks(g)
	for i=0,2 do
		local cf=F(0,5+10*i,0)*A(0,.24*i,0)
		g:box(cf,12,10,12,({"pink","blue","orange"})[i+1],1.4)
		g:box(cf*F(0,0,6),9,7,.25,"ink")
		g:label(cf*F(0,0,6.3),8,7,({"B","L","D"})[i+1],"lemon")
	end
	g:hit(F(0,15,0),12,30,12)
end
local function clock(g)
	g:box(F(0,24,0),19,48,18,"plum",2)
	g:box(F(0,48,0),23,3,22,"ink",2)
	g:disc(F(0,57,0),15,16,"grape",6,1)
	g:disc(F(0,66,0),1.1,5,"gold",8)
	g:ball(F(0,69,0),2,2,2,"!rose")
	for _,a in {0,pi/2,pi,-pi/2} do
		local cf=A(0,a,0)*F(0,36,10)
		g:disc(cf*A(pi/2,0,0),8.8,1.6,"gold",20)
		g:disc(cf*F(0,0,1)*A(pi/2,0,0),7.6,1,"!rose",20)
		for j=0,11 do g:box(cf*A(0,0,j*pi/6)*F(0,6.5,1.6),.55,1.5,.5,"ink") end
		g:beam(cf*V(0,0,2),cf*V(-3,4,2),.88,"ink")
		g:beam(cf*V(0,0,2),cf*V(3,1,2),.88,"ink")
		for j=0,2 do
			g:box(cf*F(0,-14-j*7,0),13,4,1,"glass")
			g:box(cf*F(0,-15-j*7,.5),13,.4,.5,"!pink")
		end
	end
	g:hit(F(0,25,0),19,50,19)
	g:label(F(0,8,11),18,5,"MURDER MYSTERY","lemon")
end
local function pavilion(g)
	for i=0,8 do
		local a=i*pi/8
		local cf=F(19*cos(a),0,19*sin(a))*A(0,-a,0)
		g:beam(cf.Position,cf*V(4,13,0),1.3,"white")
		g:beam(cf*V(4,13,0),cf*V(-3,16,0),1.15,"gold")
		g:hit(cf*F(1,4,0),2,8,2)
	end
	g:ring(F(0,16,0),13,25,1,"grape",36,0,pi)
	g:ring(F(0,15.4,0),13,14,.55,"!mint",36,0,pi)
	g:ring(F(0,16.65,0),21,25,.48,"pink",36,0,pi)
	g:ring(F(0,15.26,0),24,25,.43,"!lemon",36,0,pi)
	g:ring(F(0,.06,0),17,22,.1,"sand",36,0,pi)
end
local function islet(g)
	g:disc(F(0,-8,0),5,16,"rock",9,20)
	g:disc(F(0,-17,0),1,7,"shade",7,9)
	g:disc(F(0,0,0),20,3,"leaf",10,19)
	g:ring(F(0,-4,0)*A(.1,0,.2),21,23,1.4,"!cyan",26)
	for i=1,5 do
		local cf=A(0,i*1.27,0)*F(10,5,0)
		g:disc(cf,4,8,"moss",7,1.7)
		g:ball(cf*F(0,4.5,0),5,6,5,if i%2==1 then "leaf" else "pink")
	end
	for j=-1,1 do
		g:beam(V(j*2,1,18),V(j*2,-64,24),2.2,if j==0 then "!cyan" else "sky")
	end
end
return function(w)
	w:place("Velocity Loop",F(),circuit)
	w:place("Midnight",F(-142,0,-138)*A(0,.31,0),clock)
	for _,s in {-1,1} do
		w:place("Silo",F(136+s*13,0,-161),tank)
		w:place("Build",F(s*40,0,-181),blocks)
		w:place("Pergola",F(s*93,0,154)*A(0,s*.54,0),pavilion)
	end
	for _,p in {{-159,52},{-171,96},{-123,83},{-145,131},{-190,43},{-199,-76},{62,-169},{-68,-161},
		{169,117},{119,151},{-103,141},{46,192},{-52,185},{80,180}} do
		w:place("Bloom",F(p[1],0,p[2]),topiary)
	end
	for _,p in {{-132,47,0},{-165,68,0},{-155,82,1},{-138,91,0},{-127,67,1},{-191,65,1},
		{-181,53,0},{-201,82,0},{-209,69,1},{-203,12,0},{-169,-8,0},{-160,-17,1}} do
		w:place("Hedge",F(p[1],0,p[2])*A(0,p[3]*pi/2,0),hedge)
	end
	for j=0,12 do
		local a=j*2*pi/13
		w:place("Drifter",F(326*cos(a),38+49*sin(a*5),316*sin(a))*A(0,-a,0),islet)
	end
end
