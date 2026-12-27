--!strict
local Config = require(script.Parent.Config)

export type Mode = { id: string, displayName: string, enabled: boolean }
export type Asset = {
	id: string, displayName: string, category: string, theme: string,
	modelId: string?, thumbnailId: string?, localModel: string?, localThumbnail: string?, version: number, cost: number,
	collision: string, availability: string,
}

local function nonblank(value: any): boolean
	return type(value) == "string" and string.find(value, "%S") ~= nil
end

local function positiveInteger(value: any): boolean
	return type(value) == "number" and value > 0 and value < math.huge and value % 1 == 0
end

local function validateAsset(asset: Asset)
	local id = asset.id
	assert(Config.AssetCategories[asset.category], id .. ": unknown category")
	assert(Config.Collision[asset.collision], id .. ": unknown collision")
	assert(Config.Availability[asset.availability], id .. ": unknown availability")
	assert(nonblank(asset.theme), id .. ": missing theme")
	if asset.localModel ~= nil or asset.localThumbnail ~= nil then
		assert(asset.availability == "disabled" and not asset.modelId and not asset.thumbnailId, id .. ": local only")
		assert(asset.localModel == "art/" .. id .. ".glb", id .. ": local model")
		assert(asset.localThumbnail == "review/" .. id .. ".png", id .. ": local thumbnail")
	else
		for _, field in { "modelId", "thumbnailId" } do
			local value = (asset :: any)[field]
			assert(type(value) == "string" and string.match(value, "^[1-9]%d*$"), id .. ": invalid " .. field)
		end
	end
	assert(positiveInteger(asset.version), id .. ": invalid version")
	assert(positiveInteger(asset.cost), id .. ": invalid cost")
end

local function index<T>(kind: string, entries: {T}, validate: (T) -> ()): {[string]: T}
	local result: {[string]: T} = {}
	local count = 0
	for i, entry in entries do
		count += 1
		assert(positiveInteger(i) and i <= #entries, kind .. ": expected an array")
		local row = entry :: any
		assert(type(row) == "table", kind .. ": invalid row")
		for field, value in row do
			local scalar = type(value) == "string" or type(value) == "number" or type(value) == "boolean"
			assert(type(field) == "string" and scalar, kind .. ": expected scalar metadata")
		end
		local id = row.id
		assert(type(id) == "string" and string.match(id, "^[a-z][a-z0-9_]*$"), kind .. ": invalid id")
		assert(result[id] == nil, kind .. ": duplicate " .. id)
		assert(nonblank(row.displayName), id .. ": missing display name")
		validate(entry)
		result[id] = table.freeze(table.clone(row))
	end
	assert(count == #entries, kind .. ": sparse array")
	return table.freeze(result)
end

local function build(modes: {Mode}, assets: {Asset})
	local byMode = index("mode", modes, function(mode: Mode)
		assert(type(mode.enabled) == "boolean", mode.id .. ": invalid enabled flag")
	end)
	return table.freeze({
		modes = byMode,
		assets = index("asset", assets, validateAsset),
	})
end

return table.freeze({ build = build })
