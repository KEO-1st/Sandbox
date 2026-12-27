--!strict
local function options(values: {[string]: boolean})
	return table.freeze(values)
end

return table.freeze({
	AssetCategories = options({ building = true, furniture = true, nature = true, decoration = true,
		floor = true, wall = true, weapon = true, character = true }),
	Collision = options({ none = true, box = true, hull = true }),
	Availability = options({ disabled = true, official = true, creator = true }),
})
