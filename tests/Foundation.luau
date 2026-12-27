-- Run in Sandbox Studio Edit mode. Clone for fresh requires after Rojo updates.
local shared = game.ReplicatedStorage.Shared:Clone()
local function test()
	local content = require(shared.Content)
	local build = require(shared.Registry).build
	local count = 0
	local function check(condition, label)
		assert(condition, label)
		count += 1
	end
	for _, id in { "parkour", "murder_mystery", "hide_seek", "zombie_survival" } do
		check(content.modes[id] and content.modes[id].enabled == false, id)
	end
	local lamp = content.assets.solace
	check(lamp.availability == "disabled" and lamp.collision == "none", "lamp preview")
	local mode = { id = "test", displayName = "Test", enabled = true }
	local asset = {
		id = "test_asset", displayName = "Test", category = "nature", theme = "test",
		modelId = "1", thumbnailId = "2", collision = "box", availability = "creator",
		version = 1, cost = 2,
	}
	local registry = build({mode}, {asset})
	check(registry.assets.test_asset.modelId == "1" and registry.modes.test.enabled, "lookup")
	check(table.isfrozen(registry) and table.isfrozen(registry.modes) and table.isfrozen(registry.assets)
		and table.isfrozen(registry.assets.test_asset) and table.isfrozen(registry.modes.test), "frozen")
	check(registry.assets.test_asset ~= asset, "snapshot")
	local function rejects(modes, assets, reason)
		local ok, err = pcall(build, modes, assets)
		check(not ok and string.find(tostring(err), reason, 1, true), reason)
	end
	for field, value in {availability = "creator", localModel = "../outside.glb", localThumbnail = "x", modelId = "1"} do
		local bad = table.clone(lamp)
		bad[field] = value
		rejects({}, {bad}, "local")
	end
	rejects({mode, mode}, {}, "duplicate")
	rejects({}, {asset, asset}, "duplicate")
	rejects({{id = "test", displayName = "Test"}}, {}, "enabled")
	rejects({}, { [3] = asset }, "array")
	rejects({}, {false}, "invalid row")
	for _, case in {
		{"id", "Bad ID", "invalid id"}, {"displayName", " ", "display name"},
		{"theme", "", "theme"}, {"category", "bad", "category"},
		{"modelId", "0", "modelId"}, {"thumbnailId", "https://example.org", "thumbnailId"},
		{"availability", "bad", "availability"}, {"collision", "bad", "collision"},
		{"version", 0, "version"}, {"cost", 1.5, "cost"}, {"cost", math.huge, "cost"},
		{"nested", {}, "scalar"},
	} do
		local row = table.clone(asset)
		row[case[1]] = case[2]
		rejects({}, {row}, case[3])
	end
	return count
end
local ok, result = pcall(test)
shared:Destroy()
assert(ok, tostring(result))
return "PASS: " .. result .. " foundation checks"
