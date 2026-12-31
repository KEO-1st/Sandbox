local B=require(game.ReplicatedStorage.Shared.Blueprint)
local A=require(game.ReplicatedStorage.Shared.Activities)
local W={}
local published,pending={},{}
local nextId=0
local scores={}
function W.best(id,p) return (scores[id] or {})[p.Name] or 0 end
function W.record(id,p,value,low)
	if not value then return end
	local rows=scores[id] or {}
	scores[id]=rows
	local old=rows[p.Name]
	if not old or (if low then value<old else value>old) then rows[p.Name]=value end
end
local function clone(x)
	return game:GetService("HttpService"):JSONDecode(game:GetService("HttpService"):JSONEncode(x))
end
local function validate(d)
	if #d.objects<3 then return "Place at least three pieces" end
	if d.mode=="parkour" then
		local nodes=B.route(d.objects)
		if #nodes<3 then return "Place at least three race pads in order" end
		for i=2,#nodes do
			local v=nodes[i]-nodes[i-1]
			if v.Magnitude>15 or v.Magnitude<6 or v.Y>3 then return "Check spacing at pad "..i end
		end
	end
	return nil
end
function W.start(u)
	local d=u.data.design or {objects={},mode="parkour",duration=105}
	u.data.design=d
	u.undo,u.redo={},{}
	return d
end
function W.change(u,cmd,a,index)
	local d=u.data.design
	local old=d.objects
	local next=table.clone(old)
	if cmd=="save" then
		u.data.savedMap=clone(d)
		return "Saved a copy of this draft"
	elseif cmd=="load" then
		if not u.data.savedMap then return "Save a draft first" end
		u.data.design=clone(u.data.savedMap)
		u.undo,u.redo={},{}
		return
	elseif cmd=="undo" or cmd=="redo" then
		local from,to=u.undo,u.redo
		if cmd=="redo" then from,to=to,from end
		if #from==0 then return "Nothing to "..cmd end
		table.insert(to,old)
		d.objects=table.remove(from)
		return
	elseif cmd=="rules" then
		if table.find(A.order,a) and A[a].maps and a~="studio" then d.mode=a end
		if index==90 or index==135 or index==180 then d.duration=index end
		return
	elseif cmd=="delete" then
		if type(index)~="number" or not old[index] then return "Select an object" end
		table.remove(next,index)
	elseif cmd=="place" or cmd=="move" then
		if not B.valid(a) then return "Invalid placement" end
		local clean={table.unpack(a,1,7)}
		if cmd=="place" then
			if #old>=256 then return "256 piece limit" end
			table.insert(next,clean)
		elseif type(index)=="number" and old[index] then next[index]=clean
		else return "Select an object" end
	else return "Unknown operation" end
	table.insert(u.undo,old)
	if #u.undo>25 then table.remove(u.undo,1) end
	u.redo={}
	d.objects=next
end
function W.test(u)
	local d=u.data.design
	local reason=validate(d)
	if reason then return nil,reason end
	return clone(d)
end
local function mod(p)
	return game:GetService("RunService"):IsStudio() and p.UserId>0 or
		(game.CreatorType==Enum.CreatorType.User and p.UserId==game.CreatorId)
end
function W.submit(u)
	local draft,reason=W.test(u)
	if not draft then return reason end
	local id=u.player.UserId
	if pending[id] then return "Already submitted" end
	nextId+=1
	pending[id]={id=nextId,author=u.player.Name,user=id,draft=draft,likes=0,plays=0,votes={},reports={}}
	return "Submitted for server review"
end
function W.list(p,favorites)
	local rows={}
	local function add(m,review)
		local plan={}
		for i,a in m.draft.objects do
			local part=B.parts[a[1]]
			local w,h=part[2],part[4]
			if a[5]%2==1 then w,h=h,w end
			plan[i]={a[2],a[4],w,h}
		end
		local leaders={}
		for name,score in scores[m.id] or {} do table.insert(leaders,{name,score}) end
		table.sort(leaders,function(a,b) return if m.draft.mode=="parkour" then a[2]<b[2] else a[2]>b[2] end)
		table.insert(rows,{objects=m.draft.objects,description=if m.draft.mode=="parkour" then #B.route(m.draft.objects).." pads in order. Race for the fastest time." elseif m.draft.mode=="zombie_survival" then "Endless waves. Survive solo or with up to two friends." else m.draft.duration.." seconds. "..A[m.draft.mode].info,scores=leaders,plan=plan,favorite=favorites and favorites[tostring(m.user)],id=m.id,author=m.author,mode=m.draft.mode,count=#m.draft.objects,plays=m.plays,likes=m.likes,
			review=review,moderator=mod(p),vote=m.votes[p.UserId]})
	end
	for _,m in published do add(m,false) end
	if mod(p) then for _,m in pending do add(m,true) end end
	table.sort(rows,function(a,b)
		if a.review~=b.review then return a.review end
		if a.favorite~=b.favorite then return a.favorite==true end
		if a.likes~=b.likes then return a.likes>b.likes end
		return a.id>b.id
	end)
	return rows
end
function W.action(u,cmd,id)
	local p=u.player
	if type(id)~="number" then return end
	if mod(p) then
		for key,m in pending do
			if id==m.id then
				if cmd=="approve" then published[key]=m pending[key]=nil
				elseif cmd=="remove" then pending[key]=nil
				elseif cmd=="inspect" then return clone(m.draft) end
				return
			end
		end
	end
	for key,m in published do
		if id~=m.id then continue end
		if cmd=="visit" then m.plays+=1 local d=clone(m.draft) d.author=m.author return d
		elseif cmd=="favorite" then
			local favorites=u.data.favorites
			local author=tostring(key)
			if favorites[author] then favorites[author]=nil
			else
				local count=0
				for _ in favorites do count+=1 end
				if count<100 then favorites[author]=true end
			end
		elseif cmd=="like" or cmd=="dislike" then
			local v=if cmd=="like" then 1 else -1
			m.likes+=v-(m.votes[p.UserId] or 0)
			m.votes[p.UserId]=v
		elseif cmd=="report" then
			m.reports[p.UserId]=true
			local count=0
			for _ in m.reports do count+=1 end
			if count>=2 and not pending[key] then pending[key]=m published[key]=nil end
		elseif cmd=="remove" and mod(p) then published[key]=nil end
	end
end
return W
