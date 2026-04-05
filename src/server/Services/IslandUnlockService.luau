--!strict
-- IslandUnlockService: Evaluates biome unlock conditions and fires unlock events

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local IslandUnlockService = {}

local IslandUnlockConfig = require(ReplicatedStorage.Shared.Config.IslandUnlockConfig)
local WorldStateService: any = nil

function IslandUnlockService.Init()
	WorldStateService = require(ServerScriptService.Server.Services.WorldStateService)
end

function IslandUnlockService.Start()
	-- Check unlocks on startup (in case world state has progressed while server was down)
	task.defer(function()
		IslandUnlockService.CheckUnlocks()
	end)
end

function IslandUnlockService.CheckUnlocks()
	local events = ReplicatedStorage.Remotes.Events
	local anyUnlocked = false

	for _, condition in IslandUnlockConfig.Conditions do
		-- Skip already unlocked
		if WorldStateService.IsBiomeUnlocked(condition.biome) then
			continue
		end

		-- Skip if no prerequisite (should always be unlocked)
		if condition.prerequisiteBiome == "none" then
			WorldStateService.UnlockBiome(condition.biome)
			continue
		end

		-- Check prerequisite biome bloom percentage
		local prereqBloom = WorldStateService.GetBiomeBloomPercent(condition.prerequisiteBiome)
		if prereqBloom >= condition.bloomThreshold then
			WorldStateService.UnlockBiome(condition.biome)
			events.IslandUnlocked:FireAllClients({ biomeId = condition.biome })
			anyUnlocked = true

			print("[IslandUnlockService] Unlocked:", condition.biome, "at", string.format("%.0f%%", prereqBloom * 100))
		end
	end

	return anyUnlocked
end

return IslandUnlockService
