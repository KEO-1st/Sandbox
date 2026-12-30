local F,A,V=CFrame.new,CFrame.Angles,Vector3.new
local pi,sin,cos=math.pi,math.sin,math.cos
local front=A(pi/2,0,0)
local function speaker(g,x,y,z,r)
	for i,c in {"ink","!pink","coal","ink","grape","FFCF70"} do
		g:disc(F(x,y,z+.2*i)*front,r*({1,.87,.77,.52,.38,.28})[i],.41,c,18)
	end
end
local function pulse(g)
	for i=1,4 do
		g:box(F(0,i*.57,-2*i),52-i,1.13,15,"grape",2)
		g:box(F(0,i*.57+.47,7.55-2*i),50-i,.18,.18,"!pink")
	end
	g:hit(F(0,1,-3)*A(.18,0,0),50,1.2,17)
	g:box(F(0,11,-16),51,21,21,"grape",4)
	g:hit(F(0,10,-16),51,21,21)
	for _,s in {-1,1} do
		g:box(F(s*23,14,-9),10,30,13,"ink",1.3)
		g:box(F(s*23,14,-2.4),9,28,.6,"coal")
		for _,y in {5,15,25} do speaker(g,s*23,y,-2.1,4.5) end
		local wing=F(s*28,17,-5)*A(0,0,s*.35)
		g:box(wing,15,8,3,"ink",1)
		for i=0,2 do
			g:box(wing*F(-s*i,-2.2+i*2.3,1.6),12-2*i,1.65,.65,if s>0 then "!cyan" else "!pink",.3)
		end
	end
	g:box(F(0,13,-4),39,13,6,"ink",2)
	g:box(F(0,13,-1),37,12,1,"plum",.4)
	g:label(F(0,16,-.36),16,5.1,"THE","lemon")
	g:label(F(0,10.9,-.36),34,9.3,"PULSE","white")
	g:box(F(0,6.6,-3),41,1.1,8,"pink",1.8)
	for i=-8,8 do
		g:disc(F(i*2.28,6,0),.54,.2,"!lemon",8)
		local h=2+4*math.abs(sin(i*1.73))
		g:box(F(i*2.1,21+h/2,-9),1.58,h,2,({"!pink","!cyan","!violet"})[i%3+1])
	end
	for i=-2,2 do
		g:box(F(i*7,3.9,-5),6.7,4.4,.5,"glass")
		g:box(F(i*7,4.1,-4.69),.27,4.5,.4,"!cyan")
	end
	for i=-9,9 do
		for _,y in {7.2,19.3} do
			g:disc(F(i*1.95,y,-.16)*front,.185,.32,"!lemon",8)
		end
	end
	for _,s in {-1,1} do
		for i=0,5 do
			g:beam(V(s*18.1,4+i*4,.2),V(s*19.5,6+i*4,.2),.21,"gold")
			g:beam(V(s*19.5,6+i*4,.2),V(s*18.1,8+i*4,.2),.21,"gold")
		end
	end
	g:light(F(-12,11,3),"pink",24,.67)
	g:light(F(12,11,3),"cyan",24,.67)
end
local function emblem(g)
	for i,c in {"pink","violet","cyan","lime","grape","sea"} do
		local a=i*pi/3
		local f=F(-10*sin(a),10*cos(a),0)*A(.22,.32,a-.31)
		g:box(f,9.1,9.5,8,c,1.05)
		g:box(f*F(0,4.68,0),8.4,.24,6.8,"!"..c,.7)
	end
	for i=0,7 do g:ring(F(0,0,-5)*front,17,18.2,1.1,"!lemon",7,i*pi/4,i*pi/4+.62) end
	for i=1,4 do
		local cf=A(0,0,i*pi/2)
		g:face("!white",V(0,0,3),cf*V(4.5,0,3),cf*V(1.35,1.35,3),cf*V(0,4.5,3))
	end
end
local function hotel(g)
	for j=-1,1 do
		local h=if j==0 then 46 else 35
		local m=F(j*13,0,0)*A(0,0,-j*.046)
		g:box(m*F(0,h/2,0),14,h,24,"plum",1.5)
		g:box(m*F(0,h,0),17,2,27,"pink",1.1)
		g:box(m*F(0,h+3,0),13,5,20,"grape",2)
		for k=1,2 do
			local y=8+k*10
			for _,s in {-1,1} do
				local cf=m*F(3.2*s,y,12.1)
				g:box(cf,4.9,7,.5,"ink")
				g:box(cf*F(0,.1,.31),3.8,5.9,.2,"FFCF70")
				g:box(cf*F(0,.1,.5),.36,6,.2,"plum")
				g:box(cf*F(0,.6,.51),4,.4,.2,"plum")
			end
			g:box(m*F(0,y-4,13),15,.92,5,"coal",.5)
			g:box(m*F(0,y-1.25,15.2),15,.32,.3,"!rose")
			for a=-6,6,2 do g:box(m*F(a,y-2.6,15.2),.26,2.9,.37,"ink") end
		end
		for i=-3,3 do
			g:box(m*F(i*2,11,14)*A(.34,0,0),2.04,1,6,if i%2==0 then "pink" else "rose")
		end
	end
	g:hit(F(0,22,0),41,44,24)
	g:box(F(0,5,12.2),15,10,.7,"ink")
	for _,x in {-3,3} do g:box(F(x,4.4,12.7),5.6,8.8,.5,"glass") end
	g:label(F(0,8,15.6),19,4,"NIGHTSHIFT","lemon")
	g:label(F(0,3.7,15.6),15,3,"MURDER MYSTERY","white")
	g:box(F(0,37,12.3),14,7,2,"ink",.8)
	g:label(F(0,37,13.5),13,6,"HOTEL","pink")
	local key=F(-4,56,6)*A(0,0,-.34)
	g:ring(key*front,4.8,7.4,3,"gold",26)
	g:ring(key*F(0,0,1.6)*front,5,5.5,.4,"!lemon",24)
	g:box(key*F(16,0,0),21,3,3,"gold",1)
	for _,x in {21,25} do g:box(key*F(x,-3,0),2.7,5,3,"gold") end
	g:light(F(0,12,18),"pink",29,2)
end
local function trainer(g)
	-- Side contour lofted across the toe, instep, collar and heel.
	local profile={{-20,2,2},{-18,5,5},{-13,6,6},{-5,7,5.8},{1,12,5.6},{4,16,5.3},{11,16,5},{14,12,4.8},{15,3,4}}
	for i=1,#profile-1 do
		local function section(row)
			local x,h,d=table.unpack(row)
			return {V(x,2,-d),V(x,2,d),V(x,2+h*.74,d),V(x,h+2,d*.62),V(x,h+2,-d*.62),V(x,2+h*.74,-d)}
		end
		g:loft(if i<=2 then "gold" else "orange",section(profile[i]),section(profile[i+1]),i>1 and i<#profile-1)
	end
	g:box(F(-2,1,0),36,3,13,"white",3.4)
	g:box(F(-2,-.4,0),35,1.15,12.8,"ink",3)
	g:box(F(7,17.9,0),13,2.2,11,"orange",2)
	for i=0,3 do
		g:box(F(-10+i*2.8,8.8+i*1.37,0)*A(0,0,.33),1.2,1,12.4,"white",.5)
	end
	for j=0,2 do
		local cf=F(18,18-j*3,0)*A(0,0,.6-j*.14)
		g:box(cf,21-3*j,3,3.3,"white",1.4)
		g:ball(cf*F(9-j*1.5,0,0),2,1.5,1.6,"white")
	end
	for _,s in {-1,1} do
		local z=6.6*s
		g:beam(V(4,13,z),V(-2,7,z),1.95,"lemon")
		g:beam(V(-2,7,z),V(5,9,z),1.95,"lemon")
		g:beam(V(5,9,z),V(0,4,z),1.95,"lemon")
	end
end
local function rush(g)
	g:box(F(0,14,0),32,28,25,"blue",3)
	g:hit(F(0,14,0),32,28,25)
	for i=0,4 do
		g:box(F(0,14,13)*A(0,0,-.53)*F((i-2)*6,0,0),3.7,29,2,if i%2==0 then "sky" else "grape",.8)
	end
	g:box(F(-3,29,0),42,2,31,"ink",3)
	g:box(F(-3,30,0),42.4,.8,31.5,"!cyan",3)
	for i=-1,1 do
		for _,s in {-1,1} do
			g:box(F(i*8+s*1.7,20,15)*A(0,0,s*.7),2.4,6,1,"!lemon")
		end
	end
	g:box(F(0,6,15),29,12,3,"ink",1)
	g:label(F(0,8,16.7),28,7,"SKY RUSH","lemon")
	g:label(F(0,3,16.7),20,4,"PARKOUR","cyan")
	g:light(F(0,9,19),"sky",24,2)
end
local function toys(g)
	g:box(F(0,9,0),48,18,28,"violet",4)
	g:hit(F(0,9,0),48,18,28)
	g:box(F(0,18,0),49,3,29,"gold",4)
	local lid=F(0,19,-13)*A(-1.13,0,0)*F(0,0,13)
	g:box(lid,48,5,29,"gold",4)
	g:box(lid*F(0,-2.6,0),43,2,24,"plum",3)
	for _,x in {-16,16} do g:box(F(x,9,14),4,18,1.6,"gold") end
	for j=1,2 do
		local m=F((j-1.5)*17,23+j*3,4)*A(0,0,if j==1 then .31 else -.18)
		local c=if j==1 then "rose" else "cyan"
		for _,s in {-1,1} do
			g:ball(m*F(s*4,8,0),2.5,if j==1 then 6.6 else 2.7,2,c)
			g:ball(m*F(s*4,8,1),1.5,if j==1 then 5.5 else 2,1,"white")
		end
		g:ball(m,8.4,7.3,7,c,14)
		for _,s in {-1,1} do
			g:ball(m*F(s*3,1,6.4),.86,1.55,.66,"ink")
			g:ball(m*F(s*4.5,-.85,5.65),1.23,.7,.57,"pink")
			g:ball(m*F(s*4.6,-6.2,8.5),2.1,2.1,2.2,c)
		end
		g:ball(m*F(0,-.4,6.95),.84,.58,.52,"ink")
	end
	g:box(F(0,8.5,15),30,13,2,"plum",1)
	g:label(F(0,11,16.1),29,7,"HIDEAWAY","lime")
	g:label(F(0,5,16.1),25,4.2,"HIDE & SEEK","white")
end
local function reactor(g)
	g:disc(F(0,7,0),20,14,"ink",14)
	g:hit(F(0,22,0),32,44,32)
	g:disc(F(0,30,0),14,32,"leaf",18)
	for _,y in {14,17,44,47} do g:disc(F(0,y,0),17,2.8,if y%2==0 then "steel" else "ink",18) end
	for j=1,12 do
		local cf=A(0,j*pi/6,0)*F(0,29,14)
		g:box(cf,1.5,29,1,"!lime")
		g:box(cf*F(0,-13,3)*A(0,0,.54),3.4,3.8,1,"lemon")
	end
	for _,x in {-19,19} do
		g:box(F(x,20,-4),5,40,8,"coal",2)
		g:beam(V(x,38,-4),V(0,52,-4),4,"orange")
		g:disc(F(x,40,-4),3,3,"!lime",10)
	end
	g:box(F(0,31,14.5),16,13,3,"lime",1)
	for _,s in {-1,1} do g:box(F(s*4,32,16.2)*A(0,0,s*.22),5,3,1,"ink") end
	g:box(F(0,27,16.2),9,2,1,"ink")
	g:label(F(0,10,20.5),36,8,"OVERDRIVE","lime")
	g:label(F(0,4,20.5),32,4.8,"ZOMBIE SURVIVAL","white")
	g:light(F(0,25,20),"lime",38,2.3)
end
local function yard(g)
	g:box(F(0,10,0),59,20,25,"blue",3)
	g:box(F(0,18.3,0),64,4,29,"orange",1)
	g:hit(F(0,10,0),59,20,25)
	g:box(F(0,7,13),31,14,2,"ink")
	g:label(F(0,17,15),55,8,"CREATOR YARD","lemon")
	g:label(F(0,7,15),26,5,"MAP CREATOR","white")
	for _,s in {-1,1} do
		g:box(F(16+s*4,44,0),2,50,6,"gold")
		g:box(F(-1,65+s*3,0),74,1.8,6,"gold")
		for j=0,5 do
			g:beam(V(16+s*4,20+j*8,3),V(16-s*4,28+j*8,3),.9,"orange")
		end
	end
	for j=0,8 do
		g:beam(V(-37+j*8,62,3),V(-29+j*8,68,3),1,"orange")
	end
	g:box(F(29,60,0),12,10,9,"coal",1)
	g:box(F(9,58,4),11,9,10,"orange",1)
	g:box(F(9,59,9),9,5,1,"glass")
	for _,s in {-1,1} do g:box(F(-25+4*s,52,0),.6,21,.6,"ink") end
	g:box(F(-25,37,0)*A(.1,.35,.08),15,13,14,"pink",2)
	g:label(F(-23,37,7.8),9,10,"+","lemon")
end
return function(world)
	world:place("The Pulse",F(0,0,-26),pulse)
	world:place("Burst",F(0,59,-35),emblem)
	world:place("Nightshift",F(-70,0,-30)*A(0,.72,0),hotel)
	world:place("Sky Rush",F(70,0,-30)*A(0,-.72,0),rush)
	world:place("Winged high-top",F(57,34,-20)*A(0,-.84,.14),trainer)
	world:place("Hideaway",F(-187,0,29)*A(0,1.65,0),toys)
	world:place("Overdrive",F(136,0,-139)*A(0,-.45,0),reactor)
	world:place("Creator Yard",F(0,0,-186),yard)
end
