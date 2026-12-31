-- Geometry lives on clients. The same placements generate only collision proxies on servers.
local Asset=game:GetService("AssetService")
local Finish=require(script.Parent.Finish)
local palette=require(script.Parent.Palette)
local V,F,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,cos,sin=math.pi,math.cos,math.sin
local G={}
G.__index=G
local function color(s)
	return Color3.fromHex(palette[s] or s)
end
local function model(name)
	local m=Instance.new("Model")
	m.Name=name
	m.WorldPivot=CFrame.identity
	return m
end
function G.new(parent,draw,physics)
	return setmetatable({root=parent,draw=draw,physics=physics,templates={},unique=0,total=0},G)
end
-- Small viewport dioramas share the placements and palette without allocating EditableMeshes.
function G:preview()
	self.draw=true
	self.physics=false
	self.face=function() end
	self.light=function() end
	self.label=function() end
	local function solid(g,cf,w,h,d,c,kind)
		if math.max(w,h,d)<1.25 or g.count>360 then return end
		local p=Instance.new("Part")
		p.Shape=kind or Enum.PartType.Block
		p.Color=color(c:gsub("^!",""))
		p.Anchored=true
		p.Size=V(w,h,d)
		p.CFrame=cf
		p.Parent=g.group
		g.count+=1
	end
	self.box=function(g,cf,w,h,d,c) solid(g,cf,w,h,d,c) end
	self.disc=function(g,cf,r,h,c) solid(g,cf*A(0,0,pi/2),h,2*r,2*r,c,Enum.PartType.Cylinder) end
	self.ball=function(g,cf,x,y,z,c) solid(g,cf,x*2,y*2,z*2,c,Enum.PartType.Ball) end
end
function G:place(name,cf,make)
	local template=self.templates[name]
	if not template then
		self.group=model(name)
		self.batches={}
		self.count=0
		make(self)
		for _,batch in self.batches do self:finish(batch) end
		self.group.WorldPivot=CFrame.identity
		template={model=self.group,count=self.count}
		self.templates[name]=template
		self.unique+=self.count
	end
	self.total+=template.count
	if #template.model:GetChildren()==0 then return end
	local obj=template.model:Clone()
	if self.layer then obj:SetAttribute("Layer",self.layer) end
	obj:PivotTo(cf)
	obj.Parent=self.root
	return obj
end
function G:finish(b)
	if not b.mesh then return end
	local compact=assert(Asset:CreateEditableMeshAsync(Content.fromObject(b.mesh),{FixedSize=true}),"Mesh budget: "..self.group.Name)
	b.mesh:Destroy()
	local p=Asset:CreateMeshPartAsync(Content.fromObject(compact),{CollisionFidelity=Enum.CollisionFidelity.Box})
	p.Name=if b.glow then "Lit" else "Shell"
	p.Anchored=true
	p.CanCollide=false
	p.CanQuery=false
	p.CanTouch=false
	p.DoubleSided=true
	p.CastShadow=not b.glow
	p.Material=if b.glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Color=Color3.new(1,1,1)
	if not b.glow and self.group.Name~="Cloudbank" then
		p.TextureContent=Finish.image(b.style)
		p:SetAttribute("Finish",b.style)
	end
	p:SetAttribute("Triangles",b.n)
	p.Parent=self.group
	b.mesh=nil
end
function G:face(c,...)
	if not self.draw then return end
	local glow=c:sub(1,1)=="!"
	local pts={...}
	local normal=(pts[2]-pts[1]):Cross(pts[3]-pts[1])
	if normal.Magnitude<.000001 then return end
	normal=normal.Unit
	local k=Finish.style(c,normal,(pts[3]-pts[1]).Magnitude)
	if not glow and (self.group.Name=="Winged high-top" or self.group.Name=="Burst") then k=1 end
	-- Keep secondary surfaces in the main paint batch on small props.
	if k==5 and self.group.Name~="Crown" and self.group.Name~="Bowl" then k=1 end
	if k==3 and self.group.Name~="Avenues" and self.group.Name~="Bowl" and self.group.Name~="Skyburst Crust" then k=1 end
	local b=self.batches[k]
	if b and b.n>=3800 then self:finish(b) end
	if not b or not b.mesh then
		b={mesh=assert(Asset:CreateEditableMesh(),"Mesh budget: "..self.group.Name),n=0,style=k,uv={},points={},colors={},normals={},glow=glow}
		self.batches[k]=b
	end
	local m=b.mesh
	local ni=b.normals[normal]
	if not ni then ni=m:AddNormal(normal) b.normals[normal]=ni end
	local tint=color(if glow then c:sub(2) else c)
	local ids,uv={},{}
	local lo,hi=math.huge,-math.huge
	for _,p in pts do lo=math.min(lo,p.Y) hi=math.max(hi,p.Y) end
	local side=math.abs(normal.X)>math.abs(normal.Z)
	local top=math.abs(normal.Y)>.7
	for i,p in pts do
		local step=if self.group.Name=="Cloudbank" then 3 elseif glow then 4 elseif hi-lo<.1 then 3 else math.floor((p.Y-lo)/(hi-lo)*6+.5)
		local key=c..":"..step
		local ci=b.colors[key]
		if not ci then
			local col=if glow then tint elseif step<=3 then tint:Lerp(Color3.fromRGB(28,20,65),.075*(3-step))
				else tint:Lerp(Color3.fromRGB(255,230,181),.055*(step-3))
			ci=m:AddColor(col,1)
			b.colors[key]=ci
		end
		ids[i]=ci
		if not glow then
			local v=Vector2.new(if top or not side then p.X else p.Z,if top then p.Z else -p.Y)/(if k==1 then 5 else 14)
			if not b.uv[v] then b.uv[v]=m:AddUV(v) end
			uv[i]=b.uv[v]
		end
		local id=b.points[p]
		if not id then id=m:AddVertex(p) b.points[p]=id end
		pts[i]=id
	end
	for i=2,#pts-1 do
		local id=m:AddTriangle(pts[1],pts[i],pts[i+1])
		m:SetFaceNormals(id,{ni,ni,ni})
		m:SetFaceColors(id,{ids[1],ids[i],ids[i+1]})
		if not glow then m:SetFaceUVs(id,{uv[1],uv[i],uv[i+1]}) end
		b.n+=1
		self.count+=1
	end
end
function G:loft(c,lo,hi,open)
	for i=1,#lo do
		local j=i%#lo+1
		self:face(c,lo[i],hi[i],hi[j],lo[j])
	end
	if not open then
		self:face(c,table.unpack(lo))
		local rev={}
		for i=#hi,1,-1 do table.insert(rev,hi[i]) end
		self:face(c,table.unpack(rev))
	end
end
function G:box(cf,w,h,d,c,r)
	if not self.draw then return end
	local x,z=w/2,d/2
	-- Thin markings and inset panels need only their visible plane.
	if h<=.18 and h*2<math.min(w,d) then
		local function p(a,b) return cf*V(a,h/2,b) end
		self:face(c,p(-x,-z),p(-x,z),p(x,z),p(x,-z))
		return
	end
	if d<=.32 and d*2<math.min(w,h) then
		local function p(a,b) return cf*V(a,b,z) end
		self:face(c,p(-x,-h/2),p(x,-h/2),p(x,h/2),p(-x,h/2))
		return
	end
	local a,b={},{}
	local e=if math.min(x,z)<1.6 then 0 else math.min(r or 0,x*.95,z*.95)
	local corners=if e>0 then {{-x+e,-z},{x-e,-z},{x,-z+e},{x,z-e},{x-e,z},{-x+e,z},{-x,z-e},{-x,-z+e}}
		else {{-x,-z},{x,-z},{x,z},{-x,z}}
	for i,p in corners do
		a[i]=cf*V(p[1],-h/2,p[2])
		b[i]=cf*V(p[1],h/2,p[2])
	end
	self:loft(c,a,b)
end
function G:disc(cf,r,h,c,n,top)
	if not self.draw then return end
	local lo,hi={},{}
	for i=1,n or 16 do
		local a=2*pi*i/(n or 16)
		local v=V(cos(a),0,sin(a))
		lo[i]=cf*(v*r-V(0,h/2,0))
		hi[i]=cf*(v*(top or r)+V(0,h/2,0))
	end
	if h<=.54 and r>h*2 then
		local rev={}
		for i=#hi,1,-1 do table.insert(rev,hi[i]) end
		self:face(c,table.unpack(rev))
	else self:loft(c,lo,hi) end
end
function G:ring(cf,inner,outer,h,c,n,start,stop)
	if not self.draw then return end
	local last
	for i=0,n do
		local a=(start or 0)+((stop or 2*pi)-(start or 0))*i/n
		local v=V(cos(a),0,sin(a))
		local dy=V(0,h/2,0)
		local row={cf*(v*inner-dy),cf*(v*outer-dy),cf*(v*outer+dy),cf*(v*inner+dy)}
		if last then
			if h<=.18 then self:face(c,last[3],last[4],row[4],row[3])
			else
				for j=1,4 do local k=j%4+1 self:face(c,last[j],last[k],row[k],row[j]) end
			end
		elseif start then self:face(c,table.unpack(row)) end
		last=row
	end
	if stop then self:face(c,table.unpack(last)) end
end
function G:beam(a,b,w,c,depth)
	local up=if math.abs((b-a).Unit.Y)>.99 then Vector3.xAxis else Vector3.yAxis
	self:box(CFrame.lookAt((a+b)/2,b,up),w,depth or w,(b-a).Magnitude,c)
end
function G:ball(cf,x,y,z,c,n)
	if not self.draw then return end
	n=n or 8
	local prev
	local bands=if n<=8 then 3 else 5
	for j=0,bands do
		local t=math.pi*(j/bands-.5)*.985
		local row={}
		for i=1,n do
			local a=i*2*pi/n
			row[i]=cf*V(x*cos(a)*cos(t),y*sin(t),z*sin(a)*cos(t))
		end
		if prev then self:loft(c,prev,row,true) end
		prev=row
	end
end
local function carrier(group,cf,size,name)
	local p=Instance.new("Part")
	p.Name=name
	p.Size=size
	p.CFrame=cf
	p.Transparency=1
	p.Anchored=true
	p.CastShadow=false
	p.CanTouch=false
	p.CanCollide=name=="Collision"
	p.CanQuery=p.CanCollide
	p.Parent=group
	return p
end
function G:hit(cf,w,h,d)
	if self.physics then carrier(self.group,cf,V(w,h,d),"Collision") end
end
function G:label(cf,w,h,text,fg,outline)
	if not self.draw then return end
	local p=carrier(self.group,cf*A(0,pi,0),V(w,h,.05),"Graphic")
	local gui=Instance.new("SurfaceGui")
	gui.CanvasSize=Vector2.new(128*w/h,128)
	gui.LightInfluence=.06
	gui.MaxDistance=340
	gui.Parent=p
	local t=Instance.new("TextLabel")
	t.Size=UDim2.fromScale(1,1)
	t.BackgroundTransparency=1
	t.Text=text
	t.TextScaled=true
	t.Font=Enum.Font.FredokaOne
	t.TextColor3=color(fg)
	t.Parent=gui
	local stroke=Instance.new("UIStroke")
	stroke.Thickness=5
	stroke.Color=color(outline or "ink")
	stroke.Parent=t
end
function G:light(cf,c,range,power)
	if not self.draw then return end
	local p=carrier(self.group,cf,V(.2,.2,.2),"Lamp")
	local l=Instance.new("PointLight")
	l.Color=color(c)
	l.Brightness=power
	l.Range=range
	l.Shadows=false
	l.Parent=p
end
return G
