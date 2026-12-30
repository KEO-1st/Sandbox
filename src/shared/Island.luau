-- South is +Z. The promenade, radial avenues and raised U share one continuous deck.
local V,F,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos=math.pi,math.sin,math.cos
local function edge(a)
	local r=1+.061*cos(7*a)+.038*sin(11*a)
	return V(248*r*cos(a),0,224*r*sin(a))
end
local function road(g,p,q,w,paint)
	local v=q-p
	local cf=CFrame.lookAt((p+q)/2,q)
	g:box(cf,w,.12,v.Magnitude,"slate")
	g:box(cf*F(0,.08,0),w-2,.07,v.Magnitude,"road")
	for _,i in {-1,1} do
		g:box(cf*F(i*(w/2-1),.13,0),.35,.045,v.Magnitude,paint)
		for j=2,v.Magnitude-2,8 do
			g:box(cf*F(i*(w/2-2.2),.14,j-v.Magnitude/2),.3,.05,3,"steel")
		end
	end
end
local function bridge(g,p,q)
	local cf=CFrame.lookAt((p+q)*.5,q)
	local length=(p-q).Magnitude
	g:box(cf*F(0,-1.1,0),17,2,length,"ink",.45)
	g:box(cf*F(0,-.2,0),16.8,.4,length,"blue")
	g:hit(cf*F(0,-1,0),16.8,2,length+.25)
	for _,s in {-1,1} do
		g:box(cf*F(s*8.5,-.61,0),.28,.61,length,"!cyan")
		g:box(cf*F(s*8,2.9,0),.44,.5,length,"!mint")
		g:box(cf*F(s*8,1.22,0),.24,.32,length,"sky")
		g:hit(cf*F(s*8,1.45,0),.55,3,length)
		for i=0,length,8 do
			g:box(cf*F(s*8,1.4,i-length/2),.55,3,.6,"ink")
		end
	end
	for i=4,length-3,10 do
		for _,s in {-1,1} do
			g:box(cf*F(s*1.47,.045,i-length/2)*A(0,-s*.52,0),3.9,.08,.75,"lemon")
		end
	end
end
return function(world)
	world:place("Skyburst Crust",F(),function(g)
		for j=1,64 do
			local a=(j-1)*pi/32
			local p,q=edge(a),edge(a+pi/32)
			local center=(p+q)/2
			local len=(p-q).Magnitude
			local cf=CFrame.lookAt(center,q)
			local function cliff(u,f,h)
				return edge(u)*f-V(0,h+6*cos(9*u),0)
			end
			local lo,hi=cliff(a,.88,39),cliff(a+pi/32,.88,39)
			g:face("4D4D80",V(0,0,0),q,p)
			g:face("rock",p,q,hi,lo)
			g:face(if j%2==0 then "plum" else "shade",lo,hi,V(0,-93,0))
			local base=V(center.X,0,center.Z)
			local inward=CFrame.lookAt(base/2,base)
			g:hit(inward*F(0,-1.6,0),30,3.2,base.Magnitude+1)
			g:hit(cf*F(0,-2,0),14,4,len+2)
			g:box(cf*F(0,-4,0),5,8,len+1,"ink")
			g:box(cf*F(0,-2,0),5.2,1.7,len+1,({"pink","orange","grape","blue"})[j%4+1])
			g:box(cf*F(0,-5.6,0),5.6,.85,len,"!cyan")
			g:box(cf*F(0,2.5,0),.6,.5,len+.4,"steel")
			g:box(cf*F(0,1.3,0),.5,2.6,.5,"ink")
			g:hit(cf*F(0,2,0),1.5,5,len+3)
			if j%6==0 then
				g:disc(cf*F(0,-18,0),7,24,"coal",10,9)
				g:disc(cf*F(0,-25,0),7.9,3,"gold",10)
				g:disc(cf*F(0,-31,0),5.7,3,"!cyan",10)
				for k=1,5 do
					local function wire(t) return center:Lerp(edge(a+.265),t)-V(0,22-18*t+28*sin(pi*t),0) end
					g:beam(wire((k-1)/5),wire(k/5),2,"pink")
				end
			end
			if j%8==3 then
				for k=-3,3 do
					local z=k*2.35
					local bottom=cf*V(0,0,z)+center.Unit*11-V(0,212+10*sin(k),0)
					local lip=cf*V(0,.42,z)
					if k==0 then
						local spring=F(lip-center.Unit*13)
						g:disc(spring,12,.45,"sea",18)
						g:ring(spring,11.5,12,.66,"!cyan",18)
					end
					local turn=lip+center.Unit*8-V(0,6,0)
					g:beam(lip-center.Unit*16,lip,2.65,"sea",.7)
					g:beam(lip,turn,2.65,"sky",2.3)
					g:beam(turn,bottom,2.49,if k%3==0 then "!cyan" else "sea",2.3)
				end
			end
		end
	end)
	world:place("Avenues",F(),function(g)
		road(g,V(-212,.02,16),V(212,.02,16),28,"pink")
		road(g,V(0,.035,0),V(0,.035,191),32,"cyan")
		road(g,V(-174,.01,112),V(174,.01,112),22,"gold")
		road(g,V(-165,.02,-99),V(165,.02,-99),28,"mint")
		for _,s in {-1,1} do
			road(g,V(s*43,.04,12),V(s*48,.04,-152),24,"violet")
			road(g,V(s*48,.02,-152),V(0,.02,-152),20,"cyan")
			road(g,V(s*145,.04,-115),V(s*145,.04,111),22,"orange")
		end
		g:disc(F(0,.15,0),54,.18,"coal",56)
		for j=1,32 do
			local a=j*pi/16
			g:ring(F(0,.264,0),42,51,.04,if j%2==0 then "slate" else "road",3,a,a+.187)
		end
		g:ring(F(0,.29,0),22,24,.05,"pink",48)
		g:ring(F(0,.29,0),19,22,.05,"ink",48)
		for j,c in {"!pink","!cyan","!lemon","!violet"} do
			g:ring(F(0,.3,0),15,19,.04,c,12,(j-1)*pi/2,j*pi/2-.04)
		end
		for i=1,10 do
			local function v(n)
				local a=n*pi/5
				return V(sin(a),0,-cos(a))*(if n%2==0 then 14 else 6.8)+V(0,.32,0)
			end
			g:face("white",V(0,.32,0),v(i),v(i-1))
		end
		g:hit(F(0,-.25,0),72,1,72)
	end)
	for _,s in {-1,1} do
		world:place("Skywalk",F(s*106,0,0),function(g)
			bridge(g,V(0,.1,113),V(0,19,49))
			bridge(g,V(0,19,49),V(0,19,-70))
			bridge(g,V(0,19,-86),V(0,.1,-149))
			for _,z in {-78,-37,4,45} do
				g:disc(F(0,8,z),2.8,17,"coal",8,2)
				g:disc(F(0,14,z),3,1.2,"!pink",8)
				g:disc(F(0,16,z),3,2,"gold",8,7)
				g:hit(F(0,8,z),5,17,5)
			end
		end)
	end
	world:place("Lookout",F(0,19,-78),function(g)
		bridge(g,V(-98,0,0),V(98,0,0))
		for _,x in {-106,106} do
			g:box(F(x,-1,0),17,2,16,"blue")
			g:hit(F(x,-1,0),17,2,16)
		end
		for x=-72,72,36 do
			g:box(F(x,-10,0),3.1,18,4,"slate",.8)
			g:hit(F(x,-10,0),3.1,18,4)
		end
	end)
end
