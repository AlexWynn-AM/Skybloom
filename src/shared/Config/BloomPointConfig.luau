--!strict
-- Bloom point archetypes: what grows at each type of bloom point

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameTypes = require(ReplicatedStorage.Shared.Types.GameTypes)

type BloomPointArchetype = GameTypes.BloomPointArchetype

local BloomPointConfig = {}

-- Base essence cost to plant once at a bloom point
BloomPointConfig.BASE_PLANT_COST = 5

-- Base bloom amount per plant action
BloomPointConfig.BASE_PLANT_AMOUNT = 10

-- Maximum bloom per bloom point
BloomPointConfig.DEFAULT_MAX_BLOOM = 100

-- Proximity required to plant (studs)
BloomPointConfig.PLANT_RANGE = 15

-- Cooldown between plants at same point (seconds)
BloomPointConfig.PLANT_COOLDOWN = 10

-- Growth archetypes per biome
-- Each defines what visual elements appear at bloom points in that biome.
-- Per-archetype maxBloom / essenceCost are optional overrides; when omitted they
-- default to DEFAULT_MAX_BLOOM / BASE_PLANT_COST (see GetMaxBloom / GetEssenceCost).
-- They are wired here so future per-archetype tuning needs no schema change; the
-- server currently reads the globals, so defaults keep behavior identical.
BloomPointConfig.Archetypes = {
	hearth = {
		Flora = {
			name = "Garden Flower",
			stages = 4,
			description = "A vibrant flower bed",
			maxBloom = 100,
			essenceCost = 5,
		},
		Crystal = {
			name = "Garden Crystal",
			stages = 4,
			description = "A decorative crystal cluster",
			maxBloom = 100,
			essenceCost = 5,
		},
		Aqua = {
			name = "Fountain",
			stages = 4,
			description = "A gentle fountain",
			maxBloom = 100,
			essenceCost = 5,
		},
		Luminance = {
			name = "Garden Lantern",
			stages = 4,
			description = "A warm lantern",
			maxBloom = 100,
			essenceCost = 5,
		},
	},
	verdant_rise = {
		Flora = {
			name = "Great Tree",
			stages = 4,
			description = "A towering tree with spreading canopy",
			maxBloom = 100,
			essenceCost = 5,
		},
		Crystal = {
			name = "Moss Crystal",
			stages = 4,
			description = "Crystals wrapped in moss",
			maxBloom = 100,
			essenceCost = 5,
		},
		Aqua = {
			name = "Stream",
			stages = 4,
			description = "A babbling brook",
			maxBloom = 100,
			essenceCost = 5,
		},
		Luminance = {
			name = "Firefly Lamp",
			stages = 4,
			description = "A lamp that attracts fireflies",
			maxBloom = 100,
			essenceCost = 5,
		},
	},
	crystal_depths = {
		Flora = {
			name = "Cave Mushroom",
			stages = 4,
			description = "Bioluminescent mushrooms",
			maxBloom = 100,
			essenceCost = 5,
		},
		Crystal = {
			name = "Crystal Spire",
			stages = 4,
			description = "A towering crystal formation",
			maxBloom = 100,
			essenceCost = 5,
		},
		Aqua = {
			name = "Underground Pool",
			stages = 4,
			description = "A still, reflective pool",
			maxBloom = 100,
			essenceCost = 5,
		},
		Luminance = {
			name = "Crystal Light",
			stages = 4,
			description = "Light refracted through crystal",
			maxBloom = 100,
			essenceCost = 5,
		},
	},
	coral_shallows = {
		Flora = {
			name = "Water Lily",
			stages = 4,
			description = "Floating lilies on the surface",
			maxBloom = 100,
			essenceCost = 5,
		},
		Crystal = {
			name = "Coral Formation",
			stages = 4,
			description = "Colorful coral structure",
			maxBloom = 100,
			essenceCost = 5,
		},
		Aqua = {
			name = "Waterfall",
			stages = 4,
			description = "A cascading waterfall",
			maxBloom = 100,
			essenceCost = 5,
		},
		Luminance = {
			name = "Bioluminescent Pool",
			stages = 4,
			description = "A glowing pool",
			maxBloom = 100,
			essenceCost = 5,
		},
	},
	starlight_canopy = {
		Flora = {
			name = "Star Blossom",
			stages = 4,
			description = "Flowers that glow like stars",
			maxBloom = 100,
			essenceCost = 5,
		},
		Crystal = {
			name = "Prismatic Crystal",
			stages = 4,
			description = "Crystals that refract starlight",
			maxBloom = 100,
			essenceCost = 5,
		},
		Aqua = {
			name = "Cloud Mist",
			stages = 4,
			description = "Gentle mist from the clouds",
			maxBloom = 100,
			essenceCost = 5,
		},
		Luminance = {
			name = "Aurora Beacon",
			stages = 4,
			description = "A beacon projecting aurora light",
			maxBloom = 100,
			essenceCost = 5,
		},
	},
} :: { [string]: { [string]: BloomPointArchetype } }

function BloomPointConfig.GetArchetype(biome: string, affinity: string): BloomPointArchetype?
	local biomeArchetypes = BloomPointConfig.Archetypes[biome]
	if biomeArchetypes then
		return biomeArchetypes[affinity]
	end
	return nil
end

-- Resolved max bloom for an archetype, falling back to the global default.
function BloomPointConfig.GetMaxBloom(biome: string, affinity: string): number
	local archetype = BloomPointConfig.GetArchetype(biome, affinity)
	if archetype and archetype.maxBloom then
		return archetype.maxBloom
	end
	return BloomPointConfig.DEFAULT_MAX_BLOOM
end

-- Resolved essence cost for an archetype, falling back to the global base cost.
function BloomPointConfig.GetEssenceCost(biome: string, affinity: string): number
	local archetype = BloomPointConfig.GetArchetype(biome, affinity)
	if archetype and archetype.essenceCost then
		return archetype.essenceCost
	end
	return BloomPointConfig.BASE_PLANT_COST
end

return BloomPointConfig
