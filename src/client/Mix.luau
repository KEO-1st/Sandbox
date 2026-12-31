-- Built-in Roblox sounds ship with Studio and the client. Only set music IDs
-- after importing the original master and granting this experience permission.
local SS=game:GetService("SoundService")
local Debris=game:GetService("Debris")
local Tween=game:GetService("TweenService")
local Mix={tracks={}}
local files={tap="volume_slider.ogg",hit="action_jump_land.mp3",shot="impact_explosion_03.mp3",
	air="action_falling.ogg",water="action_swim.mp3",jump="action_jump.mp3",growl="action_get_up.mp3"}
local groups={}
for _,name in {"music","effects","ambient"} do
	local group=Instance.new("SoundGroup")
	group.Name="Relay_"..name
	group.Volume=.42
	group.Parent=SS
	groups[name]=group
end
function Mix.settings(options)
	for k,g in groups do g.Volume=(options[k] or 50)/100 end
end
local function start(uri,group,speed,vol,parent,loop)
	local s=Instance.new("Sound")
	s.Name="Relay_"..group
	s.SoundGroup=groups[group]
	s.SoundId=uri
	s.Volume=vol
	s.PlaybackSpeed=speed
	s.Looped=loop or false
	s.RollOffMaxDistance=75
	s.RollOffMinDistance=6
	s.Parent=parent or SS
	s:Play()
	if not loop then Debris:AddItem(s,3) end
	return s
end
local function fx(key,speed,vol,parent)
	return start("rbxasset://sounds/"..files[key],"effects",speed,vol,parent)
end
function Mix.tap() fx("tap",1.6,.34) end
function Mix.fire(blade) fx(if blade then "jump" else "shot",if blade then 1.65 else 1.9,.25) end
function Mix.hurt() fx("hit",.69,.54) end
function Mix.reload()
	fx("tap",.74,.42)
	task.delay(.23,function() fx("hit",1.7,.38) end)
end
function Mix.pulse()
	fx("shot",.66,.33)
	fx("jump",.58,.52)
end
function Mix.reward(win)
	fx("tap",if win then 1.2 else .77,.5)
	task.delay(.12,function() fx("tap",if win then 1.85 else .54,.46) end)
end
local old={}
local mode
function Mix.zone(key)
	if mode==key then return end
	mode=key
	for _,s in old do
		Tween:Create(s,TweenInfo.new(.75),{Volume=0}):Play()
		Debris:AddItem(s,.8)
	end
	old={}
	local track=Mix.tracks[key] or Mix.tracks.lobby
	if track then table.insert(old,start("rbxassetid://"..track,"music",1,.42,nil,true)) end
	local speed=({zombie_survival=.42,hide_seek=.86,murder_mystery=.55,parkour=1.28,gardens=.64})[key] or 1
	table.insert(old,start("rbxasset://sounds/"..files.air,"ambient",speed,.085,nil,true))
	if key=="gardens" then table.insert(old,start("rbxasset://sounds/"..files.water,"ambient",.72,.24,nil,true)) end
end
function Mix.growl(pos)
	local a=Instance.new("Attachment",workspace.Terrain)
	a.WorldPosition=pos
	fx("growl",.51,.56,a)
	Debris:AddItem(a,3)
end
return Mix
