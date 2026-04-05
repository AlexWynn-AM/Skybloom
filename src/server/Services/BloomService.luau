--!strict
-- BloomService: Validates and applies seed planting actions
-- The core gameplay action handler

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local BloomService = {}

local BloomPointConfig = require(ReplicatedStorage.Shared.Config.BloomPointConfig)
local BloomMath = require(ReplicatedStorage.Shared.Modules.BloomMath)

local PlayerDataService: any = nil
local WorldStateService: any = nil
local AffinityService: any = nil
local IslandUnlockService: any = nil

-- Cooldown tracking
local plantCooldowns: { [string]: number } = {} -- "userId_bpId" -> timestamp

function BloomService.Init()
	local Services = ServerScriptService.Server.Services
	PlayerDataService = require(Services.PlayerDataService)
	WorldStateService = require(Services.WorldStateService)
	AffinityService = require(Services.AffinityService)
	IslandUnlockService = require(Services.IslandUnlockService)
end

function BloomService.Start()
	local events = ReplicatedStorage.Remotes.Events

	events.PlantSeed.OnServerEvent:Connect(function(player: Player, bloomPointId: string)
		BloomService.HandlePlant(player, bloomPointId)
	end)
end

function BloomService.HandlePlant(player: Player, bloomPointId: string)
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

	-- 3. Find the bloom point in the world
	local bloomPoint: BasePart? = nil
	for _, marker in CollectionService:GetTagged("BloomPoint") do
		if marker:GetAttribute("BloomPointId") == bloomPointId then
			bloomPoint = marker :: BasePart
			break
		end
	end

	if not bloomPoint then
		return
	end

	-- 4. Validate proximity
	local character = player.Character
	if not character then
		return
	end
	local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not rootPart then
		return
	end

	local distance = (rootPart.Position - bloomPoint.Position).Magnitude
	if distance > BloomPointConfig.PLANT_RANGE then
		return
	end

	-- 5. Validate affinity match
	local acceptedAffinity = bloomPoint:GetAttribute("AcceptedAffinity") :: string
	if acceptedAffinity ~= "Any" and acceptedAffinity ~= affinity then
		return
	end

	-- 6. Check cooldown
	local cooldownKey = player.UserId .. "_" .. bloomPointId
	local now = tick()
	if plantCooldowns[cooldownKey] and (now - plantCooldowns[cooldownKey]) < BloomPointConfig.PLANT_COOLDOWN then
		return
	end

	-- 7. Check bloom point not maxed
	local currentBloom = bloomPoint:GetAttribute("CurrentBloom") :: number
	if currentBloom >= BloomPointConfig.DEFAULT_MAX_BLOOM then
		return
	end

	-- 8. Check player has enough essence
	local cost = BloomPointConfig.BASE_PLANT_COST
	if data.essence < cost then
		return
	end

	-- 9. Apply! Deduct essence
	data.essence -= cost
	data.totalEssencePlanted += cost

	-- 10. Apply bloom to world state
	local islandId = bloomPoint:GetAttribute("IslandId") :: string
	local success = WorldStateService.AddBloom(islandId, bloomPointId, affinity, BloomPointConfig.BASE_PLANT_AMOUNT)

	if not success then
		-- Refund on failure
		data.essence += cost
		data.totalEssencePlanted -= cost
		return
	end

	-- 11. Update bloom point attribute
	local newBloom = (currentBloom + BloomPointConfig.BASE_PLANT_AMOUNT)
	bloomPoint:SetAttribute("CurrentBloom", math.min(newBloom, BloomPointConfig.DEFAULT_MAX_BLOOM))

	-- 12. Track contribution
	data.bloomContributions[islandId] = (data.bloomContributions[islandId] or 0) + BloomPointConfig.BASE_PLANT_AMOUNT

	-- 13. Set cooldown
	plantCooldowns[cooldownKey] = now

	-- 14. Notify all clients of bloom change
	events.BloomStateUpdated:FireAllClients({
		islandId = islandId,
		bloomPointId = bloomPointId,
		newBloom = bloomPoint:GetAttribute("CurrentBloom"),
		affinity = affinity,
		planterUserId = player.UserId,
		islandBloomPercent = WorldStateService.GetIslandBloomPercent(islandId),
	})

	-- 15. Notify planting player of essence change
	events.EssenceUpdated:FireClient(player, { newAmount = data.essence })

	-- 16. Check island unlock conditions
	IslandUnlockService.CheckUnlocks()

	-- 17. Track first-time gardener
	if data.totalEssencePlanted == cost then
		WorldStateService.TrackGardener(player.UserId)
	end
end

return BloomService
