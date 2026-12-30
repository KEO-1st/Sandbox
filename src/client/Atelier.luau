local RS=game.ReplicatedStorage
local B=require(RS.Shared.Blueprint)
local A=require(RS.Shared.Activities)
local Input=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local K=require(script.Parent.Kit)
local C=workspace.CurrentCamera
local V,F=Vector3.new,CFrame.new
local box,ink,mint=K.box,K.ink,K.mint
local Atelier={}
local anchor,part,selection,ghost,panel,send,spec
local snap,azimuth,elevation,index,search=4,0,32,0,""
local function draw()
	local a=part
	local item=B.parts[a[1]]
	ghost.Size=V(item[2],item[3],item[4])
	ghost.CFrame=F(spec.origin)*B.cf(a)*F(0,item[3]/2,0)
	ghost.Color=Color3.fromHex(require(RS.Shared.Palette)[B.colors[a[6]]])
	panel.Readout.Text=("%s    /    %d pieces    /    %d, %d, %d"):format(item[1],#spec.objects,a[2]-48,a[3],a[4]-48)
end
local function cycle(i,max,inc) return (i-1+inc)%max+1 end
local function focus(i)
	index=i
	if panel:FindFirstChild("Selected") then panel.Selected.Text="#"..index end
	if spec.objects[index] then
		part=table.clone(spec.objects[index])
		anchor=spec.origin+B.point(part)
	end
	draw()
end
local function nudge(dx,dy,dz)
	for i,v in {dx,dy,dz} do
		part[i+1]=math.clamp(part[i+1]+snap*v,0,if i==2 then 32 else 96)
	end
	anchor=spec.origin+B.point(part)
	draw()
end
local function paint()
	K.clear(panel)
	K.title(panel,14,8,214,"CREATOR YARD",21)
	K.text(panel,15,39,219,23,"WASD fly  /  E Q lift  /  click grid",12,K.dim)
	local function btn(name,x,y,w,fn,bg)
		return box(panel,if name:sub(1,1)=="#" then "Selected" else name,x,y,w,31,bg or K.line,name,13,if bg then ink else K.white,fn)
	end
	btn(A[spec.kind].title,12,67,131,function()
		local i=table.find(A.order,spec.kind) or 1
		send("rules",A.order[i%4+1],spec.duration)
	end,mint)
	btn(spec.duration.." s",149,67,73,function() send("rules",spec.kind,if spec.duration==90 then 135 elseif spec.duration==135 then 180 else 90) end,K.gold)
	local field=Instance.new("TextBox")
	field.Name="Search"
	field.Size=UDim2.fromOffset(210,29)
	field.Position=UDim2.fromOffset(12,105)
	field.BackgroundColor3=Color3.fromHex(K.deep)
	field.TextColor3=Color3.new(1,1,1)
	field.PlaceholderText="Search pieces"
	field.Text=search
	field.ClearTextOnFocus=false
	field.TextSize=15
	field.Parent=panel
	local scroll=Instance.new("ScrollingFrame")
	scroll.BackgroundTransparency=1
	scroll.Size=UDim2.fromOffset(214,97)
	scroll.Position=UDim2.fromOffset(12,140)
	scroll.ScrollBarThickness=4
	scroll.Parent=panel
	local function filter()
		K.clear(scroll)
		local n=0
		for i,item in B.parts do
			if not item[1]:lower():find(search:lower(),1,true) then continue end
			box(scroll,item[1],n%2*104,math.floor(n/2)*32,99,29,K.deep,item[1],13,K.white,function() part[1]=i draw() end)
			n+=1
		end
		scroll.CanvasSize=UDim2.fromOffset(0,math.ceil(n/2)*32)
	end
	field:GetPropertyChangedSignal("Text"):Connect(function() search=field.Text filter() end)
	filter()
	local function row(y,options)
		local w=214/#options
		for j,x in options do btn(x[1],12+(j-1)*w,y,w-4,x[2],x[3]) end
	end
	row(243,{{"Rotate",function() part[5]=(part[5]+1)%4 draw() end},
		{"Grid "..snap,function() snap=snap%4*2 if snap==0 then snap=1 end paint() end},
		{"Y +",function() nudge(0,1,0) end},{"Y -",function() nudge(0,-1,0) end}})
	row(280,{{B.colors[part[6]],function() part[6]=cycle(part[6],8,1) paint() end,K.pink},
		{B.materials[part[7]],function() part[7]=cycle(part[7],4,1) paint() end,K.gold},
		{"Orbit",function() azimuth+=math.pi/4 end}})
	row(317,{{"Place copy",function() send("place",part) end,mint},{"Move",function() send("move",part,index) end},{"Delete",function() send("delete",nil,index) end}})
	row(354,{{"Prev",function() if #spec.objects>0 then focus(cycle(index,#spec.objects,-1)) end end},
		{"#"..index,function() focus(#spec.objects) end},{"Next",function() if #spec.objects>0 then focus(cycle(index,#spec.objects,1)) end end},
		{"Undo",function() send("undo") end},{"Redo",function() send("redo") end}})
	row(391,{{"Playtest",function() send("test") end,mint},{"Submit",function() send("submit") end,K.gold}})
	box(panel,"Readout",4,424,226,34,nil,"",12,K.white)
	draw()
end
function Atelier.close()
	if panel then
		panel:Destroy()
		ghost:Destroy()
		panel=nil
		Run:UnbindFromRenderStep("YardCamera")
	end
end
function Atelier.update(s)
	spec=s
	index=math.min(index,#s.objects)
	paint()
end
function Atelier.open(gui,s,remote)
	Atelier.close()
	send,spec=remote,s
	part={1,48,0,48,0,1,1}
	anchor=spec.origin
	index=0
	panel=box(gui,"Atelier",12,12,235,460,ink)
	Instance.new("UIScale",panel).Scale=math.min(1,(C.ViewportSize.Y-86)/460,C.ViewportSize.X/560)
	ghost=Instance.new("Part")
	ghost.Name="PlacementGuide"
	ghost.Anchored=true
	ghost.CanCollide=false
	ghost.CanQuery=false
	ghost.Transparency=.48
	ghost.Material=Enum.Material.ForceField
	ghost.Parent=workspace
	paint()
	Run:BindToRenderStep("YardCamera",Enum.RenderPriority.Camera.Value+2,function(dt)
		local function key(k) return if not Input:GetFocusedTextBox() and Input:IsKeyDown(Enum.KeyCode[k]) then 1 else 0 end
		local rotation=CFrame.Angles(0,azimuth,0)
		local v=rotation*V(key("D")-key("A"),key("E")-key("Q"),key("S")-key("W"))
		local off=anchor-spec.origin+v*dt*34
		anchor=spec.origin+V(math.clamp(off.X,-60,60),math.clamp(off.Y,-10,65),math.clamp(off.Z,-60,60))
		local target=anchor-rotation*V(9,0,0)
		C.CFrame=CFrame.lookAt(target+rotation*V(0,elevation,elevation*.79),target)
		C.Focus=F(target)
	end)
end
Input.InputChanged:Connect(function(e)
	if panel and e.UserInputType==Enum.UserInputType.MouseWheel then elevation=math.clamp(elevation-e.Position.Z*4,10,94) end
end)
Input.InputBegan:Connect(function(e,used)
	if not panel or used then return end
	if e.UserInputType==Enum.UserInputType.MouseButton1 or e.UserInputType==Enum.UserInputType.Touch then
		local ray=C:ViewportPointToRay(e.Position.X,e.Position.Y)
		if math.abs(ray.Direction.Y)<.001 then return end
		local v=ray.Origin-spec.origin
		local d=v+ray.Direction*((part[3]-v.Y)/ray.Direction.Y)
		for k,value in {[2]=d.X,[4]=d.Z} do part[k]=math.clamp(48+math.round(value/snap)*snap,0,96) end
		draw()
	end
end)
return Atelier
