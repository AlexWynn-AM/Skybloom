--!strict
-- Biome and island configuration: positions, sizes, and generation parameters
-- All islands are floating in the sky. Y=100 is the base altitude.
-- Biomes are separated along the X axis with ~300 stud gaps.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameTypes = require(ReplicatedStorage.Shared.Types.GameTypes)

type IslandConfig = GameTypes.IslandConfig

local BiomeConfig = {}

-- Biome metadata
BiomeConfig.Biomes = {
	hearth = {
		id = "hearth",
		displayName = "The Hearth",
		description = "The ancient garden's heart. Begin your journey here.",
		baseAltitude = 100,
		ambientColor = Color3.fromRGB(255, 220, 180),
		fogEnd = 1500,
		musicId = "rbxassetid://1837849285",
		baselineBloom = 0.3, -- Hub starts 30% bloomed
	},
	verdant_rise = {
		id = "verdant_rise",
		displayName = "The Verdant Rise",
		description = "Forest and meadow islands reaching toward the sun.",
		baseAltitude = 120,
		ambientColor = Color3.fromRGB(180, 220, 160),
		fogEnd = 1200,
		musicId = "rbxassetid://1837849285",
		baselineBloom = 0,
	},
	crystal_depths = {
		id = "crystal_depths",
		displayName = "The Crystal Depths",
		description = "Cave islands glittering with dormant minerals.",
		baseAltitude = 80,
		ambientColor = Color3.fromRGB(160, 140, 220),
		fogEnd = 800,
		musicId = "rbxassetid://1837849285",
		baselineBloom = 0,
	},
	coral_shallows = {
		id = "coral_shallows",
		displayName = "The Coral Shallows",
		description = "Islands of ancient pools and sleeping waterfalls.",
		baseAltitude = 90,
		ambientColor = Color3.fromRGB(140, 200, 220),
		fogEnd = 1000,
		musicId = "rbxassetid://1837849285",
		baselineBloom = 0,
	},
	starlight_canopy = {
		id = "starlight_canopy",
		displayName = "The Starlight Canopy",
		description = "The highest peaks, where light once danced with the sky.",
		baseAltitude = 180,
		ambientColor = Color3.fromRGB(140, 130, 200),
		fogEnd = 2000,
		musicId = "rbxassetid://1837849285",
		baselineBloom = 0,
	},
}

-- Island definitions per biome
-- Each island: id, biome, position offset from biome center, radius, thickness, shape seed
BiomeConfig.Islands = {
	-- THE HEARTH (center of the world, 0,0,0 region)
	{
		id = "hearth_main",
		biome = "hearth",
		position = Vector3.new(0, 100, 0),
		radius = 80,
		thickness = 12,
		shapeSeed = 1001,
		surfaceDetailCount = 40,
		stalactiteCount = 8,
		bloomPointCount = 12,
		essenceSpawnCount = 8,
	},
	{
		id = "hearth_garden",
		biome = "hearth",
		position = Vector3.new(120, 110, 60),
		radius = 40,
		thickness = 8,
		shapeSeed = 1002,
		surfaceDetailCount = 15,
		stalactiteCount = 4,
		bloomPointCount = 6,
		essenceSpawnCount = 4,
	},
	{
		id = "hearth_lookout",
		biome = "hearth",
		position = Vector3.new(-80, 130, -90),
		radius = 25,
		thickness = 6,
		shapeSeed = 1003,
		surfaceDetailCount = 8,
		stalactiteCount = 3,
		bloomPointCount = 4,
		essenceSpawnCount = 3,
	},

	-- THE VERDANT RISE (east, +X direction)
	{
		id = "verdant_meadow",
		biome = "verdant_rise",
		position = Vector3.new(350, 120, 0),
		radius = 70,
		thickness = 10,
		shapeSeed = 2001,
		surfaceDetailCount = 35,
		stalactiteCount = 6,
		bloomPointCount = 10,
		essenceSpawnCount = 6,
	},
	{
		id = "verdant_grove",
		biome = "verdant_rise",
		position = Vector3.new(420, 140, 100),
		radius = 50,
		thickness = 8,
		shapeSeed = 2002,
		surfaceDetailCount = 25,
		stalactiteCount = 5,
		bloomPointCount = 8,
		essenceSpawnCount = 5,
	},
	{
		id = "verdant_canopy",
		biome = "verdant_rise",
		position = Vector3.new(300, 160, -80),
		radius = 35,
		thickness = 6,
		shapeSeed = 2003,
		surfaceDetailCount = 12,
		stalactiteCount = 4,
		bloomPointCount = 6,
		essenceSpawnCount = 4,
	},
	{
		id = "verdant_cliff",
		biome = "verdant_rise",
		position = Vector3.new(480, 110, -50),
		radius = 45,
		thickness = 14,
		shapeSeed = 2004,
		surfaceDetailCount = 20,
		stalactiteCount = 7,
		bloomPointCount = 8,
		essenceSpawnCount = 5,
	},
	{
		id = "verdant_clearing",
		biome = "verdant_rise",
		position = Vector3.new(380, 135, -150),
		radius = 30,
		thickness = 6,
		shapeSeed = 2005,
		surfaceDetailCount = 10,
		stalactiteCount = 3,
		bloomPointCount = 5,
		essenceSpawnCount = 3,
	},

	-- THE CRYSTAL DEPTHS (south, +Z direction)
	{
		id = "crystal_cavern",
		biome = "crystal_depths",
		position = Vector3.new(0, 80, 350),
		radius = 65,
		thickness = 18,
		shapeSeed = 3001,
		surfaceDetailCount = 30,
		stalactiteCount = 12,
		bloomPointCount = 10,
		essenceSpawnCount = 6,
	},
	{
		id = "crystal_spire",
		biome = "crystal_depths",
		position = Vector3.new(80, 100, 420),
		radius = 35,
		thickness = 20,
		shapeSeed = 3002,
		surfaceDetailCount = 15,
		stalactiteCount = 8,
		bloomPointCount = 6,
		essenceSpawnCount = 4,
	},
	{
		id = "crystal_hollow",
		biome = "crystal_depths",
		position = Vector3.new(-70, 70, 400),
		radius = 45,
		thickness = 16,
		shapeSeed = 3003,
		surfaceDetailCount = 20,
		stalactiteCount = 10,
		bloomPointCount = 8,
		essenceSpawnCount = 5,
	},
	{
		id = "crystal_shelf",
		biome = "crystal_depths",
		position = Vector3.new(30, 60, 480),
		radius = 40,
		thickness = 10,
		shapeSeed = 3004,
		surfaceDetailCount = 18,
		stalactiteCount = 6,
		bloomPointCount = 7,
		essenceSpawnCount = 4,
	},
	{
		id = "crystal_geode",
		biome = "crystal_depths",
		position = Vector3.new(-40, 90, 320),
		radius = 28,
		thickness = 22,
		shapeSeed = 3005,
		surfaceDetailCount = 10,
		stalactiteCount = 9,
		bloomPointCount = 5,
		essenceSpawnCount = 3,
	},

	-- THE CORAL SHALLOWS (west, -X direction)
	{
		id = "coral_lagoon",
		biome = "coral_shallows",
		position = Vector3.new(-350, 90, 0),
		radius = 60,
		thickness = 8,
		shapeSeed = 4001,
		surfaceDetailCount = 25,
		stalactiteCount = 5,
		bloomPointCount = 10,
		essenceSpawnCount = 6,
	},
	{
		id = "coral_falls",
		biome = "coral_shallows",
		position = Vector3.new(-420, 120, 80),
		radius = 45,
		thickness = 12,
		shapeSeed = 4002,
		surfaceDetailCount = 20,
		stalactiteCount = 6,
		bloomPointCount = 8,
		essenceSpawnCount = 5,
	},
	{
		id = "coral_pool",
		biome = "coral_shallows",
		position = Vector3.new(-300, 85, -70),
		radius = 35,
		thickness = 6,
		shapeSeed = 4003,
		surfaceDetailCount = 12,
		stalactiteCount = 3,
		bloomPointCount = 6,
		essenceSpawnCount = 4,
	},
	{
		id = "coral_arch",
		biome = "coral_shallows",
		position = Vector3.new(-480, 95, -40),
		radius = 40,
		thickness = 10,
		shapeSeed = 4004,
		surfaceDetailCount = 15,
		stalactiteCount = 5,
		bloomPointCount = 7,
		essenceSpawnCount = 4,
	},
	{
		id = "coral_spring",
		biome = "coral_shallows",
		position = Vector3.new(-380, 105, -130),
		radius = 30,
		thickness = 8,
		shapeSeed = 4005,
		surfaceDetailCount = 10,
		stalactiteCount = 4,
		bloomPointCount = 5,
		essenceSpawnCount = 3,
	},

	-- THE STARLIGHT CANOPY (north, -Z direction, high altitude)
	{
		id = "starlight_peak",
		biome = "starlight_canopy",
		position = Vector3.new(0, 200, -350),
		radius = 55,
		thickness = 8,
		shapeSeed = 5001,
		surfaceDetailCount = 20,
		stalactiteCount = 10,
		bloomPointCount = 10,
		essenceSpawnCount = 6,
	},
	{
		id = "starlight_spire",
		biome = "starlight_canopy",
		position = Vector3.new(70, 230, -420),
		radius = 25,
		thickness = 6,
		shapeSeed = 5002,
		surfaceDetailCount = 8,
		stalactiteCount = 5,
		bloomPointCount = 5,
		essenceSpawnCount = 3,
	},
	{
		id = "starlight_bridge",
		biome = "starlight_canopy",
		position = Vector3.new(-60, 210, -400),
		radius = 35,
		thickness = 4,
		shapeSeed = 5003,
		surfaceDetailCount = 12,
		stalactiteCount = 4,
		bloomPointCount = 6,
		essenceSpawnCount = 4,
	},
	{
		id = "starlight_nest",
		biome = "starlight_canopy",
		position = Vector3.new(40, 250, -480),
		radius = 30,
		thickness = 6,
		shapeSeed = 5004,
		surfaceDetailCount = 10,
		stalactiteCount = 6,
		bloomPointCount = 5,
		essenceSpawnCount = 3,
	},
	{
		id = "starlight_crown",
		biome = "starlight_canopy",
		position = Vector3.new(-30, 270, -450),
		radius = 20,
		thickness = 4,
		shapeSeed = 5005,
		surfaceDetailCount = 6,
		stalactiteCount = 3,
		bloomPointCount = 4,
		essenceSpawnCount = 2,
	},
} :: { IslandConfig }

-- Get all islands for a specific biome
function BiomeConfig.GetIslandsByBiome(biome: string): { IslandConfig }
	local result = {}
	for _, island in BiomeConfig.Islands do
		if island.biome == biome then
			table.insert(result, island)
		end
	end
	return result
end

-- Get a specific island config by id
function BiomeConfig.GetIsland(id: string): IslandConfig?
	for _, island in BiomeConfig.Islands do
		if island.id == id then
			return island
		end
	end
	return nil
end

-- Get biome metadata
function BiomeConfig.GetBiome(id: string)
	return BiomeConfig.Biomes[id]
end

-- Ordered list of biomes for progression
BiomeConfig.BiomeOrder = { "hearth", "verdant_rise", "crystal_depths", "coral_shallows", "starlight_canopy" }

return BiomeConfig
