local Geometry=require(script.Parent.Geometry)
local layers={
	require(script.Parent.Island),
	require(script.Parent.Landmarks),
	require(script.Parent.Street),
	require(script.Parent.Gardens),
	require(script.Parent.Outskirts),
	require(script.Parent.Festival),
	require(script.Parent.Boulevard),
}
return function(draw,physics)
	local root=Instance.new("Model")
	root.Name=if physics then "Skyburst" else "SkyburstArt"
	local world=Geometry.new(root,draw,physics)
	for i,layer in layers do
		if draw then world.layer=i end
		layer(world)
	end
	if physics then
		local spawn=Instance.new("SpawnLocation")
		spawn.Name="PulseArrival"
		spawn.Anchored=true
		spawn.CanCollide=false
		spawn.Transparency=1
		spawn.Duration=0
		spawn.Size=Vector3.new(10,.2,5)
		spawn.Position=Vector3.new(0,.6,32)
		spawn.Parent=root
	end
	root:SetAttribute("UniqueTriangles",world.unique)
	root:SetAttribute("PlacedTriangles",world.total)
	root:SetAttribute("SkyburstGenerated",true)
	return root
end
