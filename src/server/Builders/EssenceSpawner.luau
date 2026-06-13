--!strict
-- EssenceSpawner: Places essence orb spawn positions on islands

local CollectionService = game:GetService("CollectionService")

local EssenceSpawner = {}

local ESSENCE_SPAWN_TAG = "EssenceSpawn"

-- Essence value ranges per biome (harder biomes = more essence)
local BIOME_VALUES: { [string]: { min: number, max: number } } = {
	hearth = { min = 3, max = 5 },
	verdant_rise = { min = 4, max = 7 },
	crystal_depths = { min = 5, max = 9 },
	coral_shallows = { min = 6, max = 10 },
	starlight_canopy = { min = 8, max = 15 },
}

function EssenceSpawner.Place(
	islandModel: Model,
	config: {
		id: string,
		biome: string,
		position: Vector3,
		radius: number,
		thickness: number,
		essenceSpawnCount: number,
		shapeSeed: number,
	}
): { BasePart }
	local spawns = {}
	local rng = Random.new(config.shapeSeed + 9000) -- Different seed offset
	local pos = config.position
	local r = config.radius

	local values = BIOME_VALUES[config.biome] or BIOME_VALUES.hearth

	for i = 1, config.essenceSpawnCount do
		-- Scatter spawn points across the island
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r * 0.1, r * 0.7)
		local spX = pos.X + math.cos(angle) * dist
		local spZ = pos.Z + math.sin(angle) * dist
		local spY = pos.Y + config.thickness / 2 + 3 -- Float above surface

		local spawnMarker = Instance.new("Part")
		spawnMarker.Name = string.format("%s_essence%d", config.id, i)
		spawnMarker.Size = Vector3.new(1, 1, 1)
		spawnMarker.CFrame = CFrame.new(spX, spY, spZ)
		spawnMarker.Anchored = true
		spawnMarker.CanCollide = false
		spawnMarker.Transparency = 1 -- Invisible marker; visual orb created by EssenceService

		spawnMarker:SetAttribute("EssenceSpawnId", spawnMarker.Name)
		spawnMarker:SetAttribute("IslandId", config.id)
		spawnMarker:SetAttribute("Biome", config.biome)
		spawnMarker:SetAttribute("EssenceValue", rng:NextInteger(values.min, values.max))
		spawnMarker:SetAttribute("RespawnTime", rng:NextInteger(15, 30)) -- seconds

		CollectionService:AddTag(spawnMarker, ESSENCE_SPAWN_TAG)

		spawnMarker.Parent = islandModel
		table.insert(spawns, spawnMarker)
	end

	return spawns
end

return EssenceSpawner
