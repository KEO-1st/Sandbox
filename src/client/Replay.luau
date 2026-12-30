-- The local ghost is visual only. It never has a Humanoid or a collision shape.
local Replay={}
local V=Vector3.new
function Replay.spawn(holder,spec)
	if not spec.ghost or #spec.ghost<2 then return end
	local char=game.Players.LocalPlayer.Character
	if not char then return end
	local old=char.Archivable
	char.Archivable=true
	local copy=char:Clone()
	char.Archivable=old
	for _,part in copy:GetDescendants() do
		if part:IsA("LuaSourceContainer") or part:IsA("Humanoid") or part:IsA("Accessory") or part:IsA("Model")
			or part:IsA("Decal") or part:IsA("Clothing") or part:IsA("JointInstance") or part:IsA("ParticleEmitter") or part:IsA("Trail") then
			part:Destroy()
		elseif part:IsA("BasePart") then
			part.Anchored=true
			part.CanCollide=false
			part.CanQuery=false
			part.CanTouch=false
			part.CastShadow=false
			part.Material=Enum.Material.Neon
			part.Color=Color3.fromRGB(69,255,229)
			if part.Transparency<1 then part.Transparency=.7 end
		end
	end
	copy.Name="PersonalBest"
	copy.Parent=holder
	copy:PivotTo(CFrame.new(spec.origin+V(0,-80,0)))
	return {rig=copy,points=spec.ghost,index=1,origin=spec.origin}
end
local function pos(p) return V(p[2],p[3],p[4])*.1 end
function Replay.step(g,seconds)
	if not g or seconds<=0 or not g.rig.Parent then return end
	local ms=seconds*1000
	local data=g.points
	while g.index<#data and data[g.index+1][1]<ms do g.index+=1 end
	local a,b=data[g.index],data[g.index+1]
	if not b then g.rig:Destroy() return end
	local delta=pos(b)-pos(a)
	local p=g.origin+pos(a):Lerp(pos(b),math.clamp((ms-a[1])/math.max(1,b[1]-a[1]),0,1))
	local dir=delta*V(1,0,1)
	g.rig:PivotTo(CFrame.lookAt(p,p+(if dir.Magnitude>.1 then dir.Unit else -Vector3.zAxis)))
end
return Replay
