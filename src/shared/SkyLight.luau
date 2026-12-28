-- Hour, exposure, brightness, outdoor fill, indoor fill, haze, bloom strength.
local Lighting=game:GetService("Lighting")
local TweenService=game:GetService("TweenService")
local stops={
	{0,-.18,1.6,"8173D2","594FA0",1.35,.38},
	{5,-.15,1.6,"9585DC","555398",1.45,.36},
	{6.4,-.08,2.1,"FFBBBA","9274BC",1.56,.28},
	{8,-.16,2.3,"B9C6FA","858CCD",.85,.17},
	{12,-.28,2.35,"CBD8FF","8A8EC0",.7,.13},
	{16,-.19,2.35,"CFCCFF","838AC7",.88,.18},
	{17.65,-.04,2.2,"FFB38E","9B72B0",1.44,.27},
	{18.6,-.06,1.7,"BE85ED","8556BD",1.52,.36},
	{20,-.18,1.6,"8173D2","594FA0",1.35,.38},
	{24,-.18,1.6,"8173D2","594FA0",1.35,.38},
}
local Sky={}
function Sky.sample(hour)
	hour=hour%24
	for i=2,#stops do
		local a,b=stops[i-1],stops[i]
		if hour<=b[1] then
			local t=(hour-a[1])/(b[1]-a[1])
			local function num(k) return a[k]+(b[k]-a[k])*t end
			local function color(k) return Color3.fromHex(a[k]):Lerp(Color3.fromHex(b[k]),t) end
			return {ClockTime=hour,ExposureCompensation=num(2),Brightness=num(3),
				OutdoorAmbient=color(4),Ambient=color(5)},num(6),num(7)
		end
	end
end
local function effect(class)
	local obj=Lighting:FindFirstChildOfClass(class) or Instance.new(class)
	obj.Parent=Lighting
	return obj
end
function Sky.apply(hour,duration)
	local settings,haze,bloom=Sky.sample(hour)
	local atmosphere=effect("Atmosphere")
	local glow=effect("BloomEffect")
	local function set(obj,props)
		if duration and duration>0 then
			TweenService:Create(obj,TweenInfo.new(duration,Enum.EasingStyle.Linear),props):Play()
		else
			for key,value in props do obj[key]=value end
		end
	end
	-- Roblox wraps ClockTime. Never tween backwards through the entire day at midnight.
	if math.abs(Lighting.ClockTime-settings.ClockTime)>12 then
		Lighting.ClockTime=settings.ClockTime
		settings.ClockTime=nil
	end
	Lighting.GeographicLatitude=23
	Lighting.GlobalShadows=true
	Lighting.EnvironmentDiffuseScale=.32
	Lighting.EnvironmentSpecularScale=.32
	set(Lighting,settings)
	set(atmosphere,{Density=.285,Haze=haze,Glare=.16,Offset=.14,
		Color=Color3.fromRGB(192,203,255),Decay=Color3.fromRGB(186,134,233)})
	set(glow,{Intensity=bloom*.43,Threshold=1.4,Size=15})
end
function Sky.localHour()
	local now=DateTime.now():ToLocalTime()
	return now.Hour+now.Minute/60+now.Second/3600
end
function Sky.start()
	Sky.apply(Sky.localHour())
	task.spawn(function()
		while true do
			task.wait(20)
			Sky.apply(Sky.localHour(),20)
		end
	end)
end
return Sky
