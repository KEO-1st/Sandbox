-- Instance the lobby's resident art around the circuits without allocating new meshes.
local F,R= CFrame.new,CFrame.Angles
local A=require(game.ReplicatedStorage.Shared.Activities)
local pi=math.pi
return function(scene,spec)
	local art=workspace.SkyburstArt
	local base=F(spec.origin)
	local function place(name,f,scale)
		local obj=art[name]:Clone()
		if scale then obj:ScaleTo(scale) end
		obj:PivotTo(base*f)
		obj.Parent=scene
	end
	place("Cloudbank",F(0,123,-90))
	if spec.objects or spec.mode=="zombie_survival" then
		for i=1,22 do
			place("Crown",R(0,i*pi/11,0)*F(0,-86+math.cos(i*4)*23,-312),1.65)
		end
		for i=1,4 do place("Cloudbank",R(0,i*pi/2,0)*F(0,98,-285)) end
		return
	end
	if spec.steps then
		local path=A.route(spec.steps)
		local sign=if spec.map==1 then "Tempo FM" else "Winged high-top"
		for i=1,#path,3 do
			local v=path[i]
			local s=if i%2==0 then 1 else -1
			place("Crown",F(v.X+s*69,-83-i%5*6,v.Z-31),1.2)
			place("Crown",F(v.X-s*97,-104+i%4*10,v.Z-8),1.1)
			place(sign,F(v.X+s*34,v.Y+3,v.Z-16)*R(0,-s*.89,0),if spec.map==1 then .88 else .53)
			for _,d in {-1,1} do
				local f=F(v.X+d*24,v.Y-7,v.Z-4)
				place("Hibiscus",f,.68)
				place("Palm",f,.66)
				place("Green",f*F(0,-2,0),.36)
			end
		end
		local finish=path[#path]
		place("Burst",F(finish)*F(0,16,-23),.85)
	else
		for j=1,12 do
			local f=R(0,j*pi/6,0)
			place("Crown",f*F(0,-72+17*math.sin(j*7),-98),1.21)
			place("Palm",f*F(0,7,-62),.85)
			if j%3==0 then
				place("Tempo FM",f*F(24,16,-52),.8)
				place("Burst",f*F(0,19,-59),.52)
			end
		end
	end
end
