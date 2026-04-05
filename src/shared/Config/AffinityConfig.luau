--!strict
-- Affinity definitions: the 4 elemental paths players can follow

local AffinityConfig = {}

AffinityConfig.Affinities = {
	Flora = {
		id = "Flora" :: any,
		displayName = "Flora",
		color = Color3.fromRGB(80, 200, 80),
		colorSecondary = Color3.fromRGB(40, 140, 60),
		particleRecipe = "bloom_flora",
		growthMaterial = Enum.Material.LeafyGrass,
		description = "Grow trees, vines, flowers, and grass",
	},
	Crystal = {
		id = "Crystal" :: any,
		displayName = "Crystal",
		color = Color3.fromRGB(180, 100, 255),
		colorSecondary = Color3.fromRGB(120, 60, 200),
		particleRecipe = "bloom_crystal",
		growthMaterial = Enum.Material.Glass,
		description = "Grow crystal formations and gemstone paths",
	},
	Aqua = {
		id = "Aqua" :: any,
		displayName = "Aqua",
		color = Color3.fromRGB(60, 170, 255),
		colorSecondary = Color3.fromRGB(30, 120, 200),
		particleRecipe = "bloom_aqua",
		growthMaterial = Enum.Material.Glass,
		description = "Create streams, waterfalls, and pools",
	},
	Luminance = {
		id = "Luminance" :: any,
		displayName = "Luminance",
		color = Color3.fromRGB(255, 210, 80),
		colorSecondary = Color3.fromRGB(255, 170, 40),
		particleRecipe = "bloom_luminance",
		growthMaterial = Enum.Material.Neon,
		description = "Create lanterns, light bridges, and aurora",
	},
}

-- Order for round-robin assignment
AffinityConfig.AssignmentOrder = { "Flora", "Crystal", "Aqua", "Luminance" }

-- Bloom Together multipliers based on unique affinity count
AffinityConfig.BloomTogetherMultipliers = {
	[1] = 1.0,
	[2] = 1.5,
	[3] = 2.0,
	[4] = 2.5,
}

function AffinityConfig.GetAffinity(id: string)
	return AffinityConfig.Affinities[id]
end

function AffinityConfig.GetColor(id: string): Color3
	local aff = AffinityConfig.Affinities[id]
	if aff then
		return aff.color
	end
	return Color3.fromRGB(200, 200, 200)
end

return AffinityConfig
