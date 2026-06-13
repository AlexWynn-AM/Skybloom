--!strict
-- WorldStateService: Manages persistent shared world bloom state
-- Uses DataStore with UpdateAsync for cross-server safety

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local WorldStateService = {}

local BiomeConfig = require(ReplicatedStorage.Shared.Config.BiomeConfig)
local BloomPointConfig = require(ReplicatedStorage.Shared.Config.BloomPointConfig)
local IslandUnlockConfig = require(ReplicatedStorage.Shared.Config.IslandUnlockConfig)
local AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)
local BloomMath = require(ReplicatedStorage.Shared.Modules.BloomMath)
local BloomPointVisual = require(ReplicatedStorage.Shared.Modules.BloomPointVisual)

local STORE_NAME = "Skybloom_WorldState_v1"
local STORE_KEY = "WorldState"
local SAVE_INTERVAL = 60 -- seconds

-- In-memory world state
local worldState: {
	version: number,
	islands: {
		[string]: {
			bloomPoints: { [string]: { currentBloom: number, affinity: string } },
			totalBloom: number,
			maxBloom: number,
		},
	},
	biomesUnlocked: { [string]: boolean },
	totalBloomEver: number,
	uniqueGardeners: number,
} =
	nil :: any

local isDirty = false
local dataStore: DataStore = nil :: any

local function buildDefaultState(): typeof(worldState)
	local state = {
		version = 1,
		islands = {},
		-- Derived from the unlock chain so there is one source of truth (previously
		-- this hardcoded verdant_rise = true, contradicting IslandUnlockConfig).
		biomesUnlocked = IslandUnlockConfig.GetDefaultUnlocks(),
		totalBloomEver = 0,
		uniqueGardeners = 0,
	}

	-- Initialize island state from config
	for _, islandConfig in BiomeConfig.Islands do
		local bloomPoints = {}
		local maxBloom = 0
		for i = 1, islandConfig.bloomPointCount do
			local bpId = string.format("%s_bp%d", islandConfig.id, i)
			bloomPoints[bpId] = {
				currentBloom = 0,
				affinity = "",
			}
			maxBloom += BloomPointConfig.DEFAULT_MAX_BLOOM
		end

		state.islands[islandConfig.id] = {
			bloomPoints = bloomPoints,
			totalBloom = 0,
			maxBloom = maxBloom,
		}
	end

	return state
end

local function mergeWithDefaults(loaded: any): typeof(worldState)
	local defaults = buildDefaultState()

	-- Merge loaded data with defaults (add new islands/bloom points if config changed)
	for islandId, defaultIsland in defaults.islands do
		if not loaded.islands[islandId] then
			loaded.islands[islandId] = defaultIsland
		else
			for bpId, defaultBp in defaultIsland.bloomPoints do
				if not loaded.islands[islandId].bloomPoints[bpId] then
					loaded.islands[islandId].bloomPoints[bpId] = defaultBp
				end
			end
			-- Recalculate maxBloom from config
			loaded.islands[islandId].maxBloom = defaultIsland.maxBloom
		end
	end

	-- Merge biome unlock state
	for biome, default in defaults.biomesUnlocked do
		if loaded.biomesUnlocked[biome] == nil then
			loaded.biomesUnlocked[biome] = default
		end
	end

	return loaded
end

function WorldStateService.Init()
	local success, store = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)

	if success then
		dataStore = store

		-- Load existing state
		local loadSuccess, loadedState = pcall(function()
			return dataStore:GetAsync(STORE_KEY)
		end)

		if loadSuccess and loadedState then
			worldState = mergeWithDefaults(loadedState)
			print("[WorldStateService] Loaded world state from DataStore")
		else
			worldState = buildDefaultState()
			print("[WorldStateService] Created fresh world state")
		end
	else
		-- Studio or DataStore unavailable
		worldState = buildDefaultState()
		print("[WorldStateService] DataStore unavailable, using default state")
	end

	-- Apply baseline bloom for The Hearth
	local hearthBiome = BiomeConfig.GetBiome("hearth")
	if hearthBiome and hearthBiome.baselineBloom > 0 then
		for _, islandConfig in BiomeConfig.GetIslandsByBiome("hearth") do
			local island = worldState.islands[islandConfig.id]
			if island then
				local targetBloom = island.maxBloom * hearthBiome.baselineBloom
				for bpId, bp in island.bloomPoints do
					if bp.currentBloom < BloomPointConfig.DEFAULT_MAX_BLOOM * hearthBiome.baselineBloom then
						bp.currentBloom = math.floor(BloomPointConfig.DEFAULT_MAX_BLOOM * hearthBiome.baselineBloom)
					end
				end
				-- Recalculate total
				local total = 0
				for _, bp in island.bloomPoints do
					total += bp.currentBloom
				end
				island.totalBloom = total
			end
		end
	end
end

function WorldStateService.Start()
	-- Periodic save loop
	task.spawn(function()
		while true do
			task.wait(SAVE_INTERVAL)
			if isDirty then
				WorldStateService.Save()
			end
		end
	end)

	-- Save on shutdown
	game:BindToClose(function()
		WorldStateService.Save()
	end)

	-- Apply persisted bloom to world geometry
	WorldStateService.ApplyToWorld()
end

-- Merge this server's state into whatever is currently stored. Bloom is monotonic
-- (AddBloom only ever increases a point toward its max), so the correct cross-server
-- merge is an element-wise max per bloom point plus a union of biome unlocks. This
-- replaces a SetAsync that blindly clobbered concurrent servers' progress.
local function mergeStateInto(stored: typeof(worldState)): typeof(worldState)
	stored = mergeWithDefaults(stored)

	for islandId, localIsland in worldState.islands do
		local storedIsland = stored.islands[islandId]
		if storedIsland then
			local total = 0
			for bpId, localBp in localIsland.bloomPoints do
				local storedBp = storedIsland.bloomPoints[bpId]
				if storedBp then
					if localBp.currentBloom > storedBp.currentBloom then
						storedBp.currentBloom = localBp.currentBloom
						storedBp.affinity = localBp.affinity
					end
					total += storedBp.currentBloom
				end
			end
			storedIsland.totalBloom = total
		end
	end

	-- Biome unlocks only ever go from locked -> unlocked, so union them.
	for biome, unlocked in worldState.biomesUnlocked do
		if unlocked then
			stored.biomesUnlocked[biome] = true
		end
	end

	stored.totalBloomEver = math.max(stored.totalBloomEver, worldState.totalBloomEver)
	stored.uniqueGardeners = math.max(stored.uniqueGardeners, worldState.uniqueGardeners)
	return stored
end

function WorldStateService.Save()
	if not dataStore or not worldState then
		return
	end

	local success, result = pcall(function()
		return dataStore:UpdateAsync(STORE_KEY, function(old)
			return mergeStateInto(old or buildDefaultState())
		end)
	end)

	if success then
		isDirty = false
		-- UpdateAsync returns the merged value; adopt it so this server picks up
		-- progress made by other servers since the last save, then reflect any
		-- newly-learned bloom onto the local geometry and push it to clients.
		if result then
			worldState = result
			WorldStateService.ApplyToWorld()
			local events = ReplicatedStorage:FindFirstChild("Remotes")
			local bulk = events and events.Events:FindFirstChild("BloomStateBulk")
			if bulk then
				bulk:FireAllClients(worldState)
			end
		end
	else
		warn("[WorldStateService] Save failed:", result)
	end
end

-- Apply persisted bloom state to the physical world (bloom point attributes)
function WorldStateService.ApplyToWorld()
	for _, marker in CollectionService:GetTagged("BloomPoint") do
		local bpId = marker:GetAttribute("BloomPointId")
		local islandId = marker:GetAttribute("IslandId")

		if bpId and islandId and worldState.islands[islandId] then
			local bp = worldState.islands[islandId].bloomPoints[bpId]
			if bp then
				marker:SetAttribute("CurrentBloom", bp.currentBloom)
				-- Restore the marker's bloomed appearance from persisted state so a freshly
				-- started (or cross-server-merged) server doesn't show barren markers until
				-- someone replants. Barren (0) points keep their builder-placed look.
				if bp.currentBloom > 0 and marker:IsA("BasePart") then
					local bloomPercent = bp.currentBloom / BloomPointConfig.DEFAULT_MAX_BLOOM
					BloomPointVisual.render(marker, bloomPercent, AffinityConfig.GetColor(bp.affinity))
				end
			end
		end
	end
end

-- Add bloom to a specific bloom point (called by BloomService).
-- Returns whether any bloom was applied and the authoritative new bloom value, so
-- callers mirror this single source of truth onto geometry rather than maintaining
-- a parallel value that can drift.
function WorldStateService.AddBloom(
	islandId: string,
	bloomPointId: string,
	affinity: string,
	amount: number
): (boolean, number)
	local island = worldState.islands[islandId]
	if not island then
		return false, 0
	end

	local bp = island.bloomPoints[bloomPointId]
	if not bp then
		return false, 0
	end

	local maxBloom = BloomPointConfig.DEFAULT_MAX_BLOOM
	local newBloom = math.min(maxBloom, bp.currentBloom + amount)
	local actualDelta = newBloom - bp.currentBloom

	if actualDelta <= 0 then
		return false, bp.currentBloom
	end

	bp.currentBloom = newBloom
	bp.affinity = affinity
	island.totalBloom += actualDelta
	worldState.totalBloomEver += actualDelta
	isDirty = true

	return true, newBloom
end

-- Get bloom percentage for a specific biome (0-1)
function WorldStateService.GetBiomeBloomPercent(biome: string): number
	local totalBloom = 0
	local totalMax = 0

	for _, islandConfig in BiomeConfig.GetIslandsByBiome(biome) do
		local island = worldState.islands[islandConfig.id]
		if island then
			totalBloom += island.totalBloom
			totalMax += island.maxBloom
		end
	end

	return BloomMath.calculateBloomPercent(totalBloom, totalMax)
end

-- Get bloom percentage for a specific island (0-1)
function WorldStateService.GetIslandBloomPercent(islandId: string): number
	local island = worldState.islands[islandId]
	if not island then
		return 0
	end
	return BloomMath.calculateBloomPercent(island.totalBloom, island.maxBloom)
end

-- Get full state snapshot for client sync
function WorldStateService.GetSnapshot(): typeof(worldState)
	return worldState
end

-- Check/set biome unlock
function WorldStateService.IsBiomeUnlocked(biome: string): boolean
	return worldState.biomesUnlocked[biome] == true
end

function WorldStateService.UnlockBiome(biome: string)
	worldState.biomesUnlocked[biome] = true
	isDirty = true
end

-- Track unique gardeners
function WorldStateService.TrackGardener(userId: number)
	-- Simple increment; in production, use a set to track unique IDs
	worldState.uniqueGardeners += 1
	isDirty = true
end

return WorldStateService
