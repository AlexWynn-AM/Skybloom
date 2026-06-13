--!strict
-- BloomService: Validates and applies seed planting actions
-- The core gameplay action handler

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local BloomService = {}

local BloomPointConfig = require(ReplicatedStorage.Shared.Config.BloomPointConfig)
local BloomPointVisual = require(ReplicatedStorage.Shared.Modules.BloomPointVisual)

local PlayerDataService: any = nil
local WorldStateService: any = nil
local AffinityService: any = nil
local IslandUnlockService: any = nil
local BloomTogetherService: any = nil
local AffinityConfig: any = nil

-- Cooldown tracking per player (not per bloom point — server picks the next point)
local plantCooldowns: { [number]: number } = {} -- userId -> last plant timestamp

-- Track which bloom point index each player should plant at next on each island
local playerBloomIndex: { [string]: number } = {} -- "userId_islandId" -> index

function BloomService.Init()
	local Services = ServerScriptService.Server.Services
	PlayerDataService = require(Services.PlayerDataService)
	WorldStateService = require(Services.WorldStateService)
	AffinityService = require(Services.AffinityService)
	IslandUnlockService = require(Services.IslandUnlockService)
	BloomTogetherService = require(Services.BloomTogetherService)
	AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)
end

function BloomService.Start()
	local events = ReplicatedStorage.Remotes.Events

	events.PlantSeed.OnServerEvent:Connect(function(player: Player, bloomPointId: string)
		BloomService.HandlePlant(player, bloomPointId)
	end)
end

function BloomService.HandlePlant(player: Player, _requestedBloomPointId: string)
	local events = ReplicatedStorage.Remotes.Events

	-- 1. Validate player data exists
	local data = PlayerDataService.GetData(player)
	if not data then
		return
	end

	-- 2. Validate affinity assigned
	local affinity = AffinityService.GetAffinity(player)
	if affinity == "" then
		return
	end

	-- 3. Check global plant cooldown for this player (os.clock is monotonic, unlike tick)
	local now = os.clock()
	if plantCooldowns[player.UserId] and (now - plantCooldowns[player.UserId]) < BloomPointConfig.PLANT_COOLDOWN then
		return
	end

	-- 4. Validate player position
	local character = player.Character
	if not character then
		return
	end
	local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not rootPart then
		return
	end

	-- 5. Gather all plantable bloom points in range, sorted by distance
	local candidates = {}
	for _, marker in CollectionService:GetTagged("BloomPoint") do
		if not marker:IsA("BasePart") then
			continue
		end

		local dist = (rootPart.Position - marker.Position).Magnitude
		if dist > BloomPointConfig.PLANT_RANGE then
			continue
		end

		-- Enforce biome progression: locked biomes cannot be bloomed.
		local biome = marker:GetAttribute("Biome") :: string?
		if biome and not WorldStateService.IsBiomeUnlocked(biome) then
			continue
		end

		local acceptedAffinity = marker:GetAttribute("AcceptedAffinity") :: string
		if acceptedAffinity ~= "Any" and acceptedAffinity ~= affinity then
			continue
		end

		local currentBloom = marker:GetAttribute("CurrentBloom") :: number? or 0
		if currentBloom >= BloomPointConfig.DEFAULT_MAX_BLOOM then
			continue
		end

		table.insert(candidates, { marker = marker, dist = dist })
	end

	if #candidates == 0 then
		return
	end

	-- Sort by distance so cycling is spatial
	table.sort(candidates, function(a, b)
		return a.dist < b.dist
	end)

	-- 6. Pick the next bloom point in the cycle for this island
	local islandId = (candidates[1].marker :: BasePart):GetAttribute("IslandId") :: string
	local cycleKey = player.UserId .. "_" .. islandId
	local idx = (playerBloomIndex[cycleKey] or 0) % #candidates + 1
	playerBloomIndex[cycleKey] = idx

	local bloomPoint = candidates[idx].marker :: BasePart
	local bloomPointId = bloomPoint:GetAttribute("BloomPointId") :: string

	-- 7. Check player has enough essence
	local cost = BloomPointConfig.BASE_PLANT_COST
	if data.essence < cost then
		return
	end

	-- 8. Apply! Deduct essence
	data.essence -= cost
	data.totalEssencePlanted += cost

	-- 9. Apply bloom to world state — the returned value is the single source of truth.
	-- Cooperating with other affinities nearby (Bloom Together) scales the bloom gained.
	local multiplier = BloomTogetherService.GetMultiplier(player)
	local bloomAmount = math.round(BloomPointConfig.BASE_PLANT_AMOUNT * multiplier)
	local success, clampedBloom = WorldStateService.AddBloom(islandId, bloomPointId, affinity, bloomAmount)

	if not success then
		data.essence += cost
		data.totalEssencePlanted -= cost
		return
	end

	-- 10. Mirror the authoritative bloom value onto the marker attribute and visual
	bloomPoint:SetAttribute("CurrentBloom", clampedBloom)

	local bloomPercent = clampedBloom / BloomPointConfig.DEFAULT_MAX_BLOOM
	local bloomColor = AffinityConfig.GetColor(affinity)

	BloomPointVisual.render(bloomPoint, bloomPercent, bloomColor)

	-- 11. Track contribution
	data.bloomContributions[islandId] = (data.bloomContributions[islandId] or 0) + bloomAmount

	-- 12. Set cooldown
	plantCooldowns[player.UserId] = now

	-- 13. Notify all clients of bloom change
	events.BloomStateUpdated:FireAllClients({
		islandId = islandId,
		bloomPointId = bloomPointId,
		newBloom = clampedBloom,
		affinity = affinity,
		planterUserId = player.UserId,
		islandBloomPercent = WorldStateService.GetIslandBloomPercent(islandId),
	})

	-- 14. Notify planting player of essence change
	events.EssenceUpdated:FireClient(player, { newAmount = data.essence })

	-- 15. Check island unlock conditions
	IslandUnlockService.CheckUnlocks()

	-- 16. Track first-time gardener (flag is robust to cost changes across sessions)
	if not data.hasGardened then
		data.hasGardened = true
		WorldStateService.TrackGardener(player.UserId)
	end
end

return BloomService
