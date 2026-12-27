--!strict
local shared = script.Parent
local Registry = require(shared.Registry)
return Registry.build(require(shared.Modes), require(shared.Assets))
