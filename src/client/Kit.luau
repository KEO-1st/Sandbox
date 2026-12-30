local Tween=game:GetService("TweenService")
local Mix=require(script.Parent.Mix)
local K={ink="11162E",deep="1C2548",line="34436B",white="F6F4FF",dim="B0BFE4",
	mint="69FBD8",pink="FF638E",gold="FFE477",blue="8CBFFF",motion=true}
local C=Color3.fromHex
local D=UDim2.fromOffset
function K.clear(parent)
	for _,v in parent:GetChildren() do if v:IsA("GuiObject") then v:Destroy() end end
end
function K.pin(o,x,y,dx,dy)
	o.AnchorPoint=Vector2.new(x,y)
	o.Position=UDim2.new(x,dx,y,dy)
	return o
end
function K.box(parent,name,x,y,w,h,bg,text,size,fg,fn)
	local o=Instance.new(if fn then "TextButton" elseif text then "TextLabel" else "Frame")
	o.Name=name
	o.Position=D(x,y)
	o.Size=D(w,h)
	o.BorderSizePixel=0
	if bg then
		o.BackgroundColor3=C(bg)
		local r=Instance.new("UICorner",o)
		r.CornerRadius=UDim.new(0,math.min(9,h*.18))
	else o.BackgroundTransparency=1 end
	if text then
		o.Text=text
		o.Font=Enum.Font.GothamBold
		o.TextColor3=C(if K.contrast and fg==K.dim then K.white else fg or K.white)
		o.TextSize=size or 15
		o.TextWrapped=true
	end
	if fn then
		o.AutoButtonColor=false
		o.Activated:Connect(function() Mix.tap() fn() end)
		if bg then
			local function set(v)
				Tween:Create(o,TweenInfo.new(if K.motion then .13 else 0),{BackgroundColor3=C(bg):Lerp(Color3.new(1,1,1),v)}):Play()
			end
			o.MouseEnter:Connect(function() set(.21) end)
			o.MouseLeave:Connect(function() set(0) end)
			o.MouseButton1Down:Connect(function() set(.4) end)
			o.MouseButton1Up:Connect(function() set(.15) end)
		end
	end
	o.Parent=parent
	return o
end
function K.text(parent,x,y,w,h,text,size,color)
	local o=K.box(parent,"Copy",x,y,w,h,nil,text,size,color)
	o.TextXAlignment=Enum.TextXAlignment.Left
	return o
end
function K.gradient(o,a,b,angle)
	local v=Instance.new("UIGradient",o)
	v.Color=ColorSequence.new(C(a),C(b))
	v.Rotation=angle or 30
end
function K.title(parent,x,y,w,text,size,fg)
	local t=K.text(parent,x,y,w,size+8,text,size,fg)
	t.Font=Enum.Font.GothamBlack
	return t
end
function K.meter(parent,x,y,w,pct,c)
	local frame=K.box(parent,"Meter",x,y,w,6,K.line)
	K.box(frame,"Fill",0,0,w*math.clamp(pct,0,1),6,c)
	return frame
end
return K
