-- Shared deterministic placements. Client generates mesh instances, server only collision.
local Geometry=require(script.Parent.Geometry)
local A=require(script.Parent.Activities)
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local Arena={}
local Motion=require(script.Parent.RouteMotion)
local Venues=require(script.Parent.Venues)
local B=require(script.Parent.Blueprint)
local function pad(g,c,size,label)
	g:hit(F(0,-1,0),size,2,size)
	g:box(F(0,-1.7,0),size,3,size,"ink",.82)
	g:box(F(0,-.23,0),size,.46,size,c,.65)
	g:box(F(0,-.84,0),size+.08,.28,size+.08,"!"..c,.7)
	g:box(F(0,-3.2,0),size*.8,.8,size*.8,"slate",1)
	g:disc(F(0,-4.5,0),size*.32,2,"coal",12,size*.44)
	g:disc(F(0,-5.6,0),size*.26,.36,"!cyan",12)
	for _,s in {-1,1} do
		g:box(F(s*(size/2-.64),.04,0),.26,.06,size-2,"ink")
	end
	if label=="FINISH" then
		for _,s in {-1,1} do
			g:box(F(s*5,4,-3),.74,9,1,"ink",.25)
			g:box(F(s*5,4,-2.4),.29,8,.3,"!gold")
		end
		g:box(F(0,9,-3),12,3.7,1,"grape",.5)
		g:label(F(0,9,-2.42),11,3.1,label,"white")
	end
end
function Arena.prop(g,i)
	if i==4 then
		g:disc(F(0,-1.8,0),1.52,2.4,"grape",10)
		g:disc(F(0,-.4,0),1.97,.45,"gold",12)
		g:ball(F(0,.7,0),1.86,1.86,1.86,"pink",9)
		g:ring(F(0,.66,0),1.8,2.05,.19,"!cyan",12)
	elseif i==1 then
		g:disc(F(0,-1.9,0),1.37,2.2,"sand",12,1.66)
		g:disc(F(0,-.8,0),1.83,.53,"white",12)
		for j=1,6 do
			local f=R(0,j*pi/3,0)*F(.77,.19,0)*R(0,0,-.57)
			g:ball(f,.78,1.64,.76,if j%2==0 then "lime" else "leaf",7)
		end
		g:ball(F(0,1.5,0),1.16,1.19,1.16,"pink")
	elseif i==2 then
		g:box(F(0,-.99,0),3.9,4,3.9,"orange",.36)
		for _,s in {-1,1} do
			g:box(F(0,-1+s*1.7,0),4,.5,4,"gold",.42)
			g:box(F(0,-.91,s*2)*R(0,0,.78),1.66,1.66,.2,"ink")
			g:box(F(0,-.91,s*2.15)*R(0,0,.78),.94,.94,.17,"lemon")
		end
	else
		g:disc(F(0,-.79,0),1.25,4.4,"sea",12,1.8)
		g:disc(F(0,1.47,0),2,.47,"white",12)
		g:ball(F(0,1.7,0),1.6,1.2,1.6,"rose",10)
		g:beam(V(0,1,0),V(.92,3.5,0),.33,"lemon")
		g:disc(F(0,-.78,0),1.62,.65,"white",12)
	end
end
function Arena.layout(index)
	local out={}
	for i=1,8 do
		local f=R(0,i*pi/4+index*.34,0)
		table.insert(out,f*F(0,0,if i%2==0 then 17 else 30)*R(0,if index==2 then .85 else .1,0))
	end
	return out
end
function Arena.build(spec,draw)
	local root=Instance.new("Model")
	root.Name="Circuit"
	local world=Geometry.new(root,draw,not draw)
	local base=F(spec.origin)
	if spec.preview then world:preview() end
	local c=if spec.map==2 then "orange" else "sky"
	Venues.decorate(world,base,spec)
	if spec.objects then B.scene(world,spec) return root end
	if spec.steps then
		local path=A.route(spec.steps)
		for i,p in path do
			local function place(name,frame,fn)
				local obj=world:place(name,frame,fn)
				if obj and Motion.moves(i,spec.map,#path) then obj:SetAttribute("MovingIndex",i) end
			end
			local label=if i==1 then "START" elseif i==#path then "FINISH" elseif i%4==1 then "SAVE" else nil
			local color=if label then "gold" elseif i%2==1 then c else "violet"
			place(label or color,base*F(p),function(g) pad(g,color,if label then 10 else 8,label) end)
			if spec.map==3 and i%3==0 and i%4~=1 then
				place("Danger",base*F(p),function(g)
					g:ring(F(0,.13,0),2.96,3.41,.05,"!red",16)
					g:label(F(0,-1.45,4.08),6,1.2,"PULSE","white")
				end)
			end
			if draw and path[i+1] then
				local v=path[i+1]-p
				local f=base*F(p)*R(0,math.atan2(-v.X,-v.Z),0)
				place("Chevron",f,function(g)
					for _,s in {-1,1} do
						g:box(F(s*.94,.04,0)*R(0,s*.6,0),.52,.06,3.4,"white")
					end
				end)
			end
			if draw and i>1 and i%4==1 then
				world:place("Gate",base*F(p),function(g)
					local f=F(0,4,0)*R(-pi/2,0,0)
					g:ring(f,11,12.2,2,"ink",18,0,pi)
					g:ring(f,10.4,11,.86,"!"..c,18,0,pi)
					for _,s in {-1,1} do
						g:disc(F(11.4*s,0,0),2,8,"grape",10,1.2)
						g:label(F(11.4*s,5,1.8),9,3,"SAVE","lemon")
						g:disc(F(11.4*s,-4,0),1.82,.72,"!gold",10)
					end
				end)
			end
		end
	else
		world:place("Bowl",base,function(g)
			g:box(F(0,-2,0),100,4,100,"slate",4)
			g:hit(F(0,-2,0),100,4,100)
			for i=1,4 do
				local f=R(0,i*pi/2,0)
				g:hit(f*F(0,5,49),100,10,2)
				g:box(f*F(0,4,49),100,8,2,"plum",.7)
				for _,s in {-1,1} do
					local section=f*F(s*28,0,47)
					for n=1,3 do
						g:box(section*F(0,1.9*n,0),31,.42,.69,if n==2 then "!lemon" else c)
					end
					g:box(section*F(0,9,2),34,1.25,6,"ink",.6)
					for n=-3,3 do
						g:box(section*F(n*4,11,2),3.8,3,4,if n%2==0 then c else "white",.45)
					end
				end
				g:box(f*F(0,8,49),100,.48,2,"!"..c)
				for j=-3,3 do
					local m=f*F(j*14,4,49)
					g:box(m,1,11,3,c,.4)
					g:box(m*F(0,0,-1.6),.5,7,.27,"!gold")
					g:box(m*F(0,2,9),12,24+8*math.cos(j*8),12,"glass",1.5)
				end
				g:box(f*F(0,5,47.7),24,5.5,.65,"ink",.3)
				g:label(f*F(0,5,47.2)*R(0,pi,0),23,5,A[spec.mode].title,"white")
			end
			for _,r in {10,28,43} do g:ring(F(0,.03,0),r,r+.49,.05,c,48) end
			for i=1,32 do
				local f=R(0,i*pi/16,0)
				g:box(f*F(0,.055,41),2,.045,1.25,"lemon")
				g:box(f*F(0,.055,26),.42,.045,2.6,"white")
			end
		end)
		if spec.mode=="zombie_survival" then
			world:place("Reactor",base,function(g)
				local inner,outer=if spec.map==1 then .2 else 24.3,if spec.map==1 then 10 else 31.7
				for i=1,5 do
					local radius=inner+(outer-inner-.24)*(i-1)/4
					g:ring(F(0,.1,0),radius,radius+.24,.055,"!sky",48)
				end
			end)
			for _,s in {-1,1} do
				world:place("Medic",base*F(s*34,0,if spec.map==1 then 9 else -21),function(g)
					g:disc(F(0,.16,0),4,.32,"teal",14)
					for j=0,1 do g:box(R(0,j*pi/2,0)*F(0,.41,0),5,.14,1.2,"!mint") end
				end)
				world:place("Dynamo",base*F(22*s,0,24*s),function(g)
					g:disc(F(0,1,0),4,2,"ink",10)
					g:disc(F(0,4,0),2.8,5,"glass",10)
					for i=1,4 do g:ring(F(0,i*1.5,0),2.8,3.3,.38,"!"..c,12) end
					g:ball(F(0,7,0),2.8,2.8,2.8,"!gold")
					g:hit(F(0,4,0),6,8,6)
				end)
			end
		else
			for j,cf in Arena.layout(spec.map) do
				world:place("Booth",base*cf,function(g)
					Venues.booth(g,spec)
					g:hit(F(0,5,0),13,10,4)
					g:box(F(0,5,0),13,10,4,"plum",.7)
					g:box(F(0,10,0),14,.79,5,c,.85)
					for _,s in {-1,1} do
						g:box(F(s*5,5,0),.5,9,4.3,"!rose")
						g:box(F(0,5,s*2.1),8,6,.3,"glass")
					end
				end)
				for k=1,3 do
					if spec.mode=="murder_mystery" and k~=2 then continue end
					local prop=if spec.map==2 and k==1 then 4 else k
					world:place("Prop"..prop,base*cf*F(k*6-12,3,6),function(g) Arena.prop(g,prop) end)
				end
			end
		end
	end
	return root
end
return Arena
