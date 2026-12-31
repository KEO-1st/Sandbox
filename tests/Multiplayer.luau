-- Studio Edit command only. Temporary test scripts are never included in Rojo.
local service=game:GetService("StudioTestService")
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local client=Instance.new("LocalScript")
client.Name="SandboxClientCheck"
client.Source=[=[
local rs=game.ReplicatedStorage
local remote=rs:WaitForChild("Festival")
local test=rs:WaitForChild("SandboxReport")
local player=game.Players.LocalPlayer
local stage=0
local target
local function report(name,value) test:FireServer(name,value) end
remote.OnClientEvent:Connect(function(cmd,spec,role)
	if cmd=="offer" and role=="invite" then
		task.wait(.25)
		remote:FireServer("accept",spec)
	elseif cmd=="crew" and #spec==3 and spec[1]==player.UserId then
		task.wait(.42)
		remote:FireServer("join","zombie_survival",1,true)
	elseif cmd=="begin" then
		stage+=1
		if spec.mode=="zombie_survival" then
			task.delay(5,function()
				local scene=workspace:FindFirstChild("FestivalArt")
				if scene and scene:FindFirstChild("Circuit") and scene.Circuit:FindFirstChild("Door1") and scene:FindFirstChild("Comet") then
					remote:FireServer("fire",false)
					report("team",3)
				end
			end)
			return
		end
		report("role",role)
		task.delay(1.4,function()
			local cam=workspace.CurrentCamera
			cam.CameraType=Enum.CameraType.Scriptable
			cam.CFrame=CFrame.lookAt(spec.origin+Vector3.new(9,14,12),spec.origin+Vector3.new(4,2,0))
		end)
		local x=if role=="Murderer" or role=="Seeker" then 0 elseif role=="Innocent" then 11 elseif role=="Sheriff" then 3 else 4
		target=spec.origin+Vector3.new(x,3.5,0)
		task.spawn(function()
			if role=="Hider" then task.wait(1) remote:FireServer("prop") end
			task.wait(if role=="Sheriff" then 10 else 16)
			if target and (role=="Sheriff" or role=="Seeker") then
				for _=1,4 do
					if not target then break end
					remote:FireServer("fire",false)
					task.wait(2.3)
				end
			end
		end)
	elseif cmd=="home" then
		target=nil
	elseif cmd=="profile" and spec.rounds==stage and stage>0 then
		report("done",stage)
	end
end)
task.spawn(function()
	while task.wait(.17) do
		if target then
			local root=player.Character.PrimaryPart
			local d=target-root.Position
			if d.Magnitude>1 then
				root.CFrame=CFrame.new(root.Position+d.Unit*math.min(5,d.Magnitude))
				root.AssemblyLinearVelocity=Vector3.zero
			end
		end
	end
end)
test.OnClientEvent:Connect(function(mode,ids)
	if mode=="party" then
		remote:FireServer("invite",ids[1])
		task.wait(3.5)
		remote:FireServer("invite",ids[2])
	else remote:FireServer("join",mode,1,true) end
end)
repeat task.wait(.5) until player.PlayerGui:FindFirstChild("Skyburst") and player.PlayerGui.Skyburst.Bar.Coins.Text=="Locker"
report("ready",true)
]=]
local server=Instance.new("Script")
server.Name="SandboxServerCheck"
server.Source=[=[
local service=game:GetService("StudioTestService")
if service:GetTestArgs()~="SandboxMP" then return end
local test=Instance.new("RemoteEvent")
test.Name="SandboxReport"
test.Parent=game.ReplicatedStorage
local status,roles={},{}
local function finish(msg)
	print("SANDBOX_MP",msg)
	service:EndTest(msg)
end
local function list()
	local out={}
	for p,v in status do table.insert(out,p.Name.."="..tostring(v)) end
	return table.concat(out,", ")
end
task.delay(150,function() finish("timeout "..list().." "..table.concat(roles,", ")) end)
local stage=0
test.OnServerEvent:Connect(function(p,cmd,value)
	if cmd=="role" then table.insert(roles,value) return end
	status[p]=value
	local n=0
	for _,v in status do if v==value then n+=1 end end
	if n~=3 then return end
	if stage==3 then
		if #roles==6 then finish("PASS 3 clients, 2 rounds, invitations and trio entry: "..table.concat(roles,", ")) else finish("FAIL roles") end
		return
	end
	stage+=1
	task.wait(2)
	if stage==3 then
		local group=game.Players:GetPlayers()
		test:FireClient(group[1],"party",{group[2].UserId,group[3].UserId})
	else test:FireAllClients(if stage==1 then "murder_mystery" else "hide_seek") end
end)
]=]
client.Parent=game.StarterPlayer.StarterPlayerScripts
server.Parent=game.ServerScriptService
local ok,result=pcall(function() return service:ExecuteMultiplayerTestAsync(3,"SandboxMP") end)
client:Destroy()
server:Destroy()
assert(ok,tostring(result))
return result
