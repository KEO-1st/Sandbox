-- Repeated shop shells, hand-placed districts and storefront graphics.
local F,A,V=CFrame.new,CFrame.Angles,Vector3.new
local pi=math.pi
local brands={
	{"POP!","pink","lemon","grape","BUBBLE BAR"},
	{"KICKS","orange","cyan","blue","FRESH DROPS"},
	{"COSMO","violet","mint","plum","SKINS"},
	{"SWAP","cyan","pink","glass","TRADING"},
	{"BENTO","red","lemon","orange","SNACKS"},
	{"ZIP","lime","sky","teal","GEAR"},
	{"NOIR","grape","rose","plum","CASE FILES"},
	{"VOLT","gold","lime","coal","POWER UP"},
}
local function store(g,index)
	local title,c,trim,wall,small=table.unpack(brands[index])
	local h=18+(index%4)*4.1
	g:box(F(0,h/2,0),26,h,23,wall,2.4)
	g:hit(F(0,h/2,0),26,h,23)
	g:box(F(0,h,0),28,2,25,"ink",3)
	g:box(F(0,h+1,0),27.5,.7,24.5,"!"..c,3)
	g:box(F(0,4.65,11.45),23,9.4,.6,"ink")
	for _,s in {-1,1} do
		g:box(F(7.2*s,5,11.85),7.1,6,.35,"glass")
		g:box(F(7.2*s,2,12.35),7.9,.65,1.3,c)
		g:box(F(7.2*s,5,12.2)*A(0,0,-.38),.58,5.6,.15,"sky")
		g:box(F(1.45*s,4,11.91),2.67,7.6,.48,wall)
		g:box(F(.46*s,4,12.33),.18,2,.22,"!gold")
		g:box(F(11.48*s,5.4,11.43),.46,10,.65,"!"..trim)
		g:box(F(s*13,6,0),.6,9,12,"ink")
		local cf=F(s*13.4,6,0)*A(0,s*pi/2,0)
		g:label(cf,10,6,small,trim)
		for j=1,3 do
			g:box(F(s*13.12,h-4,j*5-10),.4,4.1,3,"glass")
			g:box(F(s*13.34,h-5.85,j*5-10),.15,.36,3,"!"..c)
		end
	end
	for k=-4,4 do
		local paint=if k%2==0 then c else "white"
		g:box(F(2.8*k,10,13.6)*A(.32,0,0),2.81,.65,5.7,paint)
		g:box(F(2.8*k,8.8,16.22),2.81,1,.58,paint,.16)
	end
	local marquee=F(0,15.2,12)*A(0,0,if index%2==0 then -.055 else .055)
	g:box(marquee,22,7,2,"ink",.9)
	g:box(marquee*F(0,0,1),21,6,.45,c)
	g:label(marquee*F(0,0,1.28),20,6.4,title,"white")
	g:label(F(0,6.5,12.57),8,2.6,small,"lemon")
	if h>21 then
		for j=-2,2 do
			g:box(F(4.6*j,h-4,11.6),3.4,4,.52,"ink")
			g:box(F(4.6*j,h-4,11.9),2.6,3,.2,if j%2==0 then "!gold" else "glass")
		end
	end
	local icon=F(0,h+5.6,3)*A(0,.1,.16)
	g:box(icon,12,9,5,c,1.8)
	for _,s in {-1,1} do
		g:box(icon*F(s*2.3,.7,2.61),1.15,2.4,.3,"ink")
		g:box(icon*F(s*4.7,-.7,2.65),1.5,.85,.4,"!"..trim)
		g:box(icon*F(s*4,4.2,0)*A(0,0,-s*.45),2.5,3.5,3,trim,.8)
	end
	g:box(icon*F(0,-1.5,2.7),3,.6,.4,"ink")
	g:box(F(-7,h+2.7,-5),6,4,6,"slate",.65)
	g:disc(F(-7,h+5,-5),2.35,1,"coal",9)
end
local function arch(g,name,c)
	for _,s in {-1,1} do
		g:box(F(s*15,8,0),3.8,16,5,"ink",.8)
		g:box(F(s*15,9,2.54),1.1,13,.3,"!"..c)
		g:box(F(s*15,2,0),5.5,4,6.5,c,1)
		g:beam(V(s*15,15,0),V(s*9,20,0),3,c)
	end
	g:box(F(0,19,0),32,6,4,"ink",1.5)
	g:box(F(0,19,2),31,5,.6,c)
	g:label(F(0,19,2.4),30,5.7,name,"white")
	g:label(F(0,19,-2.2)*A(0,pi,0),30,5.7,name,c)
end
local function poster(g,brand)
	local name,c,accent=table.unpack(brands[brand])
	g:box(F(0,5,0),.6,10,.6,"ink")
	local cf=F(0,8,0)*A(0,0,.095)
	g:box(cf,6.6,10.5,1,"ink",.48)
	g:box(cf*F(0,0,.51),6.1,10,.1,c)
	g:label(cf*F(0,-3.2,.68),6,2.3,name,"white")
	g:disc(cf*F(0,1,.62)*A(pi/2,0,0),2.48,.16,accent,10)
	for _,s in {-1,1} do
		g:box(cf*F(s*.91,1.47,.77)*A(0,0,s*.3),.66,1.26,.2,"ink")
	end
	g:box(cf*F(0,.1,.76),1.62,.4,.14,"ink")
end
local function flags(g)
	for _,side in {-18,21} do
		g:box(F(side,9.6,0),.26,19.2,.26,"coal")
		g:disc(F(side,19.5,0),.67,1,"!orange",6)
	end
	for j=0,12 do
		local function point(k) return V(k*3-18,19-4*math.sin(k*pi/13),0) end
		local p,q=point(j),point(j+1)
		g:beam(p,q,.14,"coal")
		g:face(({"pink","lemon","cyan","orange","lime"})[j%5+1],p,q,(p+q)/2-V(0,3,0))
	end
end
local function podium(g,c)
	g:disc(F(0,.07,0),36,.16,"slate",28)
	g:ring(F(0,.17,0),33,34,.07,c,30)
	for j=1,12 do
		g:box(A(0,j*pi/6,0)*F(0,.18,30),5,.1,1.5,c)
	end
end
return function(w)
	local function shop(i,x,z,y)
		w:place(brands[i][1],F(x,0,z)*A(0,y,0),function(g) store(g,i) end)
	end
	for _,s in {-1,1} do
		for j,z in {60,90,137} do
			shop(if s<0 then j else j+3,s*37,z,-s*pi/2)
		end
		shop(if s<0 then 2 else 4,s*69,49,-s*2.42)
		shop(if s<0 then 7 else 5,s*69,85,0)
		shop(if s<0 then 6 else 1,s*73,141,-s*.3)
		shop(if s<0 then 7 else 8,s*77,-132,-s*.25)
		shop(if s<0 then 3 else 6,s*18,-126,0)
		shop(if s<0 then 1 else 2,s*178,-32,s*-1.4)
		shop(if s<0 then 6 else 8,s*168,77,s*-1.8)
		shop(if s<0 then 7 else 8,s*177,-72,-s*1.1)
		for i,z in {36,77,124} do
			local id=if s>0 then i+3 else i
			w:place("Poster"..id,F(s*18,0,z)*A(0,-s*1,0),function(g) poster(g,id) end)
		end
		w:place("Streamers",F(s*47,0,-12)*A(0,-s*.32,0),flags)
		w:place("Streamers",F(s*45,0,24)*A(0,s*.37,0),flags)
	end
	for _,z in {73,103,134} do w:place("Streamers",F(0,0,z),flags) end
	for _,a in {{"MARKET STREET","pink",0,49,pi},{"TIDE GARDENS","cyan",0,152,pi},
		{"HIDEAWAY","lime",-133,16,pi/2},{"SKY RUSH","gold",134,16,-pi/2},
		{"OVERDRIVE","lime",139,-91,0},{"NIGHTSHIFT","pink",-140,-91,0},
		{"CREATOR YARD","orange",0,-93,0}} do
		w:place(a[1],F(a[3],0,a[4])*A(0,a[5],0),function(g) arch(g,a[1],a[2]) end)
	end
	for _,a in {{"lime",-169,30},{"orange",166,35},{"cyan",0,181},{"pink",-140,-125},
		{"lime",135,-120},{"gold",0,-159},{"pink",0,103}} do
		w:place("Pad"..a[1],F(a[2],0,a[3]),function(g) podium(g,a[1]) end)
	end
end
