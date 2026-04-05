--!strict
-- BiomeBuilder: Applies biome-specific enhancements to islands after base generation

local ServerScriptService = game:GetService("ServerScriptService")

local BiomeBuilder = {}

-- Lazy-load biome-specific builders
local builders: { [string]: any } = {}

local function getBuilder(biome: string): any?
	if builders[biome] then
		return builders[biome]
	end

	local Builders = ServerScriptService.Server.Builders
	local builderMap: { [string]: string } = {
		hearth = "HearthBuilder",
		verdant_rise = "VerdantRiseBuilder",
		crystal_depths = "CrystalDepthsBuilder",
		coral_shallows = "CoralShallowsBuilder",
		starlight_canopy = "StarlightCanopyBuilder",
	}

	local moduleName = builderMap[biome]
	if moduleName then
		local moduleInst = Builders:FindFirstChild(moduleName)
		if moduleInst then
			builders[biome] = require(moduleInst)
			return builders[biome]
		end
	end

	return nil
end

function BiomeBuilder.Enhance(islandModel: Model, islandConfig: any)
	local builder = getBuilder(islandConfig.biome)
	if builder and builder.Enhance then
		builder.Enhance(islandModel, islandConfig)
	end
end

return BiomeBuilder
