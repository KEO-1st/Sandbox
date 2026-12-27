local service = game:GetService("AssetService")
local function decode(text)
	return game:GetService("EncodingService"):Base64Decode(buffer.fromstring(text))
end
local vertices, indices = decode(v), decode(f)
local mesh = assert(service:CreateEditableMesh())
local origin=Vector3.new(table.unpack(pivot))
local ids, normals = {}, {}
local function vector(i)
	return Vector3.new(buffer.readf32(vertices,i),buffer.readf32(vertices,i+4),buffer.readf32(vertices,i+8))
end
for i=0,buffer.len(vertices)-1,24 do
	local j=i/24
	ids[j]=mesh:AddVertex(vector(i)-origin)
	normals[j]=mesh:AddNormal(vector(i+12))
end
for i=0,buffer.len(indices)-1,6 do
	local a,b,c=buffer.readu16(indices,i),buffer.readu16(indices,i+2),buffer.readu16(indices,i+4)
	local face=mesh:AddTriangle(ids[a],ids[b],ids[c])
	mesh:SetFaceNormals(face,{normals[a],normals[b],normals[c]})
end
local part=service:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
part.Name=label
part.Color=Color3.fromRGB(table.unpack(rgb))
part.Anchored=true
part.CanCollide=false
part.CanTouch=false
part.CanQuery=false
-- Object-backed meshes already preserve the exported vertex offsets.
part.Position=origin
part.Material=Enum.Material.SmoothPlastic
part:SetAttribute("Triangles",#mesh:GetFaces())
part.Parent=stage
return #mesh:GetFaces()
