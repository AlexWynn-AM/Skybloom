--!strict
-- Island unlock conditions: which biome bloom threshold unlocks the next biome

local IslandUnlockConfig = {}

-- Unlock chain: each biome requires its prerequisite to reach a bloom threshold (0-1)
IslandUnlockConfig.Conditions = {
	{
		biome = "hearth",
		prerequisiteBiome = "none",
		bloomThreshold = 0, -- Always unlocked
	},
	{
		biome = "verdant_rise",
		prerequisiteBiome = "hearth",
		bloomThreshold = 0.10, -- 10% of Hearth bloomed (tutorial completion)
	},
	{
		biome = "crystal_depths",
		prerequisiteBiome = "verdant_rise",
		bloomThreshold = 0.40, -- 40% of Verdant Rise bloomed
	},
	{
		biome = "coral_shallows",
		prerequisiteBiome = "crystal_depths",
		bloomThreshold = 0.40,
	},
	{
		biome = "starlight_canopy",
		prerequisiteBiome = "coral_shallows",
		bloomThreshold = 0.40,
	},
}

function IslandUnlockConfig.GetCondition(biome: string)
	for _, condition in IslandUnlockConfig.Conditions do
		if condition.biome == biome then
			return condition
		end
	end
	return nil
end

-- Derive the initial unlock map from the conditions, so the unlock chain is the
-- single source of truth. A biome starts unlocked only if it has no real
-- prerequisite (threshold <= 0); everything else starts locked.
function IslandUnlockConfig.GetDefaultUnlocks(): { [string]: boolean }
	local unlocks: { [string]: boolean } = {}
	for _, condition in IslandUnlockConfig.Conditions do
		unlocks[condition.biome] = condition.bloomThreshold <= 0
	end
	return unlocks
end

return IslandUnlockConfig
