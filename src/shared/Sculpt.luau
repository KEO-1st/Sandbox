local data=game:GetService("HttpService"):JSONDecode(require(script.Parent.EncoreData))
return function(g,name,cf,scale)
	if not g.draw then return end
	for _,part in data[name] do
		local vertices={}
		local p=part[2]
		for i=1,#p,3 do
			table.insert(vertices,cf*(Vector3.new(p[i],p[i+1],p[i+2])*(scale/1000)))
		end
		for _,face in part[3] do
			local points={}
			for _,idx in face do table.insert(points,vertices[idx]) end
			g:face(part[1],table.unpack(points))
		end
	end
end
