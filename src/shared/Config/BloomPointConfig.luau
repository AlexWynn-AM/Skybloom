--!strict
-- Bloom point archetypes: what grows at each type of bloom point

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
-- Each defines what visual elements appear at bloom points in that biome
BloomPointConfig.Archetypes = {
	hearth = {
		Flora = { name = "Garden Flower", stages = 4, description = "A vibrant flower bed" },
		Crystal = { name = "Garden Crystal", stages = 4, description = "A decorative crystal cluster" },
		Aqua = { name = "Fountain", stages = 4, description = "A gentle fountain" },
		Luminance = { name = "Garden Lantern", stages = 4, description = "A warm lantern" },
	},
	verdant_rise = {
		Flora = { name = "Great Tree", stages = 4, description = "A towering tree with spreading canopy" },
		Crystal = { name = "Moss Crystal", stages = 4, description = "Crystals wrapped in moss" },
		Aqua = { name = "Stream", stages = 4, description = "A babbling brook" },
		Luminance = { name = "Firefly Lamp", stages = 4, description = "A lamp that attracts fireflies" },
	},
	crystal_depths = {
		Flora = { name = "Cave Mushroom", stages = 4, description = "Bioluminescent mushrooms" },
		Crystal = { name = "Crystal Spire", stages = 4, description = "A towering crystal formation" },
		Aqua = { name = "Underground Pool", stages = 4, description = "A still, reflective pool" },
		Luminance = { name = "Crystal Light", stages = 4, description = "Light refracted through crystal" },
	},
	coral_shallows = {
		Flora = { name = "Water Lily", stages = 4, description = "Floating lilies on the surface" },
		Crystal = { name = "Coral Formation", stages = 4, description = "Colorful coral structure" },
		Aqua = { name = "Waterfall", stages = 4, description = "A cascading waterfall" },
		Luminance = { name = "Bioluminescent Pool", stages = 4, description = "A glowing pool" },
	},
	starlight_canopy = {
		Flora = { name = "Star Blossom", stages = 4, description = "Flowers that glow like stars" },
		Crystal = { name = "Prismatic Crystal", stages = 4, description = "Crystals that refract starlight" },
		Aqua = { name = "Cloud Mist", stages = 4, description = "Gentle mist from the clouds" },
		Luminance = { name = "Aurora Beacon", stages = 4, description = "A beacon projecting aurora light" },
	},
}

function BloomPointConfig.GetArchetype(biome: string, affinity: string)
	local biomeArchetypes = BloomPointConfig.Archetypes[biome]
	if biomeArchetypes then
		return biomeArchetypes[affinity]
	end
	return nil
end

return BloomPointConfig
