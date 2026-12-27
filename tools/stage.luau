local part,count,origin=build(v,f,pivot)
part.Name=label
part.Color=Color3.fromRGB(table.unpack(rgb))
part.Anchored=true
part.CanCollide=false
part.CanTouch=false
part.CanQuery=false
-- Object-backed meshes already preserve the exported vertex offsets.
part.Position=origin
part.Material=Enum.Material.SmoothPlastic
part:SetAttribute("Triangles",count)
part.Parent=stage
part:SetAttribute("PreviewKey",key)
local record=Instance.new("Folder")
record.Name=key
record:SetAttribute("Pivot",origin)
for _,text in {v,f} do
	local data=Instance.new("StringValue")
	data.Name=if text==v then "Vertices" else "Indices"
	data.Value=text
	assert(#data.Value==#text)
	data.Parent=record
end
record.Parent=game.ServerStorage[cache]
return count
